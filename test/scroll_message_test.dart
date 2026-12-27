import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:veda_ui/veda_ui.dart';

final _long = 'A message that goes on for a good while. ' * 14;

void main() {
  Future<ScrollPosition> show(WidgetTester t, String text) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(
      MaterialApp(
        theme: vedaTheme(AppColors.nightfall),
        home: Scaffold(
          body: ListView(
            children: [
              NoticeCarousel(
                appKey: 'test',
                messages: [
                  NoticeMessage('a', PhosphorIconsThin.drop, text),
                  const NoticeMessage('b', PhosphorIconsThin.drop, 'Second'),
                ],
                leading: const Text('RING'),
              ),
              const SizedBox(height: 3000),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    return t
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(ScrollMessage),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
  }

  ScrollPosition page(WidgetTester t) =>
      t.state<ScrollableState>(find.byType(Scrollable).first).position;

  testWidgets('a long message scrolls to its last word, not the page', (
    t,
  ) async {
    final p = await show(t, _long);
    expect(t.takeException(), isNull);
    expect(p.maxScrollExtent, greaterThan(0));
    await t.drag(find.byType(ScrollMessage), const Offset(0, -2000));
    await t.pumpAndSettle();
    expect(p.pixels, closeTo(p.maxScrollExtent, 0.01));
    expect(page(t).pixels, 0);
  });

  testWidgets('a short message sits still and lets the page scroll', (t) async {
    final p = await show(t, 'Short');
    expect(p.maxScrollExtent, 0);
    await t.drag(find.byType(ScrollMessage), const Offset(0, -200));
    await t.pumpAndSettle();
    expect(page(t).pixels, greaterThan(0));
  });

  testWidgets('swiping sideways still turns to the next message', (t) async {
    await show(t, _long);
    await t.drag(find.byType(ScrollMessage), const Offset(-500, 0));
    await t.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
  });

  testWidgets('a long message still opens when tapped', (t) async {
    SharedPreferences.setMockInitialValues({});
    var taps = 0;
    await t.pumpWidget(
      MaterialApp(
        theme: vedaTheme(AppColors.nightfall),
        home: Scaffold(
          body: NoticeCarousel(
            appKey: 'test',
            messages: [
              NoticeMessage(
                'a',
                PhosphorIconsThin.drop,
                _long,
                onTap: (_) => taps++,
              ),
            ],
            leading: const Text('RING'),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byType(ScrollMessage));
    await t.drag(find.byType(ScrollMessage), const Offset(0, -40));
    await t.pumpAndSettle();
    await t.tap(find.byType(ScrollMessage));
    expect(taps, 2);
  });
}
