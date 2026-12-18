import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/fx/squashy.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-popover>` — Actions ▾ unfurls a scroll (シュルル!); picking an
/// action rolls it back up into a smoke ring.
class SkPopoverDemo extends StatefulWidget {
  const SkPopoverDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkPopoverDemo> createState() => _SkPopoverDemoState();
}

class _SkPopoverDemoState extends State<SkPopoverDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  bool _open = false;
  String? _hoverItem;
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _s = Spring(0, 380, 12);

  void _tick(Duration t) {
    _s.step(skDt(t));
    if (_s.settled) _ticker.stop();
    setState(() {});
  }

  void _toggle(bool open) {
    setState(() => _open = open);
    _s.to = open ? 1 : 0;
    _s.v = open ? 8 : -8;
    if (!_ticker.isActive) _ticker.start();
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.3);
    if (open) {
      fx.ribbon(c - const Offset(30, 0), dir: math.pi / 2, len: 60, curl: 0.9);
      fx.ribbon(c + const Offset(30, 0), dir: math.pi / 2, len: 60, curl: 0.9);
      fx.sfx('shururu', c + const Offset(100, 10), size: 54);
    } else {
      fx.ring(
        c,
        size: 16,
        grow: 2.4,
        stroke: 5,
        color: SkFxColors.shade,
        life: 0.5,
      );
    }
  }

  // .item:hover, .item.active share one highlight; the demo keeps Delete
  // marked active.
  bool _highlighted(String a) => a == _hoverItem || a == 'Delete';

  void _action(String a) {
    _toggle(false);
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.4);
    fx.ticks(c, dir: -1.2, n: 3, r: 3, len: 12);
    widget.said('Action: $a');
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
        Squashy(
          low: 0.87,
          child: SkControl(
            onTap: () => _toggle(!_open),
            // .trig: pill radius, 4px 5px hard shadow.
            decoration: SkChrome.box(
              radius: 999,
              shadowOff: const Offset(4, 5),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Actions',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1,
                    color: Sk.text,
                    fontFamily: Sk.fontFamily,
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: const Icon(
                    Icons.expand_more_rounded,
                    size: 19,
                    color: Sk.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 2),
        ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: _s.x01,
            child: Stack(
              children: [
                Padding(
                  // .pop: margin-top 12px total from the trigger (2px above
                  // the stack + 10px here, leaving room for the arrow tip).
                  padding: const EdgeInsets.only(top: 10),
                  child: Container(
                    width: 164,
                    // .pop: radius 14, 5px 6px shadow, 6px 0 padding.
                    decoration: SkChrome.box(
                      radius: 14,
                      shadowOff: const Offset(5, 6),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        for (final a in const ['Rename', 'Duplicate', 'Delete'])
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _action(a),
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              onEnter: (_) => setState(() => _hoverItem = a),
                              onExit: (_) => setState(() => _hoverItem = null),
                              child: Stack(
                                children: [
                                  Container(
                                    width: double.infinity,
                                    // .item: 9px 14px padding, no separators.
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 9,
                                    ),
                                    color: _highlighted(a)
                                        ? const Color(0xFFE8E5FF)
                                        : Colors.transparent,
                                    child: Text(
                                      a,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        height: 1.2,
                                        color: Sk.text,
                                        fontFamily: Sk.fontFamily,
                                      ),
                                    ),
                                  ),
                                  if (_highlighted(a))
                                    // .item::before accent bar: 4.5px wide,
                                    // 3px vertical inset, rounded right side.
                                    Positioned(
                                      left: 0,
                                      top: 3,
                                      bottom: 3,
                                      child: Container(
                                        width: 4.5,
                                        decoration: const BoxDecoration(
                                          color: Sk.acc,
                                          borderRadius: BorderRadius.horizontal(
                                            right: Radius.circular(4),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // .pop::before: 12x12 card square rotated 45deg with ink
                // left/top borders — the upward arrow notch.
                Positioned(
                  top: 2,
                  left: 76,
                  child: Transform.rotate(
                    angle: math.pi / 4,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Sk.fill,
                        border: Border(
                          left: BorderSide(color: Sk.ink, width: SkChrome.bw),
                          top: BorderSide(color: Sk.ink, width: SkChrome.bw),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
