import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-radio>` — the inner dot pops in with overshoot and a hollow ポン.
class SkRadioDemo extends StatefulWidget {
  const SkRadioDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkRadioDemo> createState() => _SkRadioDemoState();
}

class _SkRadioDemoState extends State<SkRadioDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  String _value = 'a';
  String? _focused;
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _s = Spring(1, 380, 11);

  void _tick(Duration t) {
    _s.step(skDt(t));
    if (_s.settled) _ticker.stop();
    setState(() {});
  }

  void _pick(String v) {
    if (v == _value) return;
    setState(() => _value = v);
    _s.x = 0;
    _s.to = 1;
    _s.v = 8;
    if (!_ticker.isActive) _ticker.start();
    final fx = SakugaFX.instance;
    final c = fx.at(context, v == 'a' ? 0.1 : 0.62, 0.5);
    fx.sfx('pon', c + const Offset(6, -34), size: 46, hollow: true);
    fx.ticks(c, dir: -0.7, n: 2, r: 3, len: 10);
    widget.said('change: $v');
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget row(String v, String label) {
      final selected = _value == v;
      final focused = _focused == v;
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Focus(
          onFocusChange: (f) => setState(() => _focused = f ? v : null),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _pick(v),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: SkChrome.box(
                        radius: 99,
                        shadowOff: Offset.zero,
                      ),
                      child: Center(
                        child: Transform.scale(
                          scale: selected ? _s.x : 0,
                          child: Container(
                            width: 19,
                            height: 19,
                            decoration: const BoxDecoration(
                              color: Sk.shadeDeep,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (focused)
                      Positioned(
                        left: -5.5,
                        top: -5.5,
                        child: Container(
                          width: 43,
                          height: 43,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Sk.acc, width: 2.5),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    color: Sk.text,
                    fontFamily: Sk.fontFamily,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Plan',
          style: TextStyle(
            fontSize: 13.5,
            color: Sk.mute,
            fontFamily: Sk.fontFamily,
          ),
        ),
        const SizedBox(height: 4),
        row('a', 'Option A'),
        const SizedBox(height: 12),
        row('b', 'Option B'),
      ],
    );
  }
}
