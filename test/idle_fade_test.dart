import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:veda_ui/veda_ui.dart';

void main() {
  testWidgets('controls sit back when left alone and return on a touch', (
    t,
  ) async {
    var taps = 0;
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: IdleFade(
          child: Center(
            child: SitsBack(
              child: GestureDetector(
                key: const Key('control'),
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: const SizedBox(width: 50, height: 50),
              ),
            ),
          ),
        ),
      ),
    );
    double opacity() =>
        t.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;
    expect(opacity(), 1);
    await t.pump(const Duration(seconds: 6));
    expect(opacity(), 0.3);
    // still tappable while faded, and a touch brings it back
    await t.tap(find.byKey(const Key('control')));
    await t.pump();
    expect(taps, 1);
    expect(opacity(), 1);
    await t.pump(const Duration(seconds: 6));
    expect(opacity(), 0.3);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('with no IdleFade a control stays at full', (t) async {
    await t.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SitsBack(child: SizedBox(width: 10, height: 10)),
      ),
    );
    await t.pump(const Duration(seconds: 10));
    expect(t.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity, 1);
  });
}
