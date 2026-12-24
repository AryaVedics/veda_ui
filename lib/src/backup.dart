// Backing up and restoring an app's data, by hand and nowhere else.
//
// Nothing in the Véda apps is backed up automatically: not to Google, not to
// iCloud, not to us. Someone who wants a copy makes one here. It is one file,
// sealed with a passphrase they choose (AES-256-GCM, the key stretched from the
// passphrase with PBKDF2), and they save it wherever they like through the
// phone's share sheet (Drive, iCloud, a computer, a USB stick). A forgotten
// passphrase cannot be recovered by anyone, which the dialog says plainly.
//
// This file is the codec and the screens around it. Each app only says how to
// export its data to JSON and how to put JSON back.

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

import 'app_colors.dart';
import 'common.dart';
import 'store_warning.dart';

const _format = 'veda-backup/1';

/// A backup made without a passphrase: the same data, in the clear, marked so
/// it is never mistaken for a sealed one. Optional, and the person is told so.
const _plainFormat = 'veda-backup-plain/1';

/// How many times a passphrase is stretched. Each file says its own number, so
/// backups made with fewer still open.
const kBackupIterations = 600000;

/// The most key rounds a backup file may ask for. The number is read from the
/// file, so without a bound a damaged or edited one could ask for billions and
/// leave the restore working for hours.
const kMaxBackupIterations = 2000000;

/// Something the person should be told, in plain words.
class BackupException implements Exception {
  BackupException(this.message);
  final String message;

  @override
  String toString() => message;
}

Uint8List _randomBytes(int n) {
  final r = SecureRandom.defaultRandom;
  return Uint8List.fromList([for (var i = 0; i < n; i++) r.nextInt(256)]);
}

Future<List<int>> _stretch(
  String passphrase,
  List<int> salt,
  int iterations,
) async => (await Pbkdf2(
  macAlgorithm: Hmac.sha256(),
  iterations: iterations,
  bits: 256,
).deriveKeyFromPassword(password: passphrase, nonce: salt)).extractBytes();

/// The real number of rounds takes seconds, so it runs beside the screen, not
/// on it. A few (in tests) are not worth the trip.
Future<SecretKey> _key(
  String passphrase,
  List<int> salt,
  int iterations,
) async => SecretKey(
  iterations < 20000
      ? await _stretch(passphrase, salt, iterations)
      : await Isolate.run(() => _stretch(passphrase, salt, iterations)),
);

/// [json] sealed under [passphrase] as the text of a backup file for [appKey].
Future<String> sealBackup(
  String appKey,
  String json,
  String passphrase, {
  int iterations = kBackupIterations,
  DateTime? now,
}) async {
  final salt = _randomBytes(16);
  final key = await _key(passphrase, salt, iterations);
  final box = await AesGcm.with256bits().encrypt(
    utf8.encode(json),
    secretKey: key,
    nonce: _randomBytes(12),
    aad: utf8.encode(appKey),
  );
  return jsonEncode({
    'format': _format,
    'app': appKey,
    'created': (now ?? DateTime.now()).toUtc().toIso8601String(),
    'kdf': 'pbkdf2-sha256',
    'iterations': iterations,
    'salt': base64Encode(salt),
    'data': base64Encode(box.concatenation()),
  });
}

/// The JSON of a backup made without a passphrase for [appKey], as the text of
/// a backup file. Nothing is sealed, so nothing can be recovered from it, and
/// nothing needs to be.
String plainBackup(String appKey, String json, {DateTime? now}) => jsonEncode({
  'format': _plainFormat,
  'app': appKey,
  'created': (now ?? DateTime.now()).toUtc().toIso8601String(),
  'data': json,
});

/// Whether a backup file was made without a passphrase.
bool isPlainBackup(String text) {
  try {
    final m = jsonDecode(text);
    return m is Map && m['format'] == _plainFormat;
  } catch (_) {
    return false;
  }
}

/// Which app a backup file belongs to, without opening it; null if it is not
/// a Véda backup at all.
String? backupAppOf(String text) {
  try {
    final m = jsonDecode(text);
    if (m is Map &&
        (m['format'] == _format || m['format'] == _plainFormat) &&
        m['app'] is String) {
      return m['app'] as String;
    }
  } catch (_) {}
  return null;
}

