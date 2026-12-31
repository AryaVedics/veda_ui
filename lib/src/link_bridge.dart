// Véda Link, live: how the Véda apps on one phone share with each other, with
// no file in between. See BRIDGE.md for the design and the rules.
//
// Each app publishes ONE feed, the kind of entry it owns, through an Android
// content provider (android/.../VedaLinkProvider.kt) that only apps signed
// with the same key can read. Reading is a direct query to the other app's
// provider, made whenever this app opens or comes back to the front.
//
// Two switches, both off until the person turns them on:
//   share  "Share my entries with my other Véda apps"  (publish this app's feed)
//   use    "Use entries from my other Véda apps"       (read the others' feeds)
//
// Nothing here touches a network: the data goes from one app's private
// storage, through the phone provider mechanism, into the other app.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'json_store.dart' show deleteOldSharedFiles;
import 'restore_inbox.dart';
import 'veda_link.dart';

/// The apps of the family, with the id each publishes under.
enum LinkApp {
  // Véda itself is first: the Link list (and every list built from `values`)
  // shows the apps in this order, and Véda is the one the others hang off.
  skin(
    'skin',
    'com.aryavedics.skin.link',
    'Véda',
    'Skin readings, food and check-ins',
  ),
  sun('sun', 'com.aryavedics.sun.link', 'Véda Sun', 'Sunscreen and UV days'),
  lifestyle(
    'lifestyle',
    'com.aryavedics.lifestyle.link',
    'Véda Lifestyle',
    'Wellness Score, check-ins and food',
  ),
  // Véda Cycle only reads: it publishes nothing to any app (BRIDGE.md, "Véda
  // Cycle reads, never shares"), so no other app lists it or asks it for a feed.
  cycle(
    'cycle',
    'com.aryavedics.cycle.link',
    'Véda Cycle',
    'Reads only, shares nothing',
    publishes: false,
  ),
  routine(
    'routine',
    'com.aryavedics.routine.link',
    'Véda Routine',
    'Products and routine days',
  ),
  // Véda Sleep and Hair share a little (bedtimes and nights; which care was
  // done on which day) when the person turns sharing on. Allergy gives
  // medicine times, dates and the foods on its list, each only while its own
  // switch is on.
  sleep(
    'sleep',
    'com.aryavedics.sleep.link',
    'Véda Sleep',
    'Bedtimes and nights',
  ),
  allergy(
    'allergy',
    'com.aryavedics.allergy.link',
    'Véda Allergy',
    'Medicine times, dates and foods you react to',
  ),
  hair('hair', 'com.aryavedics.hair.link', 'Véda Hair', 'Hair-care days'),
  // Véda Learn only publishes: the dates on which the person read.
  learn('learn', 'com.aryavedics.learn.link', 'Véda Learn', 'Days you read'),
  // Véda Kitchen only publishes: the dishes sent to Lifestyle, and the shopping
  // list while the person shows it in Today.
  kitchen(
    'kitchen',
    'com.aryavedics.kitchen.link',
    'Véda Kitchen',
    'Dishes you send, and your shopping list',
  ),
  // Véda Garden only publishes: the harvests sent to Kitchen, and what is
  // running low in the shed while the person shows it in Today.
  garden(
    'garden',
    'com.aryavedics.garden.link',
    'Véda Garden',
    'Harvests you send, and what your shed is low on',
  ),
  // Véda Pantry publishes its shopping list while the person shows it in Today,
  // and the names of what is on the shelves while they show those in Kitchen.
  pantry(
    'pantry',
    'com.aryavedics.pantry.link',
    'Véda Pantry',
    'Your shopping list, and what is on your shelves',
  ),
  // Véda Pets only publishes: what comes round and what is running low, each
  // while the person shows it in Today or offers it to Pantry.
  pets(
    'pets',
    'com.aryavedics.pets.link',
    'Véda Pets',
    'What comes round for your pets, and what is running low',
  ),
  // Véda Smile only publishes, in the same way as Pets.
  smile(
    'smile',
    'com.aryavedics.smile.link',
    'Véda Smile',
    'Dentist visits and what comes round, and what is running low',
  ),
  // Véda Curio only publishes: how many doses are still to take, as a number,
  // while the person shows it in Today. Never what they are.
  curio(
    'curio',
    'com.aryavedics.curio.link',
    'Véda Curio',
    'How many doses are still to take, never which',
  ),
  // Véda Beauty publishes the next occasion and what is running low, each while
  // the person shows it in Today. It reads Véda's skin results.
  beauty(
    'beauty',
    'com.aryavedics.beauty.link',
    'Véda Beauty',
    'Your next occasion, and what is running low',
  ),
  // Véda Biome publishes that an appointment or test is near and which
  // supplements are running low, each only while the person shows it in Today.
  // Never what the appointment is, and nothing of the diary.
  biome(
    'biome',
    'com.aryavedics.biome.link',
    'Véda Biome',
    'That an appointment is near, and supplements running low',
  ),
  // Véda Eyes publishes when the next check-up is, how many times drops are still
  // to take and which lenses and drops run low, each only while the person shows
  // it in Today. Never which drops are to take, and nothing of the diary.
  eyes(
    'eyes',
    'com.aryavedics.eyes.link',
    'Véda Eyes',
    'Your next check-up, drops still to take, and what is running low',
  ),
  // Véda Storybook publishes the question of the day and that a visit is near,
  // each only while the person shows it in Today, and the family recipes they
  // send to Kitchen. Never a story, a letter, a photo or a recording.
  storybook(
    'storybook',
    'com.aryavedics.storybook.link',
    'Véda Storybook',
    'The question of the day, that a visit is near, and recipes you send',
  ),
  today(
    'today',
    'com.aryavedics.today.link',
    'Véda Today',
    'Reads a line from each app for the day, shares nothing',
    publishes: false,
  );

