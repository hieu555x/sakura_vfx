import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-pull-refresh>` — drag the feed down: the card turns to liquid;
/// release past the line and it snaps back with a splash crown and バシャッ.
class SkPullRefreshDemo extends StatefulWidget {
  const SkPullRefreshDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkPullRefreshDemo> createState() => _SkPullRefreshDemoState();
}

class _SkPullRefreshDemoState extends State<SkPullRefreshDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  double _pull = 0; // live px while dragging
  int _count = 0;
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _s = Spring(0, 260, 12);

  void _tick(Duration t) {
    _s.step(skDt(t));
    if (_s.settled) _ticker.stop();
    setState(() {});
  }

  void _release() {
    final pull = _pull;
    _pull = 0;
    if (pull > 64) {
      _count++;
      final fx = SakugaFX.instance;
      final c = fx.at(context, 0.5, 0.25);
      fx.droplets(c, n: 10, speed: 240);
      fx.ring(
        c,
        size: 14,
        grow: 3,
        stroke: 5,
        color: SkFxColors.shadeDeep,
        life: 0.55,
      );
      fx.sfx('basha', c + const Offset(0, 40), size: 76);
      widget.said('Refreshed (#$_count)');
    }
    _s.x = pull;
    _s.to = 0;
    _s.v = -pull * 8;
    if (!_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pull = _pull + _s.x;
    return GestureDetector(
      onVerticalDragUpdate: (d) {
        setState(() {
          _pull = math.max(0, math.min(120, _pull + d.delta.dy));
        });
      },
      onVerticalDragEnd: (_) => _release(),
      child: Transform.translate(
        offset: Offset(0, pull * 0.7),
        child: Transform.scale(
          scale: 1 + pull * 0.0009,
          child: Container(
            width: 256,
            decoration: SkChrome.box(),
            child: Column(
              children: [
                Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Sk.ink, width: 2.2),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Feed',
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          color: Sk.text,
                          fontFamily: Sk.fontFamily,
                        ),
                      ),
                      const Icon(
                        Icons.refresh_rounded,
                        size: 18,
                        color: Sk.ink,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < 3; i++)
                        Container(
                          margin: const EdgeInsets.only(bottom: 7),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Sk.ink.withValues(alpha: 0.16),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(9),
                            color: Sk.fill,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Cut ${100 + i + _count * 3}',
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.2,
                                  fontWeight: FontWeight.w600,
                                  color: Sk.text,
                                  fontFamily: Sk.fontFamily,
                                ),
                              ),
                              Text(
                                'key ${i + 1 + _count}',
                                style: TextStyle(
                                  fontSize: 11,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                  color: Sk.dim,
                                  fontFamily: Sk.fontFamily,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Text(
                        pull > 64 ? 'release to refresh' : 'drag me down ↓',
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: pull > 64 ? Sk.acc : Sk.dim,
                          fontFamily: Sk.fontFamily,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
