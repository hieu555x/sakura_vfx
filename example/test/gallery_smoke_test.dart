import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:sakuga_vfx/sakuga_vfx.dart';

import 'package:sakuga_vfx_example/gallery_page.dart';

void main() {
  testWidgets('gallery renders both sections and the sfx bar', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(SakugaFXHost(child: const GalleryPage()));
    // Pump a few frames; tickers keep running so pumpAndSettle never settles.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Sakuga VFX'), findsOneWidget);
    expect(find.text('New in v2'), findsOneWidget);
    expect(find.text('Classic collection'), findsOneWidget);
    expect(find.text('Brushed & Potrace-Traced Katakana SFX'), findsOneWidget);
    expect(find.text('All (31)'), findsOneWidget);
    expect(find.text('Katakana SFX (38)'), findsOneWidget);
  });
}
