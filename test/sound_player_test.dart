import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:veda_ui/veda_ui.dart';

class _Voice implements PlaylistVoice {
  String? asset;
  bool looping = true;
  bool playing = false;
  bool disposed = false;

  VoidCallback? onEnded_;

  @override
  set onEnded(VoidCallback? callback) => onEnded_ = callback;

  @override
  Future<void> setLooping(bool loop) async => looping = loop;

  @override
  Future<void> load(String a) async => asset = a;

  @override
  Future<void> play() {
    playing = true;
    return Completer<void>().future;
  }

  @override
  Future<void> pause() async => playing = false;

  @override
  Future<void> setVolume(double v) async {}

  @override
  Future<void> dispose() async {
    disposed = true;
    playing = false;
  }
}

class _Player extends SoundPlayer<String> {
  _Player({this.through = false}) : super('a');

  final bool through;
  final voices = <_Voice>[];

  @override
  List<String> get tracks => const ['a', 'b', 'c'];

  @override
  String assetOf(String track) => 'assets/$track.mp3';

  @override
  String trackFor(DateTime now) => 'a';

  @override
  SoundVoice makeVoice() => _Voice()..also(voices.add);

  @override
  bool get soundOn => true;

  @override
  bool get playsThrough => through;
}

extension on _Voice {
  void also(void Function(_Voice) f) => f(this);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('whoever listens hears that a stopped sound is gone', () async {
    final p = _Player();
    await p.start(DateTime(2026));
    expect(p.active, isTrue);
    var last = true;
    p.addListener(() => last = p.active);
    await p.stop();
    expect(last, isFalse);
  });

  Future<void> settle(WidgetTester t) async {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
  }

  testWidgets('an ambient sound loops and never moves on by itself', (t) async {
    final p = _Player();
    await t.runAsync(() => p.start(DateTime(2026, 12, 5, 10)));
    await settle(t);
    expect(p.voices.single.looping, isTrue);
    expect(p.voices.single.onEnded_, isNull);
    await t.runAsync(p.stop);
  });

  testWidgets('a playlist plays each track through and then the next', (
    t,
  ) async {
    final p = _Player(through: true);
    await t.runAsync(() => p.start(DateTime(2026, 12, 5, 10)));
    await settle(t);
    expect(p.current, 'a');
    expect(p.voices.last.looping, isFalse);
    await t.runAsync(() async => p.voices.last.onEnded_!());
    await settle(t);
    expect(p.current, 'b');
    await t.runAsync(() async => p.voices.last.onEnded_!());
    await settle(t);
    expect(p.current, 'c');
    // and round again
    await t.runAsync(() async => p.voices.last.onEnded_!());
    await settle(t);
    expect(p.current, 'a');
    await t.runAsync(p.stop);
  });

  testWidgets('a paused playlist, or a track already replaced, stays put', (
    t,
  ) async {
    final p = _Player(through: true);
    await t.runAsync(() => p.start(DateTime(2026, 12, 5, 10)));
    await settle(t);
    final first = p.voices.last;
    await t.runAsync(() => p.choose('c'));
    await settle(t);
    // the old voice finishing late does nothing
    await t.runAsync(() async => first.onEnded_?.call());
    await settle(t);
    expect(p.current, 'c');
    await t.runAsync(p.togglePlay);
    await t.runAsync(() async => p.voices.last.onEnded_!());
    await settle(t);
    expect(p.current, 'c');
    await t.runAsync(p.stop);
  });
}
