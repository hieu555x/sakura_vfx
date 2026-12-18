import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-tooltip>` — the "?" button; hover/focus/tap pops the hint above
/// with a small spring and カチッ.
class SkTooltipDemo extends StatefulWidget {
  const SkTooltipDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkTooltipDemo> createState() => _SkTooltipDemoState();
}

class _SkTooltipDemoState extends State<SkTooltipDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  bool _open = false;
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _s = Spring(0, 360, 12);

  void _tick(Duration t) {
    _s.step(skDt(t));
    if (_s.settled) _ticker.stop();
    setState(() {});
  }

  void _toggle(bool open) {
    setState(() => _open = open);
    _s.to = open ? 1 : 0;
    _s.v = open ? 8 : -6;
    if (!_ticker.isActive) _ticker.start();
    if (open) {
      final fx = SakugaFX.instance;
      final c = fx.at(context, 0.5, 0.35);
      fx.sfx('kachi', c + const Offset(0, -44), size: 48, hollow: true);
    }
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
        SizedBox(
          height: 90,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              if (_s.x > 0.02)
                Positioned(
                  bottom: 58, // `bottom: calc(100% + 16px)` above the 42px ?
                  child: Transform.scale(
                    scale: _s.x01,
                    alignment: Alignment.bottomCenter,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SkControl(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: SkChrome.box(radius: 13),
                          child: Text(
                            'Helpful hint!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Sk.text,
                              fontFamily: Sk.fontFamily,
                            ),
                          ),
                        ),
                        // `.tip::after`/`::before` — the outlined arrow tail.
                        SizedBox(
                          height: 12,
                          width: 18,
                          child: CustomPaint(painter: _TipArrowPainter()),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        MouseRegion(
          onEnter: (_) => _toggle(true),
          onExit: (_) => _toggle(false),
          child: GestureDetector(
            onTap: () => _toggle(!_open),
            child: Container(
              width: 42,
              height: 42,
              decoration: SkChrome.box(
                radius: 99,
                shadowOff: const Offset(4, 5),
              ),
              child: Center(
                child: Text(
                  '?',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Sk.ink,
                    fontFamily: Sk.fontFamily,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// `.tip::after` (18×12 ink triangle) with `.tip::before` (12×8.5 card
/// triangle) drawn over it — the outlined caret under the bubble.
class _TipArrowPainter extends CustomPainter {
  const _TipArrowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final outer = Path()
      ..moveTo(cx - 9, 0)
      ..lineTo(cx + 9, 0)
      ..lineTo(cx, size.height)
      ..close();
    canvas.drawPath(outer, Paint()..color = Sk.ink);
    final inner = Path()
      ..moveTo(cx - 6, -0.1)
      ..lineTo(cx + 6, -0.1)
      ..lineTo(cx, 8.5)
      ..close();
    canvas.drawPath(inner, Paint()..color = Sk.fill);
  }

  @override
  bool shouldRepaint(_TipArrowPainter old) => false;
}
