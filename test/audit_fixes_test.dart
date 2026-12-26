// The medium and low faults of the December 2026 audit, each kept from coming
// back.

import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:veda_ui/veda_ui.dart';

const _brand = VedaBrand(
  appName: 'Véda Lifestyle',
  word: 'LIFESTYLE',
  markAsset: 'assets/branding/lifestyle_mark.png',
  ringTrack: Color(0xFF2B3B6B),
);
const _link = MethodChannel('com.aryavedics.veda_ui/link');
const _launcher = MethodChannel('plugins.flutter.io/url_launcher');

/// Hands back one file, as if the person had picked it.
class _Picks extends FilePicker {
  _Picks(this.file);
  final PlatformFile file;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async => FilePickerResult([file]);
}

PlatformFile _file(String text, {int? size}) {
  final bytes = utf8.encode(text);
  return PlatformFile(
    name: 'a.vedabackup',
    size: size ?? bytes.length,
    bytes: bytes,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  /// The Véda apps on the pretend phone.
  var onPhone = <String>[];
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    onPhone = [];
    messenger.setMockMethodCallHandler(_link, (call) async {
      if (call.method == 'installed') {
        return [
          for (final p in call.arguments['packages'] as List)
            if (onPhone.contains(p)) p,
        ];
      }
      if (call.method == 'read') return {'status': 'missing'};
      if (call.method == 'openApp') return 'missing';
      return null;
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(_link, null));

  Widget app(Widget child) => MaterialApp(
    theme: vedaTheme(AppColors.nightfall),
    builder: (context, c) => VedaBrandScope(brand: _brand, child: c!),
    home: Scaffold(body: child),
  );

  testWidgets('an iPhone without Véda is sent to the App Store', (t) async {
    final opened = <String>[];
    messenger.setMockMethodCallHandler(_launcher, (call) async {
      final args = call.arguments;
      if (args is Map && args['url'] is String && call.method == 'launch') {
        opened.add(args['url'] as String);
      }
      return true;
    });
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await openVeda();
    } finally {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(_launcher, null);
    }
    expect(opened, [kVedaAppStoreUrl]);
  });

  group('which apps are on the phone', () {
    test('is known before anything is linked, and for unlinked apps', () async {
      onPhone = ['com.aryavedics.skin', 'com.aryavedics.sun'];
      final b = LinkBridge(LinkApp.lifestyle);
      expect(b.isInstalled(LinkApp.skin), isNull);
      await b.load();
      await b.refresh();
      expect(b.isInstalled(LinkApp.skin), isTrue);
      expect(b.isInstalled(LinkApp.routine), isFalse);
    });

    testWidgets('linking one app does not make the others look installed', (
      t,
    ) async {
      t.view.physicalSize = const Size(420, 3000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      onPhone = ['com.aryavedics.skin'];
      final b = LinkBridge(LinkApp.lifestyle);
      await b.load();
      await b.setLinked(LinkApp.skin, true);
      await b.refresh();
      expect(b.readOf(LinkApp.routine).status, LinkStatus.unlinked);
      await t.pumpWidget(
        app(
          SingleChildScrollView(
            child: LinkSection(bridge: b, shares: 'x'),
          ),
        ),
      );
      await t.pump();
      expect(find.textContaining('is not linked yet'), findsNothing);
      expect(find.textContaining('not installed'), findsWidgets);
    });

    testWidgets('the Skin tab opens Véda when it is here, and names the switch '
        'that exists', (t) async {
      t.view.physicalSize = const Size(420, 1800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      onPhone = ['com.aryavedics.skin'];
      final b = LinkBridge(LinkApp.lifestyle);
      await b.load();
      await b.refresh();
      await t.pumpWidget(
        app(
          SkinTabScreen(
            link: VedaLinkStore(file: MemoryJsonFile()),
            bridge: b,
          ),
        ),
      );
      await t.pump();
      expect(find.text('Open Véda'), findsOneWidget);
      expect(find.text('Get Véda'), findsNothing);
      expect(find.textContaining('Connect all my Véda apps'), findsOneWidget);
      expect(find.textContaining('Let my other'), findsNothing);
    });
  });

  group('a restore that cannot be used', () {
    late Directory dir;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('restore_bad');
      RestoreInbox.debugDir = dir;
    });
    tearDown(() async {
      RestoreInbox.debugDir = null;
      await dir.delete(recursive: true);
    });

    for (final json in ['{"not":"ours"}', '{half']) {
      test('is dropped, and an earlier undo copy stays: $json', () async {
        final pending = File('${dir.path}/veda_restore_pending.json');
        final undo = File('${dir.path}/veda_before_restore.json');
        await undo.writeAsString(
          jsonEncode({
            'app': 'sun',
            'savedAt': DateTime.now().toUtc().toIso8601String(),
            'json': 'earlier',
          }),
        );
        await pending.writeAsString(
          jsonEncode({'format': 'veda-restore/1', 'app': 'sun', 'json': json}),
        );
        var tries = 0;
        final target = RestoreTarget(
          appKey: 'sun',
          appName: 'Véda Sun',
          exportJson: () => 'now',
          restoreJson: (_) async {
            tries++;
            throw const FormatException('not ours');
          },
        );
        expect(await RestoreInbox.applyIfWaiting(target), isNull);
        expect(await RestoreInbox.applyIfWaiting(target), isNull);
        expect(tries, lessThanOrEqualTo(1));
        expect(pending.existsSync(), isFalse);
        expect(jsonDecode(undo.readAsStringSync())['json'], 'earlier');
        expect(dir.listSync(), hasLength(1));
      });
    }
  });

  group('restoring by hand', () {
    Future<void> pick(WidgetTester t, PlatformFile file) async {
      FilePicker.platform = _Picks(file);
      final c = BackupController(
        appKey: 'sun',
        appName: 'Véda Sun',
        exportJson: () => '{}',
        restoreJson: (_) async {},
      );
      await t.pumpWidget(
        app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => c.restore(context),
              child: const Text('restore'),
            ),
          ),
        ),
      );
      await t.tap(find.text('restore'));
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 300));
      }
    }

    testWidgets('a damaged file with no passphrase says so', (t) async {
      await pick(
        t,
        _file(jsonEncode({'format': 'veda-backup-plain/1', 'app': 'sun'})),
      );
      expect(find.text('That backup file is damaged.'), findsOneWidget);
      expect(find.textContaining('Opening your backup'), findsNothing);
    });

    testWidgets('a file that is too big says so', (t) async {
      await pick(t, _file('x', size: kMaxPickedBytes + 1));
      expect(find.textContaining('too big'), findsOneWidget);
    });
  });

  testWidgets('a backup that cannot be written says so', (t) async {
    final c = BackupController(
      appKey: 'sun',
      appName: 'Véda Sun',
      exportJson: () => '{}',
      restoreJson: (_) async {},
    );
    // no folder to write to on this pretend phone
    const folder = MethodChannel('plugins.flutter.io/path_provider');
    messenger.setMockMethodCallHandler(
      folder,
      (_) async => throw PlatformException(code: 'full'),
    );
    addTearDown(() => messenger.setMockMethodCallHandler(folder, null));
    await t.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => c.backUp(context),
            child: const Text('back up'),
          ),
        ),
      ),
    );
    await t.tap(find.text('back up'));
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.byKey(const Key('backupWithoutPassphrase')));
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(find.textContaining('could not be made'), findsOneWidget);
    expect(await c.lastBackup(), isNull);
  });

  test(
    'a sealed backup uses 600,000 rounds, and older ones still open',
    () async {
      final now = await sealBackup('sun', '{"a":1}', 'a passphrase');
      expect((jsonDecode(now) as Map)['iterations'], 600000);
      expect(await openBackup('sun', now, 'a passphrase'), '{"a":1}');
      final old = await sealBackup(
        'sun',
        '{"a":2}',
        'a passphrase',
        iterations: 150000,
      );
      expect(await openBackup('sun', old, 'a passphrase'), '{"a":2}');
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  test(
    'files made for sharing go after an hour, and nothing else does',
    () async {
      final dir = await Directory.systemTemp.createTemp('shared');
      addTearDown(() => dir.delete(recursive: true));
      final old = DateTime.now().subtract(const Duration(hours: 2));
      Future<File> put(String name, {bool aged = true}) async {
        final f = File('${dir.path}/$name');
        await f.create(recursive: true);
        if (aged) await f.setLastModified(old);
        return f;
      }

      final gone = [
        await put('veda-sun-backup-2026-12-01.vedabackup'),
        await put('veda-sun-export.json'),
        await put('summary-2026-12-01.pdf'),
        await put('skin-summary-2026-12-01.pdf'),
        await put('share_plus/a.vedabackup'),
        await put('file_picker/1/b.vedabackup'),
      ];
      final kept = [
        await put('veda-sun-backup-2026-12-02.vedabackup', aged: false),
        await put('webview.db'),
      ];
      await deleteOldSharedFiles(directory: dir);
      for (final f in gone) {
        expect(f.existsSync(), isFalse, reason: f.path);
      }
      for (final f in kept) {
        expect(f.existsSync(), isTrue, reason: f.path);
      }
    },
  );

  testWidgets('a new Learn search starts with its notes closed', (t) async {
    t.view.physicalSize = const Size(420, 6000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = learnSearch('sleep'), b = learnSearch('sun');
    expect(a.first.id, isNot(b.first.id));
    await t.pumpWidget(
      MaterialApp(
        theme: vedaTheme(AppColors.nightfall),
        home: const LearnSearchScreen(),
      ),
    );
    final field = find.byKey(const Key('learnSearchField'));
    await t.enterText(field, 'sleep');
    await t.pump();
    await t.tap(find.byKey(Key('learn-${a.first.id}')));
    await t.pump(const Duration(milliseconds: 400));
    bool open(Finder f) => t
        .widgetList<Semantics>(
          find.ancestor(of: f, matching: find.byType(Semantics)),
        )
        .any((s) => s.properties.expanded == true);
    expect(open(find.byKey(Key('learn-${a.first.id}'))), isTrue);
    await t.enterText(field, 'sun');
    await t.pump();
    expect(open(find.byKey(Key('learn-${b.first.id}'))), isFalse);
  });

  testWidgets('the notice box stays on its message when the list is rebuilt or '
      'one is closed', (t) async {
    List<NoticeMessage> list(String extra) => [
      for (final id in ['one', 'two', 'three', if (extra != '') extra])
        NoticeMessage(id, Icons.info, 'message $id'),
    ];
    Widget box(List<NoticeMessage> m) => app(
      NoticeCarousel(
        appKey: 'test',
        messages: m,
        leading: const SizedBox(),
        greeting: (_) => 'hello',
      ),
    );
    double track() =>
        t.widget<AnimatedPositioned>(find.byType(AnimatedPositioned)).left!;
    await t.pumpWidget(box(list('')));
    await t.pump();
    await t.pump();
    // not swiped yet: a new message in front is the one shown
    await t.pumpWidget(
      box([const NoticeMessage('new', Icons.info, 'message new'), ...list('')]),
    );
    await t.pumpAndSettle();
    expect(find.text('message new'), findsOneWidget);
    await t.pumpWidget(box(list('')));
    await t.pumpAndSettle();
    await t.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await t.pumpAndSettle();
    expect(find.text('message two'), findsOneWidget);
    expect(track(), greaterThan(0));

    await t.pumpWidget(box(list('four')));
    await t.pumpAndSettle();
    expect(find.text('message two'), findsOneWidget);
    expect(track(), greaterThan(0));

    final close = find.descendant(
      of: find
          .ancestor(of: find.text('message two'), matching: find.byType(Row))
          .first,
      matching: find.byIcon(PhosphorIconsThin.x),
    );
    await t.tap(close);
    await t.pumpAndSettle();
    expect(find.text('message three'), findsOneWidget);
    expect(track(), greaterThan(0));
  });

  testWidgets('only a comparison is called a difference', (t) async {
    await t.pumpWidget(
      app(
        const Column(
          children: [
            ChartCaveat('A reading.', difference: false),
            ChartCaveat('Your days.'),
          ],
        ),
      ),
    );
    expect(find.text('A reading.'), findsOneWidget);
    expect(
      find.text('Your days. A difference, not proof of a cause.'),
      findsOneWidget,
    );
  });
}