/// The JSON inside a backup file. Throws [BackupException] if it is not a
/// backup for [appKey] or the passphrase is wrong.
Future<String> openBackup(
  String appKey,
  String text,
  String? passphrase,
) async {
  final app = backupAppOf(text);
  if (app == null) {
    throw BackupException('That file is not a Véda backup.');
  }
  if (app != appKey) {
    throw BackupException('That backup belongs to a different Véda app.');
  }
  final m = jsonDecode(text) as Map;
  if (m['format'] == _plainFormat) {
    // nothing to open: the data is there as it was saved
    final data = m['data'];
    if (data is! String) throw BackupException('That backup file is damaged.');
    return data;
  }
  if (passphrase == null) {
    throw BackupException('This backup needs its passphrase.');
  }
  try {
    final salt = base64Decode(m['salt'] as String);
    final iterations = (m['iterations'] as num).toInt();
    if (iterations < 1 || iterations > kMaxBackupIterations) {
      throw const FormatException('key rounds out of range');
    }
    final key = await _key(passphrase, salt, iterations);
    final box = SecretBox.fromConcatenation(
      base64Decode(m['data'] as String),
      nonceLength: 12,
      macLength: 16,
    );
    final clear = await AesGcm.with256bits().decrypt(
      box,
      secretKey: key,
      aad: utf8.encode(appKey),
    );
    return utf8.decode(clear);
  } on SecretBoxAuthenticationError {
    throw BackupException('That passphrase did not open this backup.');
  } on BackupException {
    rethrow;
  } catch (_) {
    throw BackupException('That backup file is damaged.');
  }
}

/// Bigger than this, a backup is sealed and opened beside the screen, which
/// would otherwise stand still.
const _bigText = 1 << 20;

Future<String> _sealAside(
  String appKey,
  String json,
  String pass,
  int iterations,
  DateTime now,
) => json.length < _bigText
    ? sealBackup(appKey, json, pass, iterations: iterations, now: now)
    : Isolate.run(
        () => sealBackup(appKey, json, pass, iterations: iterations, now: now),
      );

Future<String> _openAside(String appKey, String text, String? pass) =>
    text.length < _bigText
    ? openBackup(appKey, text, pass)
    : Isolate.run(() => openBackup(appKey, text, pass));

String _two(int n) => n.toString().padLeft(2, '0');

String backupFileName(String appKey, DateTime d) =>
    'veda-$appKey-backup-${d.year}-${_two(d.month)}-${_two(d.day)}.vedabackup';

/// How often a gentle reminder comes, and how long "Later" waits.
const kBackupReminderEvery = Duration(days: 30);
const kBackupLaterFor = Duration(days: 14);

