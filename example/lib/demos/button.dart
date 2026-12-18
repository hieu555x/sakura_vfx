import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/fx/squashy.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-button>` — squash on press; on release: one inverted impact frame,
/// tilt, spiky burst behind, ドン! above, smoke rings, spring tall. After a
/// moment the primary lands a check with a glint.
class SkButtonDemo extends StatefulWidget {
  const SkButtonDemo({
    super.key,
    this.secondary = false,
    required this.said,
    this.label,
  });

  final bool secondary;
  final Said said;
  final String? label;

  @override
  State<SkButtonDemo> createState() => _SkButtonDemoState();
}

class _SkButtonDemoState extends State<SkButtonDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  late final SquashyController sq = SquashyController(
    low: widget.secondary ? 0.72 : 0.5,
    wide: widget.secondary ? 0.3 : 0.24,
  );
  late final Ticker _ticker = createTicker(_tick);
  Matrix4 _m = Matrix4.identity();
  bool _invert = false;
  bool _done = false;
  int _seq = 0;

  void _tick(Duration t) {
    _m = sq.step(skDt(t));
    if (sq.settled) {
      _ticker.stop();
      _m = Matrix4.identity();
    }
    setState(() {});
  }

  void _press() {
    sq.down();
    if (!_ticker.isActive) _ticker.start();
  }

  void _release() {
    sq.up();
    sq.kick(vy: 5);
    if (!_ticker.isActive) _ticker.start();
    final fx = SakugaFX.instance;
    final seq = ++_seq;
    if (widget.secondary) {
      final c = fx.at(context, 0.5, 0.4);
      fx.ticks(c + const Offset(-8, -6), dir: -1.05, n: 3, r: 5, len: 17);
      widget.said('Clicked');
      return;
    }
    // Primary: impact frame + burst + ドン + smoke rings.
    setState(() => _invert = true);
    Future.delayed(const Duration(milliseconds: 90), () {
      if (mounted && seq == _seq) setState(() => _invert = false);
    });
    final c = fx.at(context, 0.5, 0.55);
    sq.tiltKick(6);
    fx.burst(c, size: 1.05);
    fx.sfx('don', c - const Offset(0, 78), size: 92);
    for (var i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: 160 + i * 140), () {
        fx.ring(
          c + Offset(-6 + i * 7.0, 10),
          size: 14,
          grow: 1.8,
          stroke: 5,
          color: SkFxColors.shade,
          life: 0.7,
        );
      });
    }
    widget.said('Clicked');
    Future.delayed(const Duration(milliseconds: 760), () {
      if (!mounted || seq != _seq) return;
      setState(() => _done = true);
      final c2 = fx.at(context, 0.85, 0.35);
      fx.glints(c2, n: 4, size: 8, spread: 12);
      fx.sfx('kira', c2 + const Offset(18, -18), size: 40);
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final secondary = widget.secondary;
    Widget btn = SkControl(
      onTap: () {},
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
      // .btn.inv: ink background, shadow none, text --sk-card (border stays ink).
      decoration: _invert
          ? SkChrome.box(fill: Sk.ink, shadow: Sk.ink, shadowOff: Offset.zero)
          : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.label ?? (secondary ? 'Cancel' : 'Confirm'),
            style: SkChrome.display.copyWith(
              fontSize: 19,
              height: 1.1,
              letterSpacing: -0.19, // letter-spacing: -.01em at 19px
              color: _invert ? Sk.fill : Sk.ink,
            ),
          ),
          if (!secondary)
            // .ok: width 24px + margin-left 6px, both scaled by --ok (0 when
            // idle), vertical-align -2px, stroke --sk-acc (even during .inv).
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: _done ? 30 : 0,
                height: 18,
                child: OverflowBox(
                  alignment: Alignment.centerLeft,
                  maxWidth: 30,
                  child: Transform.translate(
                    offset: const Offset(6, 2),
                    child: AnimatedScale(
                      scale: _done ? 1 : 0,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.elasticOut,
                      child: const CheckIcon(color: Sk.acc),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    if (_invert) {
      btn = ImpactFrame(child: btn);
    }
    return Transform(
      transform: _m,
      alignment: Alignment.center,
      child: Listener(
        onPointerDown: (_) => _press(),
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: btn,
      ),
    );
  }
}
