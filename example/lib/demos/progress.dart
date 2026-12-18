import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'shared.dart';

// The pct label only changes when the rounded value does — cache the laid-out
// TextPainter per label instead of re-laying-out text every frame.
final _pctTpCache = <String, TextPainter>{};

TextPainter _pctTp(String text) {
  return _pctTpCache.putIfAbsent(text, () {
    return TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 21,
          height: 1.1,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.21,
          color: Sk.ink,
          fontFamily: Sk.displayFamily,
        ),
      ),
    )..layout();
  });
}

/// `<sakuga-progress demo>` — a load that plays in surges; puffs at each burst,
/// a cloud rides the fill head and ドーン when it finishes.
class SkProgressDemo extends StatefulWidget {
  const SkProgressDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkProgressDemo> createState() => _SkProgressDemoState();
}

class _SkProgressDemoState extends State<SkProgressDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  late final Ticker _ticker = createTicker(_tick);
  double _v = 0;
  double _nextSurge = 0.2;
  bool _running = true;
  final math.Random _rnd = math.Random();
  double _cloud = 0;

  void _tick(Duration t) {
    final dt = skDt(t);
    if (_running) {
      if (_v >= _nextSurge) {
        _v = math.min(1.0, _v + 0.06 + _rnd.nextDouble() * 0.16);
        _nextSurge = math.min(1.0, _v + 0.12 + _rnd.nextDouble() * 0.2);
        final fx = SakugaFX.instance;
        final c = fx.at(context, _v.clamp(0.0, 1.0), 0.42);
        fx.puff(c, size: 13, life: 0.5);
        _cloud = math.min(1, _cloud + 0.5);
      } else {
        _v += (0.096 + _rnd.nextDouble() * 0.06) * dt; // was per-frame
        _cloud = math.max(0, _cloud - 0.6 * dt); // was per-frame
      }
      if (_v >= 1) {
        _v = 1;
        _running = false;
        final fx = SakugaFX.instance;
        final c = fx.at(context, 0.85, 0.42);
        fx.sfx('doon', c + const Offset(0, -40), size: 74);
        fx.shards(c, n: 7);
        widget.said('sakuga:done');
        Future.delayed(const Duration(milliseconds: 1400), _restart);
      }
    } else {
      // Between runs: one final repaint, then idle the ticker until the next
      // surge cycle instead of spinning setState at 60fps forever.
      _ticker.stop();
      return;
    }
    setState(() {});
  }

  void _restart() {
    if (!mounted) return;
    setState(() {
      _v = 0;
      _running = true;
      _nextSurge = 0.2;
    });
    if (!_ticker.isActive) _ticker.start();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ticker.start());
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _restart,
      child: SizedBox(
        width: 280,
        height: 207,
        child: CustomPaint(painter: _ProgressPainter(_v, _cloud)),
      ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter(this.v, this.cloud);

  final double v;
  final double cloud;

  @override
  void paint(Canvas canvas, Size size) {
    const barH = 38.0;
    const barTop = 70.0; // `.prog { padding-top: 70px }`
    final barRect = Rect.fromLTWH(0, barTop, size.width, barH);
    final bar = RRect.fromRectAndRadius(barRect, const Radius.circular(19));
    canvas.drawRRect(bar, Paint()..color = Sk.fill);
    canvas.save();
    canvas.clipRRect(bar);
    final w = size.width * v;
    canvas.drawRect(
      Rect.fromLTWH(0, barTop - 2, w, barH + 4),
      Paint()..color = Sk.acc,
    );
    if (w > 40) {
      final shine = Paint()..color = Colors.white.withValues(alpha: 0.92);
      canvas.save();
      canvas.translate(22, 5);
      canvas.transform(Matrix4.skewX(-0.5).storage);
      canvas.drawRect(Rect.fromLTWH(0, 0, 9, 11), shine);
      canvas.drawRect(Rect.fromLTWH(15, 0, 6, 11), shine);
      canvas.restore();
    }
    canvas.restore();
    canvas.drawRRect(
      bar,
      Paint()
        ..color = Sk.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    // pct label, skewed italic — `.pct`: margin-top 64, border 2.5, padding
    // 3px 13px 4px, shadow 5px 5px 0 var(--sk-fill) (accent pink).
    final tp = _pctTp('${(v * 100).round()}%');
    final c = Offset(size.width / 2, barTop + barH + 64 + 17.5);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.transform(Matrix4.skewX(-0.21).storage);
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: tp.width + 31,
      height: 35,
    );
    canvas.drawRect(rect.shift(const Offset(5, 5)), Paint()..color = Sk.acc);
    canvas.drawRect(rect, Paint()..color = Sk.fill);
    canvas.drawRect(
      rect,
      Paint()
        ..color = Sk.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
    // cloud above the fill head when surging
    if (cloud > 0.05) {
      final head = Offset(w, barTop + 2);
      final paint = Paint()..color = Sk.shade.withValues(alpha: 0.8);
      final k = cloud.clamp(0.0, 1.0);
      canvas.drawCircle(head + const Offset(-6, -8), 11 * k, paint);
      canvas.drawCircle(head + const Offset(8, -10), 8 * k, paint);
    }
  }

  @override
  bool shouldRepaint(_ProgressPainter old) => old.v != v || old.cloud != cloud;
}