  const LinkApp(
    this.id,
    this.authority,
    this.name,
    this.gives, {
    this.publishes = true,
  });

  final String id;

  /// False for an app that only reads (Véda Cycle): it never publishes a feed,
  /// and the other apps neither list it nor ask it for one.
  final bool publishes;
  final String authority;
  final String name;

  /// What that app gives the others, in a few words.
  final String gives;

  /// Its Android package, which the provider checks callers against.
  String get package => 'com.aryavedics.$id';
}

/// What reading another app's feed came back with.
enum LinkStatus {
  /// Not asked yet (reading is off, or no refresh has run).
  unknown,

  /// Their feed is here.
  connected,

  /// Installed, and allowed, but the person has sharing off in that app.
  sharingOff,

  /// Installed, but signed with a different key, so Android refuses.
  notAllowed,

  /// Not installed.
  notInstalled,

  /// Installed, but an older version that does not share yet.
  oldVersion,

  /// Installed, but did not answer in time (try again).
  noAnswer,

  /// The person has unlinked this app from the other one.
  unlinked,

  /// Linked, but this app does not use that app's entries, so none are fetched.
  notRead,
}

class LinkFeed {
  const LinkFeed({
    required this.app,
    required this.updatedAt,
    required this.data,
  });

  final LinkApp app;
  final DateTime updatedAt;

  /// What that app chose to publish (see each app's `linkFeed`).
  final Map<String, Object?> data;
}

class LinkRead {
  const LinkRead(this.status, [this.feed]);

  final LinkStatus status;
  final LinkFeed? feed;
}

class LinkBridge extends ChangeNotifier {
  LinkBridge(
    this.self, {
    Set<LinkApp>? reads,
    MethodChannel? channel,
    DateTime Function()? clock,
  }) : _reads = reads,
       _channel = channel ?? const MethodChannel('com.aryavedics.veda_ui/link'),
       _clock = clock ?? DateTime.now;

  /// The app this is running inside.
  final LinkApp self;