/// One app's backup: what it holds, and the two things it can do.
class BackupController {
  BackupController({
    required this.appKey,
    required this.appName,
    required this.exportJson,
    required this.restoreJson,
    this.iterations = kBackupIterations,
    this.strict = false,
    this.maxBytes = kMaxPickedBytes,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  /// For the app holding the most sensitive data (Véda Cycle): a backup is
  /// always sealed with a passphrase (there is no "No passphrase" choice), and
  /// the file's name says nothing about what is inside it.
  final bool strict;

  /// The biggest backup file this app opens: more for one that carries photos.
  final int maxBytes;

  /// "cycle", "lifestyle": names the file and binds it to this app.
  final String appKey;

  /// "Véda Cycle".
  final String appName;

  final String Function() exportJson;

  /// Puts a backup's JSON back, replacing what the app holds now.
  final Future<void> Function(String json) restoreJson;
  final int iterations;
  final DateTime Function() clock;

  String get _lastKey => 'backup_last_$appKey';
  String get _firstKey => 'backup_first_$appKey';
  String get _laterKey => 'backup_later_$appKey';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  /// When the last backup was made, or null if never.
  Future<DateTime?> lastBackup() async {
    try {
      final ms = (await _prefs).getInt(_lastKey);
      return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
    } catch (_) {
      return null;
    }
  }

  /// Whether the reminder is due: 30 days since the last backup (or, with
  /// none yet, since the app was first used), and not snoozed.
  Future<bool> reminderDue() async {
    try {
      final p = await _prefs;
      final now = clock();
      final first = p.getInt(_firstKey);
      if (first == null) {
        await p.setInt(_firstKey, now.millisecondsSinceEpoch);
        return false;
      }
      final last = p.getInt(_lastKey);
      final since = DateTime.fromMillisecondsSinceEpoch(last ?? first);
      if (now.difference(since) < kBackupReminderEvery) return false;
      final later = p.getInt(_laterKey);
      return later == null ||
          now.isAfter(DateTime.fromMillisecondsSinceEpoch(later));
    } catch (_) {
      return false;
    }
  }

  Future<void> snooze() async {
    try {
      await (await _prefs).setInt(
        _laterKey,
        clock().add(kBackupLaterFor).millisecondsSinceEpoch,
      );
    } catch (_) {}
  }

  /// For an app that makes its own kind of file (Storybook's, with hours of
  /// recordings in it): the same questions and the same note of when.
  @protected
  Future<void> markBackedUp() => _markDone();

  /// A new passphrase, '' for none, or null when cancelled.
  @protected
  Future<String?> askNewPassphrase(BuildContext context) =>
      _askNewPassphrase(context, appName, strict: strict);

  @protected
  Future<String?> askPassphrase(BuildContext context) =>
      _askPassphrase(context);

  Future<void> _markDone() async {
    try {
      final p = await _prefs;
      await p.setInt(_lastKey, clock().millisecondsSinceEpoch);
      await p.remove(_laterKey);
    } catch (_) {}
  }

  /// Asks for a passphrase twice, seals the data and opens the share sheet.
  Future<bool> backUp(BuildContext context) async {
    final json = exportOrSay(exportJson);
    if (json == null) return false;
    // null: cancelled, or the box was closed; '': no passphrase, which only
    // the "No passphrase" button gives
    final answer = await _askNewPassphrase(context, appName, strict: strict);
    if (answer == null || !context.mounted) return false;
    // a strict app never makes an unsealed file, whatever the box returned
    if (strict && answer.isEmpty) return false;
    final pass = answer.isEmpty ? null : answer;
    final messenger = ScaffoldMessenger.of(context);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _Working(
        pass == null
            ? 'Making your backup…'
            : 'Sealing your backup… This can take a little while.',
      ),
    );
    void failed() => messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'The backup could not be made. Check that the phone has free '
          'storage, and try again.',
        ),
      ),
    );
    String? made;
    try {
      made = pass == null
          ? plainBackup(appKey, json, now: clock())
          : await _sealAside(appKey, json, pass, iterations, clock());
    } catch (_) {
      // said below, once the box is closed
    } finally {
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    }
    if (made == null) {
      failed();
      return false;
    }
    final ShareResult result;
    try {
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/${backupFileName(strict ? 'data' : appKey, clock())}',
      );
      await file.writeAsString(made, flush: true);
      result = await Share.shareXFiles([
        XFile(file.path, mimeType: 'application/octet-stream'),
      ], subject: '$appName backup');
    } catch (_) {
      failed();
      return false;
    }
    if (result.status == ShareResultStatus.dismissed) return false;
    await _markDone();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          pass == null
              ? 'Backup made. It is not sealed, so keep the file somewhere safe.'
              : 'Backup made. Keep the file somewhere safe, and remember your '
                    'passphrase.',
        ),
      ),
    );
    return true;
  }

  /// Asks before [json], a backup that has been opened, replaces what the app
  /// holds. An app with more to say about it (Hair's photos) says it here.
  Future<bool> confirmRestore(BuildContext context, String json) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('Replace what is in $appName?'),
          content: const Text(
            'Everything in this app now is replaced by the backup. This cannot '
            'be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Restore'),
            ),
          ],
        ),
      ) ??
      false;

  /// Puts [json] in place once [confirmRestore] has said yes.
  Future<void> putBack(String json) => restoreJson(json);

  /// Picks a backup file, asks for its passphrase, and puts it back.
  Future<bool> restore(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    bool cannot(String why) {
      messenger.showSnackBar(SnackBar(content: Text(why)));
      return false;
    }

    final Uint8List? bytes;
    try {
      final picked = await FilePicker.platform.pickFiles(withData: false);
      final file = picked?.files.single;
      if (file == null) return false;
      if (file.size > maxBytes) {
        return cannot('That file is too big to be a Véda backup.');
      }
      bytes = await readPickedBytes(file, maxBytes: maxBytes);
    } catch (_) {
      return cannot('That file could not be read.');
    }
    if (bytes == null) return cannot('That file could not be read.');
    if (!context.mounted) return false;
    final text = utf8.decode(bytes, allowMalformed: true);
    final app = backupAppOf(text);
    if (app == null || app != appKey) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            app == null
                ? 'That file is not a Véda backup.'
                : app == 'veda-all'
                ? 'That is the master backup of all your apps. Restore it from '
                      'Véda: Profile, Your data, Restore all my apps.'
                : 'That backup belongs to a different Véda app.',
          ),
        ),
      );
      return false;
    }
    String? pass;
    if (!isPlainBackup(text)) {
      pass = await _askPassphrase(context);
      if (pass == null || !context.mounted) return false;
    }
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _Working('Opening your backup…'),
    );
    String json;
    try {
      json = await _openAside(appKey, text, pass);
    } on BackupException catch (e) {
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
      return cannot(e.message);
    } catch (_) {
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
      return cannot('That backup file is damaged.');
    }
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    if (!context.mounted) return false;
    if (!await confirmRestore(context, json)) return false;
    try {
      await putBack(json);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('That backup could not be restored.')),
      );
      return false;
    }
    messenger.showSnackBar(const SnackBar(content: Text('Restored.')));
    return true;
  }
}

