import 'package:flutter_test/flutter_test.dart';
import 'package:veda_ui/veda_ui.dart';

void main() {
  tearDown(() => showUnreleasedOverride = null);

  test('a store build names only the released apps', () {
    showUnreleasedOverride = false;
    expect(
      {
        for (final a in LinkApp.values)
          if (appShown(a.id)) a.id,
      },
      {'routine', 'skin', 'learn', 'today'},
    );
    expect(appShown('cycle'), isFalse);
  });

  test('test builds show every app', () {
    showUnreleasedOverride = true;
    expect(LinkApp.values.every((a) => appShown(a.id)), isTrue);
  });
}
