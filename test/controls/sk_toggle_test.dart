import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuga_vfx/controls/toggle.dart';
import 'package:sakuga_vfx/fx/sakuga_fx.dart';

/// The 150×163 widget reserves 89 px of headroom; the tappable switch is the
/// 108×54 box below it, so taps must land on its centre, not the widget's.
Future<void> _tapSwitch(WidgetTester tester) async {
  final topLeft = tester.getTopLeft(find.byType(SkToggle));
  await tester.tapAt(topLeft + const Offset(75, 89 + 27));
}

void main() {
  testWidgets('SkToggle reports the next value', (tester) async {
    bool? next;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SkToggle(
              value: false,
              fx: false,
              onChanged: (v) => next = v,
            ),
          ),
        ),
      ),
    );
    await _tapSwitch(tester);
    await tester.pump(const Duration(milliseconds: 100));
    expect(next, isTrue);
  });

  testWidgets('reports false when starting on', (tester) async {
    bool? next;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SkToggle(value: true, fx: false, onChanged: (v) => next = v),
          ),
        ),
      ),
    );
    await _tapSwitch(tester);
    await tester.pump(const Duration(milliseconds: 100));
    expect(next, isFalse);
  });

  testWidgets('fx off leaves the SakugaFX overlay untouched', (tester) async {
    SakugaFX.instance.effects.clear();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Center(child: SkToggle(value: false, fx: false))),
      ),
    );
    await _tapSwitch(tester);
    await tester.pump(const Duration(milliseconds: 100));
    expect(SakugaFX.instance.effects, isEmpty);
  });

  testWidgets('fx on spawns overlay effects on flip', (tester) async {
    SakugaFX.instance.effects.clear();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: SkToggle(value: false, onChanged: (_) {})),
        ),
      ),
    );
    await _tapSwitch(tester);
    await tester.pump(const Duration(milliseconds: 50));
    expect(SakugaFX.instance.effects, isNotEmpty);
    // Effects expire on their own; pump until the SakugaFX ticker stops so no
    // transient callback is left when the test ends.
    for (var i = 0; i < 40 && SakugaFX.instance.hasLive; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(SakugaFX.instance.hasLive, isFalse);
  });
}