/// Says what is being done until what it returns is called, once or more.
VoidCallback showBackupWorking(BuildContext context, String text) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(canPop: false, child: _Working(text)),
  );
  navigator.push(route);
  return () {
    if (route.isActive) navigator.removeRoute(route);
  };
}

class _Working extends StatelessWidget {
  const _Working(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => AlertDialog(
    content: Row(
      children: [
        const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

Future<String?> _askPassphrase(BuildContext context) {
  final c = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (d) => AlertDialog(
      title: const Text('Passphrase'),
      content: TextField(
        controller: c,
        obscureText: true,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'The passphrase you chose for this backup',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(d),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(d, c.text),
          child: const Text('Open'),
        ),
      ],
    ),
  );
}

Future<String?> _askNewPassphrase(
  BuildContext context,
  String appName, {
  bool strict = false,
}) {
  final a = TextEditingController();
  final b = TextEditingController();
  String? problem;
  return showDialog<String>(
    context: context,
    builder: (d) => StatefulBuilder(
      builder: (d, setState) => AlertDialog(
        title: const Text('Choose a passphrase'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strict
                    ? 'Your $appName backup is sealed with a passphrase. Nobody '
                          'can open it without it, including us, and there is '
                          'no way to recover a forgotten one. At least 8 '
                          'characters.'
                    : 'Your $appName backup can be sealed with a passphrase. '
                          'Nobody can open a sealed file without it, including '
                          'us, and there is no way to recover a forgotten one. '
                          'At least 8 characters. Or leave the passphrase out: '
                          'the file is then not sealed, so keep it somewhere '
                          'safe.',
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: a,
                obscureText: true,
                autofocus: true,
                decoration: const InputDecoration(hintText: 'Passphrase'),
              ),
              TextField(
                controller: b,
                obscureText: true,
                decoration: const InputDecoration(hintText: 'Again'),
              ),
              if (problem != null) ...[
                const SizedBox(height: 8),
                Text(
                  problem!,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: const Text('Cancel'),
          ),
          if (!strict)
            TextButton(
              key: const Key('backupWithoutPassphrase'),
              onPressed: () => Navigator.pop(d, ''),
              child: const Text('No passphrase'),
            ),
          TextButton(
            onPressed: () {
              if (a.text.length < 8) {
                setState(() => problem = 'Use at least 8 characters.');
              } else if (a.text != b.text) {
                setState(() => problem = 'The two do not match.');
              } else {
                Navigator.pop(d, a.text);
              }
            },
            child: const Text('Back up'),
          ),
        ],
      ),
    ),
  );
}

/// "Nothing here is backed up automatically…" with when it last was, and the
/// two actions. Lives in each app's Profile, always.
class BackupCard extends StatefulWidget {
  const BackupCard({super.key, required this.controller});

  final BackupController controller;

  @override
  State<BackupCard> createState() => _BackupCardState();
}

class _BackupCardState extends State<BackupCard> {
  DateTime? _last;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final last = await widget.controller.lastBackup();
    if (mounted) setState(() => _last = last);
  }

  String _lastWords() {
    final l = _last;
    if (l == null) return 'You have not made a backup yet.';
    return 'Last backed up ${shortDate(l)}.';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CardBox(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
            child: Text(
              'Nothing here is backed up automatically. Make a backup now and '
              'then, and keep the file somewhere safe, or you could lose '
              'everything if you lose or reset this phone. ${_lastWords()}',
              style: TextStyle(
                fontSize: 12.5,
                height: 1.5,
                color: colors.textSecondary,
              ),
            ),
          ),
          ProfileRow(
            icon: PhosphorIconsThin.export,
            title: 'Back up',
            subtitle: 'One file, sealed with a passphrase you choose.',
            onTap: () async {
              await widget.controller.backUp(context);
              await _refresh();
            },
          ),
          ProfileRow(
            icon: PhosphorIconsThin.downloadSimple,
            title: 'Restore from a backup',
            subtitle: 'Replaces what is in this app now.',
            onTap: () async {
              await widget.controller.restore(context);
              await _refresh();
            },
          ),
        ],
      ),
    );
  }
}

/// The biggest file [readPickedBytes] reads.
const kMaxPickedBytes = 20 * 1024 * 1024;

/// The bytes of a picked file, or null if it is bigger than [maxBytes]: a very
/// large file chosen by mistake would otherwise be read whole into memory.
/// Backups and shelf cards are small.
Future<Uint8List?> readPickedBytes(
  PlatformFile f, {
  int maxBytes = kMaxPickedBytes,
}) async {
  if (f.size > maxBytes) return null;
  if (f.bytes != null) return f.bytes;
  final path = f.path;
  return path == null ? null : File(path).readAsBytes();
}
