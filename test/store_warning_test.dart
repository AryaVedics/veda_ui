import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:veda_ui/veda_ui.dart';

class _Store extends JsonStore<List<String>> {
  _Store(super.file);
  @override
  List<String> get empty => const [];
  @override
  List<String> fromJson(Map<String, Object?> json) =>
      (json['rows'] as List).cast<String>();
  @override
  Map<String, Object?> toJson(List<String> value) => {'rows': value};
  Future<void> add(String s) => set([...data, s]);
}

class _FullPhone extends MemoryJsonFile {
  bool full = true;
  @override
  Future<void> write(String t) async {
    if (full) throw const FileSystemException('no space');
    await super.write(t);
  }
}

Widget _app(_Store store) => MaterialApp(
  scaffoldMessengerKey: vedaMessengerKey,
  theme: vedaTheme(AppColors.midnight),
  home: Scaffold(
    body: ListView(
      children: [
        StoreWarning(store: store, what: 'check-ins'),
        DataSection(
          appName: 'Véda Test',
          store: store,
          exportFileName: 'x.json',
          backupKey: 'test',
          whatIsDeleted: 'All.',
        ),
      ],
    ),
  ),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('nothing shows while the data is fine', (t) async {
    final store = _Store(MemoryJsonFile('{"rows":["a"]}'));
    await store.load();
    await t.pumpWidget(_app(store));
    expect(find.byKey(const Key('storeWarning')), findsNothing);
  });

  testWidgets('unreadable data is said, and never backed up or exported', (
    t,
  ) async {
    final store = _Store(MemoryJsonFile('{"rows":[1'));
    await store.load();
    await t.pumpWidget(_app(store));
    await t.pumpAndSettle();
    expect(find.textContaining('check-ins could not be read'), findsOneWidget);
    expect(store.exportJson, throwsA(isA<DataUnreadable>()));

    await t.tap(find.text('Export my data'));
    await t.pump();
    expect(find.textContaining('nothing to put in the file'), findsOneWidget);

    final c = BackupController(
      appKey: 'test',
      appName: 'Véda Test',
      exportJson: store.exportJson,
      restoreJson: store.restoreJson,
    );
    expect(await c.backUp(t.element(find.byType(StoreWarning))), isFalse);
    await t.pump();
    expect(find.text('Choose a passphrase'), findsNothing);

    await store.restoreJson('{"rows":["back"]}');
    await t.pump();
    expect(find.byKey(const Key('storeWarning')), findsNothing);
  });

  testWidgets('a failed save shows at once and clears when one works', (
    t,
  ) async {
    final file = _FullPhone();
    final store = _Store(file);
    await store.load();
    await t.pumpWidget(_app(store));
    final failing = store.add('a');
    await t.pump(const Duration(seconds: 2));
    await failing;
    await t.pump();
    expect(find.textContaining('could not be saved'), findsOneWidget);
    file.full = false;
    await store.add('b');
    await t.pump();
    expect(find.byKey(const Key('storeWarning')), findsNothing);
  });

  test('a restore from Véda still works over unreadable data', () async {
    final dir = await Directory.systemTemp.createTemp('veda_restore');
    RestoreInbox.debugDir = dir;
    addTearDown(() async {
      RestoreInbox.debugDir = null;
      await dir.delete(recursive: true);
    });
    final store = _Store(MemoryJsonFile('{"rows":[1'));
    await store.load();
    await File('${dir.path}/veda_restore_pending.json').writeAsString(
      jsonEncode({
        'format': 'veda-restore/1',
        'app': 'test',
        'json': '{"rows":["back"]}',
      }),
    );
    final done = await RestoreInbox.applyIfWaiting(
      RestoreTarget(
        appKey: 'test',
        appName: 'Véda Test',
        exportJson: store.exportJson,
        restoreJson: store.restoreJson,
      ),
    );
    expect(done, isNotNull);
    expect(store.data, ['back']);
    expect(store.loadFailed, isFalse);
    expect(await RestoreInbox.undoAvailableSince(), isNull);
  });
}
