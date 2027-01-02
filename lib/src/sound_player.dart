// The sound player shared by Routine's Nature Mode, Mind's Meditation Garden and any
// other app with a quiet sound page: one calm recording at a time, chosen by
// the time of day or by the person, faded in and out, with mute, play and pause
// and a sleep timer. It knows nothing of any one app's sounds or audio plugin:
// an app gives it its list of tracks, how to find a track's file, which track
// suits the hour, and how to make a voice. That keeps the audio plugin out of
// every app that plays nothing.
//
// How it behaves, so it can be trusted:
//  * Mute only turns the volume to nothing; the recording keeps running, so
//    unmuting is instant and nothing is loaded or stopped.
//  * Pause really pauses the recording and keeps its place.
//  * Every fade belongs to one player and a newer fade always replaces an older
//    one, so two fades can never fight over the volume.
//  * Leaving the app pauses it; coming back carries on if it was playing.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart'
    show AppLifecycleState, WidgetsBinding, WidgetsBindingObserver;
import 'package:shared_preferences/shared_preferences.dart';

/// One audio player, as far as Nature Mode cares. The real one wraps
/// just_audio; tests use a fake.
abstract class SoundVoice {
  Future<void> load(String asset);
  Future<void> play();
  Future<void> pause();
  Future<void> setVolume(double volume);
  Future<void> dispose();
}

/// A voice that can play a recording once and say when it has finished, for a
/// playlist that moves on by itself. Ambient sounds loop and need none of it.
abstract class PlaylistVoice implements SoundVoice {
  /// Loop the recording (the usual for ambient sound) or play it through.
  Future<void> setLooping(bool loop);

  /// Called when a recording that is not looping reaches its end.
  set onEnded(VoidCallback? callback);
}

/// A voice and its own fade. A newer fade replaces an older one.
class _Voice {
  _Voice(this.player);

  final SoundVoice player;
  double gain = 0;
  var _token = 0;
  var gone = false;

  Future<void> fadeTo(double to, Duration over) async {
    final id = ++_token;
    final from = gain;
    // a long fade takes more, smaller steps, so none can be heard
    final steps = math.max(14, over.inMilliseconds ~/ 200);
    for (var i = 1; i <= steps; i++) {
      await Future<void>.delayed(over ~/ steps);
      if (id != _token || gone) return;
      gain = from + (to - from) * i / steps;
      try {
        await player.setVolume(gain);
      } catch (_) {
        return;
      }
    }
  }

  Future<void> dispose() async {
    gone = true;
    _token++;
    try {
      await player.dispose();
    } catch (_) {}
  }
}

