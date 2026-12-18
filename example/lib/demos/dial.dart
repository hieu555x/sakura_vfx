import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/fx/squashy.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-dial>` — drag the dial toward 2.0 MAX or hit Overdrive ▶: the needle
/// sweeps with engine puffs, red zone backfires at the top (ブォン!!).
class SkDialDemo extends StatefulWidget {
  const SkDialDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkDialDemo> createState() => _SkDialDemoState();
}

class _SkDialDemoState extends State<SkDialDemo>
    with SingleTickerProviderStateMixin {
  double _value = 0.4; // 0..2
  late final Ticker _ticker = createTicker(_tick);
  bool _animating = false;
  bool _btnHover = false;
  int _puffTick = 0;

  void _tick(Duration _) {
    if (_animating) {
      _value = math.min(2.0, _value + 0.035);
      _puffTick++;
      if (_puffTick % 6 == 0) {
        final fx = SakugaFX.instance;
        final c = fx.at(context, 0.5, 0.5);
        fx.puff(
          c + const Offset(-30, 30),
          size: 9,
          life: 0.4,
          drift: const Offset(-30, 20),
        );
      }
      if (_value >= 2.0) {
        _animating = false;
        _overdriveHit();
      }
    }
    setState(() {});
  }

  void _overdriveHit() {
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.5);
    fx.sfx('buon', c + const Offset(0, -60), size: 74);
    fx.ring(c, size: 20, grow: 2.6, stroke: 5, color: Sk.acc, life: 0.5);
    fx.smokePlume(c + const Offset(0, 40), n: 5, size: 12);
  }

  void _overdrive() {
    if (_animating) return;
    setState(() => _animating = true);
    if (!_ticker.isActive) _ticker.start();
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.5);
    fx.sfx('dododo', c + const Offset(0, -70), size: 56);
  }

  void _setFromDrag(Offset global) {
    final box = context.findRenderObject() as RenderBox;
    final local = box.globalToLocal(global);
    final center = Offset(box.size.width / 2, box.size.height * 0.62);
    var a = math.atan2(local.dy - center.dy, local.dx - center.dx);
    // dial sweeps from -220° (0.0) to -40° (2.0) — bottom-left to bottom-right
    var deg = a * 180 / math.pi;
    if (deg < 0) deg += 360;
    // map: 140°..320° going clockwise through 270 (top)
    double t;
    if (deg >= 140 && deg <= 320) {
      t = (deg - 140) / 180;
    } else if (deg > 320) {
      t = 0;
    } else {
      t = 1;
    }
    setState(() {
      _value = t * 2;
      _animating = false;
    });
    widget.said('Dial: ${_value.toStringAsFixed(1)}');
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MouseRegion(
          // .gauge: cursor grab; grabbing while sweeping.
          cursor: _animating
              ? SystemMouseCursors.grabbing
              : SystemMouseCursors.grab,
          child: GestureDetector(
            onPanDown: (d) => _setFromDrag(d.globalPosition),
            onPanUpdate: (d) => _setFromDrag(d.globalPosition),
            child: SizedBox(
              width: 176,
              height: 148,
              child: CustomPaint(painter: _DialPainter(_value)),
            ),
          ),
        ),
        // .wrap gap: 10px between .gauge and .presets.
        const SizedBox(height: 10),
        Squashy(
          low: 0.86,
          child: SkControl(
            onTap: _overdrive,
            // .presets button: 5px 10px padding, 2px ink border, radius 9,
            // no hard shadow; hover background #efeeff.
            decoration: ShapeDecoration(
              color: _btnHover ? const Color(0xFFEFEEFF) : Sk.fill,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
                side: BorderSide(color: Sk.ink, width: 2),
              ),
            ),
            onHover: (h) => setState(() => _btnHover = h),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Overdrive',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    height: 1,
                    color: Sk.text,
                    fontFamily: Sk.fontFamily,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.play_arrow_rounded, size: 17, color: Sk.ink),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// The readout has a bounded string set (0.0..2.0 step .1 + 'MAX!', 2 colors)
// — cache the laid-out TextPainter instead of re-laying-out every frame.
final _readTpCache = <String, TextPainter>{};

TextPainter _readTp(String text, bool hot) {
  return _readTpCache.putIfAbsent('$text\u0000$hot', () {
    return TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w900,
          height: 1,
          color: hot ? Sk.acc : Sk.ink,
          fontFamily: Sk.fontFamily,
        ),
      ),
    )..layout();
  });
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.value);

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.62);
    const radius = 70.0;
    const startDeg = 140.0;
    const sweepDeg = 180.0;

    // ticks (.ticks line: ink, round caps)
    for (var i = 0; i <= 10; i++) {
      final deg = startDeg + sweepDeg * i / 10;
      final a = deg * math.pi / 180;
      final major = i % 2 == 0;
      final r0 = radius - (major ? 12 : 7);
      canvas.drawLine(
        center + Offset(math.cos(a), math.sin(a)) * r0,
        center + Offset(math.cos(a), math.sin(a)) * radius,
        Paint()
          ..color = Sk.ink
          ..strokeWidth = major ? 3.2 : 2
          ..strokeCap = StrokeCap.round,
      );
    }
    // .arc-sh: 11px soft shadow arc under the whole sweep.
    canvas.drawArc(
      Rect.fromCircle(center: center + SkChrome.shadowOff, radius: radius + 8),
      startDeg * math.pi / 180,
      sweepDeg * math.pi / 180,
      false,
      Paint()
        ..color = Sk.shade
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11
        ..strokeCap = StrokeCap.round,
    );
    // .arc-red: 14px acc red zone, butt caps, shown only when hot.
    if (value >= 1.6) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius + 8),
        (startDeg + sweepDeg * 0.8) * math.pi / 180,
        sweepDeg * 0.2 * math.pi / 180,
        false,
        Paint()
          ..color = Sk.acc
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14,
      );
    }
    // .arc-out: 3.4px ink track outline.
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius + 8),
      startDeg * math.pi / 180,
      sweepDeg * math.pi / 180,
      false,
      Paint()
        ..color = Sk.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round,
    );
    // knob at the value angle
    final a = (startDeg + sweepDeg * (value / 2)) * math.pi / 180;
    final knob = center + Offset(math.cos(a), math.sin(a)) * (radius - 14);
    canvas.drawCircle(knob, 9, Paint()..color = Sk.fill);
    canvas.drawCircle(
      knob,
      9,
      Paint()
        ..color = Sk.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = SkChrome.bw,
    );
    // needle (.needle: fill ink — no hot variant)
    canvas.drawLine(
      center,
      center + Offset(math.cos(a), math.sin(a)) * (radius - 20),
      Paint()
        ..color = Sk.ink
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    // hub
    canvas.drawCircle(center, 7, Paint()..color = Sk.ink);
    // .read: bottom 16px, centered, 900 15px/1, ink (hot → acc).
    final tp = _readTp(
      value >= 2.0 ? 'MAX!' : value.toStringAsFixed(1),
      value >= 1.6,
    );
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, size.height - 16 - tp.height),
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) => old.value != value;
}
