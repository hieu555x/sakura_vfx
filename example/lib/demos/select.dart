import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/fx/squashy.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-select>` — clicking slices the seam open (slash + rays), the menu
/// unfurls, picking an option zips it shut with パチン!.
class SkSelectDemo extends StatefulWidget {
  const SkSelectDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkSelectDemo> createState() => _SkSelectDemoState();
}

class _SkSelectDemoState extends State<SkSelectDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  bool _open = false;
  String? _value;
  String? _hoverOpt;
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _s = Spring(0, 420, 13);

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
      // seam slash
      fx.smear(
        c - const Offset(120, 0),
        c + const Offset(120, 0),
        width: 5,
        color: SkFxColors.ink,
      );
      fx.impactRays(c, n: 6, inner: 40, outer: 40);
      fx.sfx('supa', c + const Offset(120, -30), size: 46, dotted: true);
    } else {
      fx.puffs(c, n: 2, size: 10);
    }
  }

  void _pick(String v) {
    setState(() => _value = v);
    _toggle(false);
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.4);
    fx.sfx('pachin', c + const Offset(0, -34), size: 48);
    widget.said('Selected: $v');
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
          low: 0.88,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 196),
            child: SkControl(
              onTap: () => _toggle(!_open),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              decoration: SkChrome.box(
                radius: 999,
                shadowOff: const Offset(5, 6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _value ?? 'Choose model',
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      color: Sk.ink,
                      fontFamily: Sk.fontFamily,
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    curve: const Cubic(0.3, 1.6, 0.5, 1),
                    child: const Icon(
                      Icons.expand_more_rounded,
                      size: 12,
                      color: Sk.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: _s.x01,
            child: Container(
              width: 196,
              decoration: SkChrome.box(radius: 14),
              child: Column(
                children: [
                  for (final v in const ['Flash', 'Pro', 'Ultra'])
                    MouseRegion(
                      onEnter: (_) => setState(() => _hoverOpt = v),
                      onExit: (_) => setState(() => _hoverOpt = null),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _pick(v),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: _value == v
                                ? Sk.shade
                                : _hoverOpt == v
                                ? const Color(0xFFEFEEFF)
                                : Sk.fill,
                            border: v != 'Flash'
                                ? const Border(
                                    top: BorderSide(color: Sk.ink, width: 2.2),
                                  )
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                v,
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 1.15,
                                  fontWeight: FontWeight.w700,
                                  color: Sk.ink,
                                  fontFamily: Sk.fontFamily,
                                ),
                              ),
                              AnimatedOpacity(
                                opacity: _value == v ? 1 : 0,
                                duration: const Duration(milliseconds: 100),
                                child: AnimatedScale(
                                  scale: _value == v ? 1 : 0.4,
                                  duration: const Duration(milliseconds: 160),
                                  curve: const Cubic(0.3, 1.8, 0.5, 1),
                                  child: const CheckIcon(
                                    color: Sk.acc,
                                    size: Size(20, 15),
                                    strokeWidth: 4.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