  /// The apps whose entries this one really uses. Only these are fetched; the
  /// rest are still listed and can be linked or unlinked, but their data is
  /// never asked for, so an app does not receive what it has no use for. Null
  /// means every app that publishes.
  final Set<LinkApp>? _reads;

  final MethodChannel _channel;
  final DateTime Function() _clock;

  static const _shareKey = 'veda_link_share';
  static const _useKey = 'veda_link_use';
  static const _offKey = 'veda_link_off';
  static const _allKey = 'veda_link_all';
  static const _knownKey = 'veda_link_known';

  /// The apps that joined the link while no list of the known ones was kept
  /// yet, in the order they came.
  static const _joined = [
    LinkApp.kitchen, LinkApp.garden, LinkApp.pantry, LinkApp.pets, //
    LinkApp.smile, LinkApp.curio, LinkApp.beauty, LinkApp.biome,
    LinkApp.eyes, LinkApp.storybook, LinkApp.allergy,
  ];

  bool _share = false;
  bool _use = false;
  bool get share => _share;
  bool get use => _use;

  final Map<LinkApp, LinkRead> _others = {};
  LinkRead readOf(LinkApp app) =>
      _others[app] ?? const LinkRead(LinkStatus.unknown);

  Set<LinkApp>? _installed;

  /// Whether [app] is on this phone, linked or not; null when the phone has not
  /// said.
  bool? isInstalled(LinkApp app) => _installed?.contains(app);

  Future<void> _lookInstalled() async {
    try {
      final found = await _channel.invokeListMethod<String>('installed', {
        'packages': [for (final a in others) a.package],
      });
      if (found == null) return;
      _installed = {
        for (final a in others)
          if (found.contains(a.package)) a,
      };
      notifyListeners();
    } catch (_) {
      // No plugin here: what was known before stands.
    }
  }

  /// The feed of [app], if it is connected right now.
  LinkFeed? feedOf(LinkApp app) => readOf(app).feed;

  /// True for an app that only reads (Véda Cycle): it shares nothing, ever.
  bool get readOnly => !self.publishes;

  /// The other apps this one can look at: the ones that publish something.
  Iterable<LinkApp> get others =>
      LinkApp.values.where((a) => a != self && a.publishes);

  /// The linked apps this one actually fetches entries from.
  Iterable<LinkApp> get readsFrom =>
      others.where((a) => _reads == null || _reads.contains(a));

  Map<String, Object?>? _lastPublished;

  /// Whether the person chose every app, so one that joins later is linked too.
  /// Someone who chose apps one by one has not said yes to a new one.
  bool _all = true;

  /// The apps the person has unlinked from this one, one by one.
  final Set<LinkApp> _unlinked = {};

  /// Whether this app and [app] are linked: connecting is on, and this pair
  /// has not been switched off.
  bool isLinked(LinkApp app) =>
      (readOnly || _share) && _use && !_unlinked.contains(app);

