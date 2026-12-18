import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-stepper>` — tap − or +: the digits roll with a カチャッ and the pill
/// squashes.
class SkStepperDemo extends StatefulWidget {
  const SkStepperDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkStepperDemo> createState() => _SkStepperDemoState();
}

class _SkStepperDemoState extends State<SkStepperDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  int _value = 4;
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _roll = Spring(0, 380, 12); // roll offset

  void _tick(Duration t) {
    _roll.step(skDt(t));
    if (_roll.settled) {
      _roll.x = 0;
      _ticker.stop();
    }
    setState(() {});
  }

  void _step(int d) {
    setState(() {
      _value = (_value + d).clamp(0, 99);
      _roll.x = -d.toDouble();
      _roll.to = 0;
      _roll.v = d * 6;
    });
    if (!_ticker.isActive) _ticker.start();
    final fx = SakugaFX.instance;
    final c = fx.at(context, d > 0 ? 0.82 : 0.18, 0.5);
    fx.sfx('kacha', c + const Offset(0, -34), size: 50);
    fx.ticks(c, dir: d > 0 ? -0.5 : math.pi + 0.5, n: 2, r: 3, len: 10);
    widget.said('change: $_value');
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  /// `.br { color: ink; font-weight: 800; opacity: .82; font-size: 23px }`
  Widget _br(String glyph) => Text(
    glyph,
    style: TextStyle(
      fontSize: 23,
      fontWeight: FontWeight.w800,
      color: Sk.ink.withValues(alpha: 0.82),
      fontFamily: Sk.fontFamily,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: SkChrome.box(radius: 999, shadowOff: const Offset(5, 6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Cap(
            icon: Icons.remove_rounded,
            onTap: () => _step(-1),
            disabled: _value <= 0,
          ),
          const SizedBox(width: 6),
          ConstrainedBox(
            // `.readout { min-width: 78px }` — grows with content under wide
            // test fonts.
            constraints: const BoxConstraints(minWidth: 78),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _br('['),
                const SizedBox(width: 6),
                Transform.translate(
                  offset: Offset(0, _roll.x * 44),
                  child: Container(
                    // `.num { min-width: 34px }` — grows with 2-digit values
                    // instead of wrapping them onto two lines.
                    constraints: const BoxConstraints(minWidth: 34),
                    alignment: Alignment.center,
                    child: Text(
                      '$_value',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Sk.ink,
                        fontFamily: Sk.fontFamily,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _br(']'),
              ],
            ),
          ),
          const SizedBox(width: 6),
          _Cap(
            icon: Icons.add_rounded,
            onTap: () => _step(1),
            disabled: _value >= 99,
          ),
        ],
      ),
    );
  }
}

class _Cap extends StatefulWidget {
  const _Cap({required this.icon, required this.onTap, this.disabled = false});

  final IconData icon;
  final VoidCallback onTap;
  final bool disabled;

  @override
  State<_Cap> createState() => _CapState();
}

class _CapState extends State<_Cap> {
  bool _hover = false;
  bool _hit = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.disabled;
    // `.cap:hover { background: #efeeff }` then `.cap.hit { background: soft }`,
    // transitioning `background .12s`; `:disabled` fades the whole cap to .35.
    Color? bg;
    if (_hit) {
      bg = Sk.shade;
    } else if (_hover && !disabled) {
      bg = const Color(0xFFEFEEFF);
    }
    return Opacity(
      opacity: disabled ? 0.35 : 1.0,
      child: GestureDetector(
        onTap: disabled ? null : widget.onTap,
        onTapDown: disabled ? null : (_) => setState(() => _hit = true),
        onTapUp: (_) => setState(() => _hit = false),
        onTapCancel: () => setState(() => _hit = false),
        child: MouseRegion(
          cursor: disabled
              ? SystemMouseCursors.forbidden
              : SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 42,
            height: 42,
            decoration: BoxDecoration(shape: BoxShape.circle, color: bg),
            child: Icon(widget.icon, size: 24, color: Sk.ink),
          ),
        ),
      ),
    );
  }
}
