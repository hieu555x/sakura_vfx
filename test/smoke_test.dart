import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:sakuga_vfx/fx/katakana_data.dart';
import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/fx/squashy.dart';
import 'package:sakuga_vfx/gallery_page.dart';

void main() {
  test('all 38 katakana words are present', () {
    final ids = SakugaFX.sfxBarEntries.map((e) => e.$1).toList();
    expect(ids.length, 38);
    for (final id in ids) {
      expect(kKatakanaWords.containsKey(id), isTrue, reason: 'missing $id');
    }
  });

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
