import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-star-rating>` — hover wind-charges the stars; clicking 5 lands a
/// Z-slash and a cross nova (シャキン!/キラァン!!).
class SkStarRatingDemo extends StatefulWidget {
  const SkStarRatingDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkStarRatingDemo> createState() => _SkStarRatingDemoState();
}

class _SkStarRatingDemoState extends State<SkStarRatingDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  int _value = 0;
  int _hover = 0;
  late final Ticker _ticker = createTicker(_tick);
  final List<Spring> _pops = List.generate(5, (_) => Spring(1, 380, 11));

  void _tick(Duration t) {
    final dt = skDt(t);
    var any = false;
    for (final s in _pops) {
      s.step(dt);
      if (!s.settled) any = true;
    }
    if (!any) _ticker.stop();
    setState(() {});
  }

  void _rate(int i) {
    final fx = SakugaFX.instance;
    setState(() => _value = (i + 1 == _value) ? i : i + 1);
    _pops[i].x = 0.55;
    _pops[i].to = 1;
    _pops[i].v = 6;
    if (!_ticker.isActive) _ticker.start();
    final c = fx.at(context, (i + 0.5) / 5, 0.5);
    if (_value == 5) {
      // Z-slash + cross nova
      fx.smear(
        c + const Offset(-70, -40),
        c + const Offset(60, 30),
        width: 6,
        color: SkFxColors.ink,
      );
      fx.smear(
        c + const Offset(-60, 40),
        c + const Offset(70, -40),
        width: 6,
        color: SkFxColors.ink,
      );
      Future.delayed(const Duration(milliseconds: 120), () {
        fx.nova(c, size: 1.35);
        fx.sfx('kiraan', c - const Offset(0, 10), size: 96);
      });
    } else {
      fx.sfx('shakin', c + const Offset(0, -40), size: 54);
      fx.ticks(c, dir: -1.0, n: 3, r: 4, len: 13);
    }
    widget.said('Rated: $_value / 5');
  }

  // .star.hov → var(--sk-soft); .star.on → var(--sk-acc); base → var(--sk-card).
  Color _starFill(int i) {
    final lit = i < (_hover > 0 ? _hover : _value);
    final wind = _hover > 0 && i < _hover && i >= _value;
    return lit ? Sk.acc : (wind ? Sk.shade : Sk.fill);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: SkChrome.box(radius: 999, shadowOff: const Offset(5, 6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++) ...[
            // .pill gap: 4px
            if (i > 0) const SizedBox(width: 4),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => _hover = i + 1),
              onExit: (_) => setState(() => _hover = 0),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _rate(i),
                child: Transform.scale(
                  scale: _pops[i].x,
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    // .star path — transition: fill .08s
                    child: TweenAnimationBuilder<Color?>(
                      tween: ColorTween(end: _starFill(i)),
                      duration: const Duration(milliseconds: 80),
                      curve: Curves.ease,
                      builder: (context, color, _) => CustomPaint(
                        painter: _PillStarPainter(fill: color ?? Sk.fill),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PillStarPainter extends CustomPainter {
  _PillStarPainter({required this.fill});

  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    // .star svg — 26×26 glyph inside the 32×32 cell (2px padding). Center by
    // the path's bounds (like an SVG viewBox): the origin sits above the
    // visual centre because the top point is longer than the bottom legs.
    final path = starPath(size.width * 0.427);
    final bounds = path.getBounds();
    canvas.save();
    canvas.translate(
      size.width / 2 - bounds.center.dx,
      size.height / 2 - bounds.center.dy,
    );
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = Sk.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.3
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PillStarPainter old) => old.fill != fill;
}
