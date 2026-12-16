import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'sakuga_fx.dart';

/// The Flutter twin of the web core's `squashy()`: pointer-down squashes the
/// element flat, release springs back with overshoot and a little tilt.
class SquashyController {
  SquashyController({
    this.low = 0.72,
    this.wide = 0.3,
    double k = 520,
    double d = 15,
  }) : s = Spring(1, k, d),
       pop = Spring(1, 300, 12),
       tilt = Spring(0, 260, 10);

  final double low;
  final double wide;
  final Spring s;
  final Spring pop;
  final Spring tilt;

  void down() => s.to = low;
  void up() => s.to = 1;

  void kick({double vx = 0, double vy = 0}) {
    s.v += vx;
    pop.v += vy;
  }

  void tiltKick(double v) => tilt.v += v;

  Matrix4 step(double dt) {
    final y = s.step(dt);
    final p = pop.step(dt);
    final r = tilt.step(dt);
    return Matrix4.identity()
      ..rotateZ(r * math.pi / 180)
      ..scaleByDouble((1 + (1 - y) * wide) * p, y * p, 1.0, 1.0);
  }

  bool get settled => s.settled && pop.settled && tilt.settled;
}

/// Wraps a child with squash-and-stretch pointer behavior.
class Squashy extends StatefulWidget {
  const Squashy({
    super.key,
    required this.child,
    this.low = 0.72,
    this.wide = 0.3,
    this.enabled = true,
    this.behavior = HitTestBehavior.opaque,
    this.onPointerDown,
    this.onPointerUp,
  });

  final Widget child;
  final double low;
  final double wide;
  final bool enabled;
  final HitTestBehavior behavior;
  final VoidCallback? onPointerDown;
  final VoidCallback? onPointerUp;

  @override
  State<Squashy> createState() => _SquashyState();
}

class _SquashyState extends State<Squashy>
    with SingleTickerProviderStateMixin, SkFrameDt {
  late final SquashyController c = SquashyController(
    low: widget.low,
    wide: widget.wide,
  );
  late final Ticker _ticker;
  Matrix4 _m = Matrix4.identity();

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  void _start() {
    if (!_ticker.isActive) _ticker.start();
  }

  void _onTick(Duration elapsed) {
    _m = c.step(skDt(elapsed));
    if (c.settled && !_pressed) {
      _ticker.stop();
      _m = Matrix4.identity();
    }
    setState(() {});
  }

  bool _pressed = false;

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: widget.behavior,
      onPointerDown: widget.enabled
          ? (_) {
              _pressed = true;
              c.down();
              _start();
              widget.onPointerDown?.call();
            }
          : null,
      onPointerUp: widget.enabled
          ? (_) {
              _pressed = false;
              c.up();
              _start();
              widget.onPointerUp?.call();
            }
          : null,
      onPointerCancel: widget.enabled
          ? (_) {
              _pressed = false;
              c.up();
              _start();
            }
          : null,
      child: Transform(
        transform: _m,
        alignment: Alignment.center,
        child: widget.child,
      ),
    );
  }
}

/// App host: wraps a child in MaterialApp chrome + the shared FX overlay.
/// Used by main.dart and by tests.
class SakugaFXHost extends StatelessWidget {
  const SakugaFXHost({
    super.key,
    required this.child,
    this.title = 'Sakuga VFX',
  });

  final Widget child;
  final String title;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: title,
      debugShowCheckedModeBanner: false,
      home: Material(
        color: const Color(0xFFFFFFFF),
        child: Stack(children: [child, const SakugaFXOverlay()]),
      ),
    );
  }
}

/// The shared canvas over the page: paints every live sakuga effect.
class SakugaFXOverlay extends StatefulWidget {
  const SakugaFXOverlay({super.key, this.paused = false});

  final bool paused;

  @override
  State<SakugaFXOverlay> createState() => _SakugaFXOverlayState();
}

class _SakugaFXOverlayState extends State<SakugaFXOverlay>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    SakugaFX.instance.paused = widget.paused;
    SakugaFX.instance.addListener(_onFx);
  }

  void _onFx() {
    if (!mounted) return;
    SakugaFX.instance.paused =
        widget.paused || MediaQuery.disableAnimationsOf(context);
    if (SakugaFX.instance.hasLive) SakugaFX.instance.kick(this);
    setState(() {});
  }

  @override
  void didUpdateWidget(covariant SakugaFXOverlay old) {
    super.didUpdateWidget(old);
    SakugaFX.instance.paused = widget.paused;
  }

  @override
  void dispose() {
    SakugaFX.instance.removeListener(_onFx);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      // Own layer: overlay repaints must not cascade into the page below.
      child: RepaintBoundary(
        child: CustomPaint(
          size: MediaQuery.sizeOf(context),
          painter: _OverlayPainter(SakugaFX.instance),
        ),
      ),
    );
  }
}

class _OverlayPainter extends CustomPainter {
  _OverlayPainter(this.fx);

  final SakugaFX fx;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    for (final e in fx.effects) {
      e.paint(canvas, 0);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OverlayPainter old) => true;
}
