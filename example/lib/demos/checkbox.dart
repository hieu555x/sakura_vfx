import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-checkbox>` — the tick slashes itself on with a バシッ.
class SkCheckboxDemo extends StatefulWidget {
  const SkCheckboxDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkCheckboxDemo> createState() => _SkCheckboxDemoState();
}

class _SkCheckboxDemoState extends State<SkCheckboxDemo>
    with TickerProviderStateMixin, SkFrameDt {
  bool _on = false;
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _box = Spring(1, 600, 13); // .box squash — JS setup()
  // svg tick: stroke-dashoffset transition .24s cubic-bezier(.2,.9,.3,1) .08s.
  late final AnimationController _dash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
    value: 0,
  );
  late final Animation<double> _draw = _dash.drive(
    CurveTween(curve: const Cubic(0.2, 0.9, 0.3, 1.0)),
  );

  @override
  void initState() {
    super.initState();
    _dash.addListener(() => setState(() {}));
  }

  void _tick(Duration t) {
    _box.step(skDt(t));
    if (_box.settled) _ticker.stop();
    setState(() {});
  }

  void _toggle() {
    setState(() => _on = !_on);
    _box.x = 0.68; // JS setup(): this.s.x = 0.68 on change
    if (!_ticker.isActive) _ticker.start();
    Future.delayed(const Duration(milliseconds: 80), () {
      if (!mounted) return;
      if (_on) {
        _dash.forward();
      } else {
        _dash.reverse();
      }
    });
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.24, 0.5);
    if (_on) {
      fx.ticks(c + const Offset(6, -4), dir: 0.6, n: 3, r: 3, len: 12);
      fx.sfx('bashi', c + const Offset(24, -30), size: 52);
    } else {
      fx.puffs(c, n: 2, size: 10);
    }
    widget.said('change: ${_on ? 'on' : 'off'}');
  }

  @override
  void dispose() {
    _ticker.dispose();
    _dash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click, // label cursor: pointer
      child: GestureDetector(
        onTap: _toggle,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(
              scale: _box.x,
              child: Container(
                width: 38,
                height: 38,
                decoration: SkChrome.box(radius: 9), // .box: --sk-sh = 6px 7px
                child: CustomPaint(painter: _TickPainter(_draw.value)),
              ),
            ),
            const SizedBox(width: 12), // label gap: 12px
            Text(
              'Remember me',
              style: TextStyle(
                fontSize: 15,
                color: Sk.text,
                fontFamily: Sk.fontFamily,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.v);

  final double v;

  @override
  void paint(Canvas canvas, Size size) {
    if (v <= 0.01) return;
    // svg 26×26, centred in the 38px box (place-items: center).
    final r = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: 26,
      height: 26,
    );
    // svg viewBox 0 0 20 20 — path M3.5 10.5 l4.5 4.5 8.5-10.
    final p = Path()
      ..moveTo(r.left + r.width * 0.175, r.top + r.height * 0.525)
      ..lineTo(r.left + r.width * 0.4, r.top + r.height * 0.75)
      ..lineTo(r.left + r.width * 0.825, r.top + r.height * 0.25);
    final draw = Path();
    for (final m in p.computeMetrics()) {
      draw.addPath(
        m.extractPath(0, m.length * math.min(1.0, math.max(0.0, v))),
        Offset.zero,
      );
    }
    canvas.drawPath(
      draw,
      Paint()
        ..color = Sk
            .ink // --sk-tick: var(--sk-ink)
        ..style = PaintingStyle.stroke
        ..strokeWidth =
            4.6 *
            26 /
            20 // 4.6 user units on the 20-unit viewBox
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.v != v;
}