/// A player of tracks of type [T] (usually an enum of the app's sounds).
abstract class SoundPlayer<T extends Object> extends ChangeNotifier
    with WidgetsBindingObserver {
  SoundPlayer(T first) : current = first, _first = first;

  /// Every track, in the order the list shows them and "next" walks them.
  List<T> get tracks;

  /// A track the listener may choose from the list but that is never played
  /// without being chosen: not the one that opens the page and not one that
  /// "next" lands on. None, unless an app says so.
  bool choiceOnly(T track) => false;

  /// Where a track's recording is, as an asset path.
  String assetOf(T track);

  /// The track that suits [now].
  T trackFor(DateTime now);

  /// A new voice to play one recording. Tests give a fake.
  SoundVoice makeVoice();

  /// False where the audio plugin does not exist (tests that inject no voice).
  bool get soundOn;

  /// A playlist: each track plays through once and the next one follows, round
  /// and round, instead of one track looping for ever. Needs voices that are
  /// [PlaylistVoice]s.
  bool get playsThrough => false;

  /// Whether the sound carries on when the person leaves the app or locks the
  /// phone (sleep sounds). The app must then keep itself running: a playback
  /// service on Android, the audio background mode on iPhone.
  bool get playsAway => false;

  /// How long the sound takes to fade out when a timer set with [setTimer]
  /// runs out. The fade ends at the chosen time.
  Duration get timerFade => _crossfade;

  static const _mutedKey = 'zen.muted';
  static const _crossfade = Duration(milliseconds: 2800);
  static const _quick = Duration(milliseconds: 500);

  /// The sleep timer's choices, in minutes; null is off.
  static const timerChoices = <int?>[null, 5, 10, 15];

  T current;
  final T _first;
  bool muted = false;

  /// Paused by the person; the recording keeps its place.
  bool paused = false;

  /// Paused only because the app went to the background.
  var _suspended = false;
  int? timerMinutes;

  /// When the timer set with [setTimer] will have ended the sound.
  DateTime? timerEnds;

  /// The timer has run out and the sound is fading away.
  var _ending = false;

  _Voice? _voice;

  /// Every voice that exists, so none can be forgotten: stopping always stops
  /// all of them, even one whose loading finished late.
  final _live = <_Voice>{};

  /// Counts the sound changes; a load that is no longer the newest gives up.
  var _generation = 0;
  Timer? _sleepTimer;
  var _gone = false;
  var _starting = false;
  var _observing = false;

  /// Called when the sleep timer ends the sound; Nature Mode sets it to close
  /// itself while it is on screen.
  VoidCallback? onSleep;

  /// Whether the sound is actually coming out now.
  bool get playing => !paused && !muted && !_suspended && _voice != null;

  /// A sound is loaded: playing, muted or paused. False once stopped.
  ///
  /// Also true while any player exists at all, so nothing can ever be heard
  /// without the player bar (and its stop button) being there.
  bool get active => _voice != null || _live.isNotEmpty;

  double get _target => muted ? 0.0 : 1.0;

  /// Starts the sound for the time of day, unless one is already going.
  Future<void> ensureStarted(DateTime now) async {
    if (_voice != null || _starting) return;
    _starting = true;
    try {
      await start(now);
    } finally {
      _starting = false;
    }
  }

  Future<void> start(DateTime now) async {
    if (!_observing) {
      _observing = true;
      WidgetsBinding.instance.addObserver(this);
    }
    paused = false;
    current = trackFor(now);
    try {
      final prefs = await SharedPreferences.getInstance();
      muted = prefs.getBool(_mutedKey) ?? false;
    } catch (_) {}
    notifyListeners();
    await _load(current);
  }

  /// Plays [s] with a slow cross-fade from whatever was playing.
  Future<void> _load(T s) async {
    if (!soundOn || _gone) return;
    final mine = ++_generation;
    final old = _voice;
    _Voice? v;
    try {
      v = _Voice(makeVoice());
      _live.add(v);
      notifyListeners();
      await v.player.load(assetOf(s));
      final voice = v.player;
      if (playsThrough && voice is PlaylistVoice) {
        await voice.setLooping(false);
        final me = v;
        voice.onEnded = () => _trackEnded(me);
      }
      await v.player.setVolume(0);
      if (_gone || mine != _generation) {
        // stopped, or a newer sound was asked for while this one was loading
        _live.remove(v);
        await v.dispose();
        return;
      }
      _voice = v;
      // the player bar listens: tell it the sound has arrived, however long
      // loading took
      notifyListeners();
      if (!paused && !_suspended) {
        _startPlaying(v);
        unawaited(v.fadeTo(_target, _crossfade));
      }
      if (old != null) unawaited(_retire(old));
    } catch (_) {
      // no sound where the phone cannot play it: the page is still there
      if (v != null) _live.remove(v);
      try {
        await v?.dispose();
      } catch (_) {}
      // whatever showed it as loading must not wait for ever
      if (!_gone) notifyListeners();
    }
  }

  /// A track that was playing through has finished: carry on with the next
  /// one, unless it is no longer the one in hand or the person paused.
  void _trackEnded(_Voice v) {
    if (_gone || v != _voice || paused || _suspended) return;
    if (_ending) {
      unawaited(stop());
      return;
    }
    unawaited(next());
  }

  /// Starts a voice playing without waiting for it. just_audio's play() only
  /// finishes when the sound does, and a loop never does, so waiting for it
  /// would hold everything after it (the fade-in) back for ever.
  void _startPlaying(_Voice v) {
    unawaited(v.player.play().then<void>((_) {}, onError: (Object _) {}));
  }

  Future<void> _retire(_Voice v) async {
    await v.fadeTo(0, _crossfade);
    _live.remove(v);
    await v.dispose();
    if (!_gone) notifyListeners();
  }

  /// Moves on to the next track. It plays, even if it was paused.
  Future<void> next() async {
    final all = tracks;
    var i = all.indexOf(current);
    for (var n = 0; n < all.length; n++) {
      i = (i + 1) % all.length;
      if (!choiceOnly(all[i])) break;
    }
    await choose(all[i]);
  }

  /// The one before in the list.
  Future<void> previous() async {
    final all = tracks;
    var i = all.indexOf(current);
    for (var n = 0; n < all.length; n++) {
      i = (i - 1) % all.length;
      if (!choiceOnly(all[i])) break;
    }
    await choose(all[i]);
  }

  /// Plays [s] now. Choosing a sound plays it, even if it was paused.
  Future<void> choose(T s) async {
    current = s;
    paused = false;
    notifyListeners();
    await _load(s);
  }

  /// Volume to nothing, or back; the recording keeps running.
  Future<void> setMuted(bool value) async {
    muted = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_mutedKey, value);
    } catch (_) {}
    if (_voice == null && !value && !paused) {
      await _load(current);
      return;
    }
    await _voice?.fadeTo(_target, _quick);
  }

  /// Pause, or carry on from the same place.
  Future<void> togglePlay() async {
    paused = !paused;
    notifyListeners();
    final v = _voice;
    if (v == null) {
      if (!paused) await _load(current);
      return;
    }
    if (paused) {
      await v.fadeTo(0, _quick);
      if (paused) {
        try {
          await v.player.pause();
        } catch (_) {}
      }
    } else if (!_suspended) {
      _startPlaying(v);
      unawaited(v.fadeTo(_target, _quick));
    }
  }

  /// Leaving the app silences the sound; coming back carries on if it was
  /// playing.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (playsAway) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      suspend();
    } else if (state == AppLifecycleState.resumed) {
      resume();
    }
  }

  /// Stops the sound for good, with a short fade; the player bar goes away.
  Future<void> stop() async {
    _sleepTimer?.cancel();
    timerMinutes = null;
    timerEnds = null;
    _ending = false;
    paused = false;
    _generation++; // a sound still loading is dropped when it arrives
    _voice = null;
    // every voice there is, not only the current one; let go of before the
    // listeners hear of it, or [active] would still be true for them
    final all = [..._live];
    _live.clear();
    notifyListeners();
    await Future.wait([
      for (final v in all) v.fadeTo(0, _quick).then((_) => v.dispose()),
    ]);
  }

  /// The app went to the background: stop the sound at once.
  Future<void> suspend() async {
    _suspended = true;
    final v = _voice;
    if (v == null) return;
    v.gain = 0;
    try {
      await v.player.setVolume(0);
      await v.player.pause();
    } catch (_) {}
  }

  /// The app came back: carry on if it was playing.
  Future<void> resume() async {
    if (!_suspended) return;
    _suspended = false;
    final v = _voice;
    if (v == null || paused) return;
    _startPlaying(v);
    unawaited(v.fadeTo(_target, _quick));
  }

  /// Off, 5, 10, 15 minutes, round and round.
  void cycleTimer() {
    final i = timerChoices.indexOf(timerMinutes);
    timerMinutes = timerChoices[(i + 1) % timerChoices.length];
    _sleepTimer?.cancel();
    final m = timerMinutes;
    if (m != null) {
      _sleepTimer = Timer(Duration(minutes: m), () async {
        await _voice?.fadeTo(0, _crossfade);
        await stop();
        if (!_gone) onSleep?.call();
      });
    }
    notifyListeners();
  }

  /// Ends the sound [minutes] from now, fading over [timerFade]; null plays on.
  /// Setting it again while the sound is fading away brings the sound back.
  void setTimer(int? minutes) {
    _sleepTimer?.cancel();
    if (_ending) {
      _ending = false;
      unawaited(_voice?.fadeTo(_target, _quick));
    }
    timerMinutes = minutes;
    timerEnds = null;
    if (minutes != null) {
      final whole = Duration(minutes: minutes);
      final fade = timerFade < whole ? timerFade : whole;
      timerEnds = DateTime.now().add(whole);
      _sleepTimer = Timer(whole - fade, () async {
        _ending = true;
        await _voice?.fadeTo(0, fade);
        if (!_ending || _gone) return; // stopped, or given longer meanwhile
        await stop();
        if (!_gone) onSleep?.call();
      });
    }
    notifyListeners();
  }

  /// Back to a fresh start, for tests.
  @visibleForTesting
  Future<void> resetForTest() async {
    await stop();
    muted = false;
    paused = false;
    _suspended = false;
    onSleep = null;
    current = _first;
  }

  @override
  void dispose() {
    if (_observing) WidgetsBinding.instance.removeObserver(this);
    _gone = true;
    _sleepTimer?.cancel();
    _voice = null;
    final all = [..._live];
    _live.clear();
    for (final v in all) {
      unawaited(v.fadeTo(0, _quick).then((_) => v.dispose()));
    }
    super.dispose();
  }
}
