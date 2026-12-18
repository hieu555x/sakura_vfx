import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'shared.dart';

/// `<sakuga-rating>` — each star pops with squash; the 5th lands a nova.
class SkRatingDemo extends StatefulWidget {
  const SkRatingDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkRatingDemo> createState() => _SkRatingDemoState();
}

class _SkRatingDemoState extends State<SkRatingDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  int _value = 0;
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
    final c = fx.at(context, (i + 0.5) / 5, 0.5);
    _pops[i].x = 0.55;
    _pops[i].to = 1;
    _pops[i].v = 6;
    if (!_ticker.isActive) _ticker.start();
    fx.sfx('pon', c + const Offset(0, -36), size: 44, hollow: true);
    if (_value == 5) {
      fx.nova(c, size: 1.2);
      fx.sfx('kiraan', c + const Offset(0, -58), size: 84);
    }
    widget.said('change: $_value');
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _rate(i),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Transform.scale(
                scale: _pops[i].x,
                child: CustomPaint(painter: _StarPainter(i < _value)),
              ),
            ),
          ),
      ],
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.lit);

  final bool lit;

  @override
  void paint(Canvas canvas, Size size) {
    // 44px cell with 2px padding → a 40px glyph: outer radius 1.902r ≈ 40.
    // Center by the path's bounds: the origin sits above the visual centre
    // because the top point is longer than the bottom legs.
    final path = starPath(size.width * 0.478);
    final bounds = path.getBounds();
    canvas.save();
    canvas.translate(
      size.width / 2 - bounds.center.dx,
      size.height / 2 - bounds.center.dy,
    );
    canvas.drawPath(path, Paint()..color = lit ? Sk.shadeDeep : Sk.fill);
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
  bool shouldRepaint(_StarPainter old) => old.lit != lit;
}
