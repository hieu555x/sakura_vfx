import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'katakana_data.dart';

// Hoisted: a RegExp was being re-compiled inside collect() for every command
// chunk of every parse.
final RegExp _numRe = RegExp(r'-?\d+\.?\d*');

/// A katakana glyph parsed once at unit scale, shared by every painter
/// (SFX chips and the FX overlay). The word set is closed (38 entries), so
/// the cache is naturally bounded.
class FxGlyph {
  const FxGlyph(this.path, this.bounds);

  final Path path;
  final Rect bounds;
}

final Map<String, FxGlyph> _glyphCache = <String, FxGlyph>{};

/// The unit-scale path of [word] — parsed on first use, then cached. Draw it
/// through `canvas.scale(k)` instead of re-parsing per frame; stroke widths
/// must be divided by the same `k` to keep their on-screen width.
FxGlyph fxGlyph(String word) {
  final cached = _glyphCache[word];
  if (cached != null) return cached;
  final entry = kKatakanaWords[word];
  if (entry == null) return FxGlyph(Path(), Rect.zero);
  final path = parseSvgPath(entry[2] as String, 1.0);
  final glyph = FxGlyph(path, path.getBounds());
  _glyphCache[word] = glyph;
  return glyph;
}

/// Parses the Potrace-generated SVG path data of a katakana word
/// (absolute M/L/C/Z commands) into a [Path], scaled by [scale].
Path parseSvgPath(String d, double scale) {
  final path = Path();
  final nums = <double>[];
  var i = 0;
  final n = d.length;

  void collect() {
    nums.clear();
    var start = i;
    while (i < n) {
      final c = d.codeUnitAt(i);
      final isNum =
          (c >= 0x30 && c <= 0x39) ||
          c == 0x2D ||
          c == 0x2E ||
          c == 0x20 ||
          c == 0x2C;
      if (!isNum) break;
      i++;
    }
    final chunk = d.substring(start, i);
    for (final m in _numRe.allMatches(chunk)) {
      nums.add(double.parse(m.group(0)!));
    }
  }

  while (i < n) {
    final cmd = d[i];
    switch (cmd) {
      case 'M':
        i++;
        collect();
        for (var k = 0; k + 1 < nums.length; k += 2) {
          if (k == 0) {
            path.moveTo(nums[k] * scale, nums[k + 1] * scale);
          } else {
            path.lineTo(nums[k] * scale, nums[k + 1] * scale);
          }
        }
      case 'L':
        i++;
        collect();
        for (var k = 0; k + 1 < nums.length; k += 2) {
          path.lineTo(nums[k] * scale, nums[k + 1] * scale);
        }
      case 'C':
        i++;
        collect();
        for (var k = 0; k + 5 < nums.length; k += 6) {
          path.cubicTo(
            nums[k] * scale,
            nums[k + 1] * scale,
            nums[k + 2] * scale,
            nums[k + 3] * scale,
            nums[k + 4] * scale,
            nums[k + 5] * scale,
          );
        }
      case 'Z':
        i++;
        path.close();
      default:
        i++;
    }
  }
  return path;
}

/// Paints a katakana word centered in [rect] (chip canvas style).
void paintKatakana(
  Canvas canvas,
  String word,
  Rect rect, {
  required Color ink,
  required Color edge,
  bool hollow = false,
  bool dotted = false,
}) {
  final entry = kKatakanaWords[word];
  if (entry == null) return;
  final w = (entry[0] as num).toDouble();
  final h = (entry[1] as num).toDouble();
  final scale = math.min(rect.width / w, rect.height / h);
  if (scale <= 0 || scale.isNaN || scale.isInfinite) return;
  final glyph = fxGlyph(word);
  final center = rect.center - glyph.bounds.center * scale;
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale);
  if (dotted) {
    final edgePaint = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10 / scale
      ..strokeCap = StrokeCap.round;
    for (final metric in glyph.path.computeMetrics()) {
      var dist = 0.0;
      final dash = 4.5 / scale, gap = 4.5 / scale;
      while (dist < metric.length) {
        canvas.drawPath(
          metric.extractPath(dist, math.min(dist + dash, metric.length)),
          edgePaint,
        );
        dist += dash + gap;
      }
    }
    canvas.drawPath(glyph.path, Paint()..color = ink);
  } else if (hollow) {
    canvas.drawPath(
      glyph.path,
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9 / scale
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      glyph.path,
      Paint()
        ..color = edge
        ..style = PaintingStyle.fill,
    );
  } else {
    canvas.drawPath(
      glyph.path,
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9 / scale
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(glyph.path, Paint()..color = ink);
  }
  canvas.restore();
}
