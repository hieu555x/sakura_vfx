import 'package:flutter_test/flutter_test.dart';
import 'package:sakuga_vfx/fx/katakana_data.dart';
import 'package:sakuga_vfx/fx/sakuga_fx.dart';

void main() {
  test('all 38 katakana words are present', () {
    final ids = SakugaFX.sfxBarEntries.map((e) => e.$1).toList();
    expect(ids.length, 38);
    for (final id in ids) {
      expect(kKatakanaWords.containsKey(id), isTrue, reason: 'missing $id');
    }
  });
}
