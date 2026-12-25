// The December 2026 audit of Véda Learn: the faults in the shared Learn code,
// each kept from coming back.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:veda_ui/veda_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a search finds a word in either spelling', () {
    learnGroupsShown = {...LearnGroup.values};
    for (final (british, american) in [
      ('fibre', 'fiber'),
      ('colour', 'color'),
      ('moisturiser', 'moisturizer'),
      ('oestrogen', 'estrogen'),
      ('sulphur', 'sulfur'),
      ('flavour', 'flavor'),
      ('chilli', 'chili'),
    ]) {
      final a = learnSearch(british).map((e) => e.id);
      expect(a, isNotEmpty, reason: british);
      expect(learnSearch(american).map((e) => e.id), a, reason: american);
    }
    // half a word, as it is typed
    expect(learnSearch('fibr'), isNotEmpty);
    expect(learnSearch('colou'), isNotEmpty);
  });

  test('a hidden theme is in no list', () {
    learnGroupsShown = {...LearnGroup.values};
    learnThemesHidden = {LearnCategory.readings};
    addTearDown(() => learnThemesHidden = {});
    bool readings(LearnEntry e) => e.category == LearnCategory.readings;
    expect(learnSearch('readings').any(readings), isFalse);
    expect(learnSavedShown({'readings-light', 'skin-pores'}).length, 1);
    for (var d = 0; d < 200; d++) {
      expect(readings(learnNoteOfDay(DateTime(2026, 1, 1 + d))), isFalse);
    }
  });

  test('squalane is not squalene', () {
    expect(learnEntry('ingredient-squalane')!.aka, isEmpty);
  });

  test('on an iPhone the lists are kept out of the preferences', () async {
    final dir = Directory.systemTemp.createTempSync('kept');
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    m.setMockMethodCallHandler(channel, (_) async => dir.path);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      m.setMockMethodCallHandler(channel, null);
      dir.deleteSync(recursive: true);
    });
    // what an older version kept moves over
    SharedPreferences.setMockInitialValues({
      'a': ['one', 'two'],
    });
    final list = KeptList('a');
    expect(await list.load(), ['one', 'two']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('a'), isNull);
    expect(await KeptList('a').load(), ['one', 'two']);
    // two saves close together: the newer one stands
    await Future.wait([
      list.save(['x']),
      list.save(['x', 'y']),
    ]);
    expect(await KeptList('a').load(), ['x', 'y']);
    expect(prefs.getStringList('a'), isNull);
    // a damaged file is as if new, not a crash
    File('${dir.path}/a.json').writeAsStringSync('{');
    expect(await list.load(), isEmpty);
    await list.forget();
    expect(dir.listSync(), isEmpty);
  });

  testWidgets('the shared card is the same picture at any text size', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 780);
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final e = learnEntry('ingredient-squalane')!;
    final heights = <double>{};
    for (final scale in [1.0, 1.3, 2.0]) {
      t.platformDispatcher.textScaleFactorTestValue = scale;
      await t.pumpWidget(
        MaterialApp(
          theme: vedaTheme(AppColors.moss),
          home: LearnShareScreen(key: UniqueKey(), entry: e),
        ),
      );
      await t.pump();
      heights.add(
        t
            .getSize(
              find.descendant(
                of: find.byType(LearnNoteCard),
                matching: find.text(e.body),
              ),
            )
            .height,
      );
    }
    expect(heights, hasLength(1));
  });

  testWidgets('a share that fails says so', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: vedaTheme(AppColors.moss),
        home: LearnShareScreen(
          entry: kLearnEntries.first,
          folder: Directory('no such folder'),
        ),
      ),
    );
    await t.scrollUntilVisible(
      find.byKey(const Key('learnShareSend')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.runAsync(() async {
      await t.tap(find.byKey(const Key('learnShareSend')));
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('could not be shared'), findsOneWidget);
  });
}
