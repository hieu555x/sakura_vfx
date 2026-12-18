import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-segmented>` — the ghost thumb shunpo-dashes to the picked tab and
/// skid-brakes with dust.
class SkSegmentedDemo extends StatefulWidget {
  const SkSegmentedDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkSegmentedDemo> createState() => _SkSegmentedDemoState();
}

class _SkSegmentedDemoState extends State<SkSegmentedDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  int _index = 0;
  int _from = 0;
  static const _opts = ['All', 'FX', 'Genga', 'UI'];

  /// `.ghost.g0 #e3e0ff / .g1 #c5c0ff / .g2 #9892f7` — colour by travel.
  static const _ghostColors = [
    Color(0xFFE3E0FF),
    Color(0xFFC5C0FF),
    Color(0xFF9892F7),
  ];

  /// Intrinsic tab width: `button { padding: 8px 15px }` around an
  /// `800 13.5px` label.
  double _tabWidth(int i) {
    final tp = TextPainter(
      text: TextSpan(
        text: _opts[i],
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
          fontFamily: Sk.fontFamily,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final w = tp.width + 30;
    tp.dispose();
    return w;
  }

  late final Ticker _ticker = createTicker(_tick);
  late final Spring _x = Spring(0, 520, 13); // 0..1 dash progress

  void _tick(Duration t) {
    _x.step(skDt(t));
    if (_x.settled) _ticker.stop();
    setState(() {});
  }

  void _pick(int i) {
    if (i == _index) return;
    final fx = SakugaFX.instance;
    final from = fx.at(context, (_index + 0.5) / _opts.length, 0.5);
    setState(() {
      _from = _index;
      _index = i;
      _x.x = 0;
      _x.to = 1;
      _x.v = 10;
    });
    final to = fx.at(context, (i + 0.5) / _opts.length, 0.5);
    fx.smear(from, to, width: 30, color: SkFxColors.shade);
    fx.puffs(to + Offset(i > _from ? -14 : 14, 4), n: 3, size: 8);
    fx.sfx('shun', to + const Offset(0, -34), size: 44);
    if (!_ticker.isActive) _ticker.start();
    widget.said('Active: ${_opts[i]}');
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // `.bar` is inline-flex: content-sized tabs (`button { padding: 8px 15px }`)
    // with `gap: 4px`; `:host` is inline-block (shrink-to-fit).
    final widths = [for (var i = 0; i < _opts.length; i++) _tabWidth(i)];
    const gap = 4.0;
    final dashing = !_x.settled;
    final pos = _from + (_index - _from) * _x.x;

    double xOf(double p) {
      final full = p.floor();
      var x = 0.0;
      for (var i = 0; i < full && i < widths.length; i++) {
        x += widths[i] + gap;
      }
      if (full >= 0 && full < widths.length) x += (p - full) * widths[full];
      return x;
    }

    final ghostW = widths[_from] + (widths[_index] - widths[_from]) * _x.x;
    final ghostColor = _ghostColors[math.min((_index - _from).abs(), 2)];
    final barWidth =
        widths.fold(0.0, (a, b) => a + b) +
        gap * (_opts.length - 1) +
        10 +
        SkChrome.bw * 2;

    return Container(
      width: barWidth,
      padding: const EdgeInsets.all(5),
      decoration: SkChrome.box(radius: 999, shadowOff: const Offset(5, 6)),
      child: Stack(
        children: [
          // `.ghost { top/left 5px; height: calc(100% - 10px) }` — Stack coords
          // already sit inside the 5px padding.
          Positioned(
            left: xOf(pos),
            top: 0,
            bottom: 0,
            width: ghostW,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 30),
              opacity: dashing ? 1 : 0,
              child: Container(
                decoration: BoxDecoration(
                  color: ghostColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
          // `.thumb { fill: ink }` parks on the active tab; `.thumb.vanish`
          // while dashing (`transition: opacity .03s`).
          Positioned(
            left: xOf(_index.toDouble()),
            top: 0,
            bottom: 0,
            width: widths[_index],
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 30),
              opacity: dashing ? 0 : 1,
              child: Container(
                decoration: BoxDecoration(
                  color: Sk.ink,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < _opts.length; i++) ...[
                if (i > 0) const SizedBox(width: gap),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _pick(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 8,
                    ),
                    // `button { font: 800 13.5px/1; transition: color .08s }`;
                    // `aria-pressed` → `color: card`, `.bar.dashing` → ink
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 80),
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        fontFamily: Sk.fontFamily,
                        color: i == _index
                            ? (dashing ? Sk.ink : Sk.fill)
                            : Sk.ink,
                      ),
                      child: Text(_opts[i]),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
