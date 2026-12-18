import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuga_vfx/controls/button.dart';
import 'package:sakuga_vfx/fx/sakuga_fx.dart';

void main() {
  testWidgets('SkButton fires onPressed on release', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SkButton(
              label: 'SAVE',
              fx: false,
              onPressed: () => pressed++,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(SkButton));
    // Expire the 90 ms invert frame and the 760 ms check-landing timers.
    await tester.pump(const Duration(milliseconds: 900));
    expect(pressed, 1);
  });

  testWidgets('fx off leaves the SakugaFX overlay untouched', (tester) async {
    SakugaFX.instance.effects.clear();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: SkButton(label: 'SAVE', fx: false)),
        ),
      ),
    );
    await tester.tap(find.byType(SkButton));
    await tester.pump(const Duration(milliseconds: 900));
    expect(SakugaFX.instance.effects, isEmpty);
  });

  testWidgets('fx on spawns overlay effects on release', (tester) async {
    SakugaFX.instance.effects.clear();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: SkButton(label: 'SAVE')),
        ),
      ),
    );
    await tester.tap(find.byType(SkButton));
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
