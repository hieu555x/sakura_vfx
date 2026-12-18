import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuga_vfx/controls/slider.dart';
import 'package:sakuga_vfx/fx/sakuga_fx.dart';

void main() {
  testWidgets('SkSlider reports drag values', (tester) async {
    double? last;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SkSlider(value: 0.3, fx: false, onChanged: (v) => last = v),
          ),
        ),
      ),
    );
    await tester.drag(find.byType(SkSlider), const Offset(80, 0));
    await tester.pump(const Duration(milliseconds: 100));
    expect(last, isNotNull);
    expect(last!, greaterThan(0.3));
  });

  testWidgets('reports a value clamped to the track', (tester) async {
    double? last;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SkSlider(value: 0.3, fx: false, onChanged: (v) => last = v),
          ),
        ),
      ),
    );
    // Drag far past the right end — the value must clamp to <= 1.0.
    await tester.drag(find.byType(SkSlider), const Offset(500, 0));
    await tester.pump(const Duration(milliseconds: 100));
    expect(last, lessThanOrEqualTo(1.0));
  });

  testWidgets('onChangeEnd fires after a drag', (tester) async {
    double? ended;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SkSlider(
              value: 0.3,
              fx: false,
              onChanged: (_) {},
              onChangeEnd: (v) => ended = v,
            ),
          ),
        ),
      ),
    );
    await tester.drag(find.byType(SkSlider), const Offset(80, 0));
    await tester.pump(const Duration(milliseconds: 100));
    expect(ended, isNotNull);
  });

  testWidgets('fx off leaves the SakugaFX overlay untouched', (tester) async {
    SakugaFX.instance.effects.clear();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Center(child: SkSlider(value: 0.3, fx: false))),
      ),
    );
    await tester.drag(find.byType(SkSlider), const Offset(120, 0));
    await tester.pump(const Duration(milliseconds: 100));
    expect(SakugaFX.instance.effects, isEmpty);
  });

  testWidgets('fx on smears while dragging fast', (tester) async {
    SakugaFX.instance.effects.clear();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: SkSlider(value: 0.3, onChanged: (_) {})),
        ),
      ),
    );
    // A fast drag (> 26 px per update) leaves a smear on the overlay. The
    // first move is consumed by the drag-arena start, the second becomes the
    // first update (no previous point yet) — the third one smears.
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(SkSlider)),
    );
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.up();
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
