import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:veda_ui/veda_ui.dart';

BackupController _controller({required bool strict}) => BackupController(
  appKey: 'cycle',
  appName: 'Véda Cycle',
  exportJson: () => '{}',
  restoreJson: (_) async {},
  strict: strict,
);

Future<void> _openDialog(WidgetTester t, BackupController c) async {
  await t.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => c.backUp(context).catchError((_) => false),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('go'));
  await t.pumpAndSettle();
}

List<String> _watchFileWriting(WidgetTester t) {
  final asked = <String>[];
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  final messenger = t.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (c) async {
    asked.add(c.method);
    throw PlatformException(code: 'stop');
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  return asked;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('a normal app may back up with no passphrase', (t) async {
    await _openDialog(t, _controller(strict: false));
    expect(find.byKey(const Key('backupWithoutPassphrase')), findsOneWidget);
  });

  testWidgets('a strict app (Véda Cycle) always asks for a passphrase', (
    t,
  ) async {
    await _openDialog(t, _controller(strict: true));
    expect(find.text('Choose a passphrase'), findsOneWidget);
    expect(find.byKey(const Key('backupWithoutPassphrase')), findsNothing);
    expect(find.textContaining('leave the passphrase out'), findsNothing);
  });

  // Writing the file starts by asking for the temporary folder, so that call
  // says whether a backup was being made.
  for (final strict in [true, false]) {
    for (final (how, close) in <(String, Future<void> Function(WidgetTester))>[
      ('a tap outside', (t) => t.tapAt(const Offset(5, 5))),
      ('Back', (t) async => t.binding.handlePopRoute()),
      ('Cancel', (t) => t.tap(find.text('Cancel'))),
    ]) {
      testWidgets('$how makes no backup (strict: $strict)', (t) async {
        final asked = _watchFileWriting(t);
        await _openDialog(t, _controller(strict: strict));
        await close(t);
        await t.pumpAndSettle();
        expect(find.text('Choose a passphrase'), findsNothing);
        expect(asked, isEmpty);
      });
    }
  }

  testWidgets('"No passphrase" still makes one in a normal app', (t) async {
    final asked = _watchFileWriting(t);
    await _openDialog(t, _controller(strict: false));
    await t.tap(find.byKey(const Key('backupWithoutPassphrase')));
    await t.pumpAndSettle();
    expect(asked, isNotEmpty);
  });
}
