import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-swipe-deck>` — drag or flick cards away; the card smears as it flies.
class SkSwipeDeckDemo extends StatefulWidget {
  const SkSwipeDeckDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkSwipeDeckDemo> createState() => _SkSwipeDeckDemoState();
}

class _SkSwipeDeckDemoState extends State<SkSwipeDeckDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  final _cards = const ['Genga 01', 'Genga 02', 'Genga 03'];
  int _top = 0;
  double _dx = 0;
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _s = Spring(0, 300, 12);
  Offset? _lastSmear;

  void _tick(Duration t) {
    _s.step(skDt(t));
    if (_s.settled) _ticker.stop();
    setState(() {});
  }

  void _drag(double dx) {
    final fx = SakugaFX.instance;
    final now = fx.at(context, 0.5, 0.4);
    if (_lastSmear != null && (now.dx - _lastSmear!.dx).abs() > 30) {
      fx.smear(_lastSmear!, now, width: 40, color: SkFxColors.shade);
      _lastSmear = now;
    }
    _lastSmear ??= now;
    setState(() => _dx += dx);
  }

  void _release() {
    if (_dx.abs() > 90) {
      final dir = _dx > 0 ? 1 : -1;
      final fx = SakugaFX.instance;
      final c = fx.at(context, 0.5, 0.4);
      fx.smear(
        c,
        c + Offset(dir * 150, -14),
        width: 46,
        color: SkFxColors.shade,
      );
      fx.sfx('hyun', c + Offset(dir * 70, -44), size: 52);
      fx.ticks(
        c + Offset(dir * 60, 0),
        dir: dir > 0 ? -0.2 : math.pi + 0.2,
        n: 3,
        r: 6,
        len: 16,
      );
      setState(() {
        _top = (_top + 1) % _cards.length;
        _dx = 0;
      });
      widget.said('Swiped ${dir > 0 ? 'right' : 'left'}');
    } else {
      _s.x = _dx;
      _s.to = 0;
      _s.v = -3;
      if (!_ticker.isActive) _ticker.start();
      setState(() => _dx = 0);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      height: 158,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          for (var depth = 2; depth >= 0; depth--)
            Builder(
              builder: (context) {
                final isTop = depth == 0;
                final cardIndex = (_top + depth) % 3;
                final x = isTop ? _dx + _s.x : 0.0;
                final y = isTop ? 0.0 : depth * 7.0;
                return Transform.translate(
                  offset: Offset(x, y),
                  child: Transform.scale(
                    scale: isTop ? 1.0 : 1.0 - depth * 0.04,
                    alignment: Alignment.topCenter,
                    child: Opacity(
                      opacity: depth == 2 ? 0.95 : 1.0,
                      child: _DeckCard(
                        key: ValueKey(cardIndex),
                        _cards[cardIndex],
                        onDrag: isTop ? _drag : null,
                        onRelease: isTop ? _release : null,
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _DeckCard extends StatelessWidget {
  const _DeckCard(this.label, {super.key, this.onDrag, this.onRelease});

  final String label;
  final ValueChanged<double>? onDrag;
  final VoidCallback? onRelease;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: onDrag != null
          ? (d) => onDrag!(d.delta.dx)
          : null,
      onHorizontalDragEnd: onRelease != null ? (_) => onRelease!() : null,
      child: Container(
        width: 210,
        height: 158,
        padding: const EdgeInsets.all(18),
        decoration: SkChrome.box(radius: 18, shadowOff: const Offset(5, 6)),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 22,
                height: 1.1,
                fontWeight: FontWeight.w900,
                color: Sk.ink,
                fontFamily: Sk.fontFamily,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'swipe me →',
              style: TextStyle(
                fontSize: 12,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: Sk.dim,
                fontFamily: Sk.fontFamily,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