  int get linkedCount => others.where(isLinked).length;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _share = !readOnly && (prefs.getBool(_shareKey) ?? false);
    _use = prefs.getBool(_useKey) ?? false;
    if (readOnly && (prefs.getBool(_shareKey) ?? false)) {
      // An older version of this app did publish with this switch on: make
      // sure nothing it left is still being served, once.
      await prefs.remove(_shareKey);
      await _write(null);
    }
    _unlinked
      ..clear()
      ..addAll([
        for (final id in prefs.getStringList(_offKey) ?? const <String>[])
          ...LinkApp.values.where((a) => a.id == id),
      ]);
    _all = prefs.getBool(_allKey) ?? _unlinked.isEmpty;
    final known = prefs.getStringList(_knownKey);
    final fresh = _all
        ? const <LinkApp>[]
        : [
            for (final a in others)
              if (!_unlinked.contains(a) &&
                  (known == null ? _cameLater(a) : !known.contains(a.id)))
                a,
          ];
    _unlinked.addAll(fresh);
    if (known == null || known.length != others.length || fresh.isNotEmpty) {
      await _saveUnlinked();
    }
    // whoever is new may not read what is served already
    if (fresh.isNotEmpty && _share && _lastPublished != null) {
      await _write(_lastPublished);
    }
    notifyListeners();
  }

  /// Whether [app] joined after the list of unlinked apps was last saved, going
  /// by the newest app on it. Only for a list from before [_knownKey].
  bool _cameLater(LinkApp app) =>
      _joined.indexOf(app) > _joined.lastIndexWhere(_unlinked.contains);

  Future<void> _saveUnlinked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_offKey, [for (final a in _unlinked) a.id]);
    await prefs.setBool(_allKey, _all);
    await prefs.setStringList(_knownKey, [for (final a in others) a.id]);
  }

  /// "Connect all my Véda apps": every pair on, or everything off.
  Future<void> connectAll(bool on) async {
    _all = true;
    _unlinked.clear();
    await _saveUnlinked();
    await setShare(on);
    await setUse(on);
  }

  /// Links or unlinks this app with just [app]. Linking one while nothing is
  /// connected connects that one only.
  Future<void> setLinked(LinkApp app, bool on) async {
    if (on && !((readOnly || _share) && _use)) {
      _all = false;
      _unlinked
        ..clear()
        ..addAll(others.where((a) => a != app));
      await _saveUnlinked();
      await setShare(true);
      await setUse(true);
      return;
    }
    if (on) {
      _unlinked.remove(app);
    } else {
      _unlinked.add(app);
    }
    if (others.every(_unlinked.contains)) {
      // Nothing left linked: that is the same as connecting nothing.
      await connectAll(false);
      return;
    }
    _others[app] = on
        ? const LinkRead(LinkStatus.unknown)
        : const LinkRead(LinkStatus.unlinked);
    notifyListeners();
    await _saveUnlinked();
    // Who may read our feed changes now, and whose feed we read.
    await _write(_share ? _lastPublished : null);
    if (on) await refresh();
    notifyListeners();
  }

  // A switch must move the instant it is tapped: the flag changes and the
  // screen is told FIRST, and the slower work (saving, publishing, asking the
  // other apps) follows. Waiting for it before redrawing left the switch
  // looking dead until the next rebuild.
  Future<void> setShare(bool on) async {
    if (readOnly) return; // this app shares nothing
    _share = on;
    notifyListeners();
    await (await SharedPreferences.getInstance()).setBool(_shareKey, on);
    // On: publish what we have. Off: stop serving anything at once.
    await _write(on ? _lastPublished : null);
    notifyListeners();
  }

  Future<void> setUse(bool on) async {
    _use = on;
    if (on) {
      for (final app in others) {
        _others[app] = readsFrom.contains(app)
            ? const LinkRead(LinkStatus.unknown) // "checking…"
            : const LinkRead(LinkStatus.notRead);
      }
    } else {
      _others.clear();
    }
    notifyListeners();
    await (await SharedPreferences.getInstance()).setBool(_useKey, on);
    if (on) await refresh();
  }

  /// Hand over this app's feed. Remembered, and only served if sharing is on.
  Future<void> publish(Map<String, Object?> data) async {
    if (readOnly) return;
    _lastPublished = data;
    if (_share) await _write(data);
  }

  Future<void> _write(Map<String, Object?>? data) async {
    final text = data == null
        ? null
        : jsonEncode({
            'schema': 'veda-link/2',
            'app': self.id,
            'updated_at': _clock().toUtc().toIso8601String(),
            'data': data,
          });
    try {
      await _channel
          .invokeMethod('publish', {
            'feed': text,
            'blocked': [for (final a in _unlinked) a.package],
            // the iPhone files each app's feed under its own id
            'app': self.id,
          })
          .timeout(const Duration(seconds: 6));
    } on TimeoutException {
      debugPrint('Véda Link: publishing took too long');
    } on MissingPluginException {
      // Not on Android (tests, other platforms): nothing to serve.
    } on PlatformException catch (e) {
      debugPrint('Véda Link: could not publish: ${e.message}');
    }
  }

  /// Looks which family apps are on this phone and, if reading is on, asks
  /// each for its feed.
  Future<void> refresh() async {
    final looking = _lookInstalled();
    if (!_use) return looking;
    // All at once, each result shown as soon as it arrives: waking another
    // app can take a moment, and one slow app must not hold up the rest.
    await Future.wait([
      looking,
      for (final app in others)
        (_unlinked.contains(app)
                ? Future.value(const LinkRead(LinkStatus.unlinked))
                : !readsFrom.contains(app)
                ? Future.value(const LinkRead(LinkStatus.notRead))
                : _readOne(app))
            .then((r) {
              if (!_use) return;
              _others[app] = r;
              notifyListeners();
            }),
    ]);
  }

  Future<LinkRead> _readOne(LinkApp app) async {
    try {
      final r = await _channel
          .invokeMapMethod<String, Object?>('read', {
            'authority': app.authority,
            // so the other app can tell whether it has unlinked this one
            'as': self.id,
          })
          .timeout(const Duration(seconds: 8));
      switch (r?['status']) {
        case 'ok':
          final j = jsonDecode(r!['feed'] as String) as Map<String, Object?>;
          return LinkRead(
            LinkStatus.connected,
            LinkFeed(
              app: app,
              updatedAt: DateTime.fromMillisecondsSinceEpoch(
                r['updated_at'] as int,
              ),
              data: ((j['data'] as Map?) ?? const {}).cast<String, Object?>(),
            ),
          );
        case 'empty':
          return const LinkRead(LinkStatus.sharingOff);
        case 'denied':
          return const LinkRead(LinkStatus.notAllowed);
        case 'old_version':
          return const LinkRead(LinkStatus.oldVersion);
        default:
          return const LinkRead(LinkStatus.notInstalled);
      }
    } on TimeoutException {
      return const LinkRead(LinkStatus.noAnswer);
    } on MissingPluginException {
      return const LinkRead(LinkStatus.notInstalled);
    } catch (_) {
      return const LinkRead(LinkStatus.notInstalled);
    }
  }
}

/// Keeps the feeds fresh: reads the others when the app opens and every time
/// it comes back to the front, which is when the person is looking.
class LinkRefresher extends StatefulWidget {
  const LinkRefresher({
    super.key,
    required this.bridge,
    required this.child,
    this.onResume,
    this.readings,
    this.restoreInto,
  });

  final LinkBridge bridge;
  final Widget child;

  /// Where Véda's readings go when its feed is connected, so the charts fill
  /// in by themselves (the import file stays as the fallback).
  final VedaLinkStore? readings;

  /// Also run on open and resume, e.g. to republish a feed that depends on
  /// today's date.
  final VoidCallback? onResume;

  /// A restore Véda left for this app is applied on open and resume.
  /// Cycle never passes this: it is not part of the master backup.
  final RestoreTarget? restoreInto;

  @override
  State<LinkRefresher> createState() => _LinkRefresherState();
}

class _LinkRefresherState extends State<LinkRefresher>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.bridge.addListener(_takeReadings);
    unawaited(deleteOldSharedFiles());
    _go();
  }

  void _takeReadings() {
    final data = widget.bridge.feedOf(LinkApp.skin)?.data;
    if (data != null) widget.readings?.takeLive(data);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.bridge.removeListener(_takeReadings);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _go();
  }

  Future<void> _go() async {
    // A restore Véda left comes first, so the feed published next carries the
    // restored data.
    final target = widget.restoreInto;
    if (target != null) await RestoreInbox.applyIfWaiting(target);
    await widget.bridge.load();
    widget.onResume?.call();
    await widget.bridge.refresh();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
