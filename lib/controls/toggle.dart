import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../fx/sakuga_fx.dart';
import '../theme.dart';
import '../widgets/chrome.dart';

/// `<sakuga-toggle>` — the knob squashes and stretches while it flies between
/// ends, with ticks and a hollow ポン.
///
/// Strictly controlled: [value] comes from the parent, taps report
/// `onChanged(!value)`, and the knob spring chases [value]. Set [fx] to
/// `false` to draw nothing on the global SakugaFX overlay.
class SkToggle extends StatefulWidget {
  const SkToggle({
    super.key,
    required this.value,
    this.onChanged,
    this.fx = true,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool fx;

  @override
  State<SkToggle> createState() => _SkToggleState();
}

class _SkToggleState extends State<SkToggle>
    with SingleTickerProviderStateMixin, SkFrameDt {
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _k = Spring(widget.value ? 1 : 0, 320, 13); // 0..1 travel
  double _stretch = 1;

  void _tick(Duration t) {
    _k.step(skDt(t));
    final speed = _k.v.abs();
    _stretch = 1 + (speed * 0.012).clamp(0.0, 0.45);
    if (_k.settled && speed < 0.01) _ticker.stop();
    setState(() {});
  }

  void _flip() {
    final next = !widget.value;
    if (widget.fx) {
      final fx = SakugaFX.instance;
      final c = fx.at(
        context,
        next ? 0.78 : 0.22,
        0.71,
      ); // control centre: 89+27 of 163
      fx.ticks(c, dir: next ? 0.3 : math.pi - 0.3, n: 3, r: 4, len: 13);
      fx.sfx('pon', c + const Offset(0, -34), size: 46, hollow: true);
    }
    widget.onChanged?.call(next);
  }

  @override
  void didUpdateWidget(SkToggle old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _k.to = widget.value ? 1 : 0;
      _k.v += widget.value ? 6 : -6;
      if (!_ticker.isActive) _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click, // .tog cursor: pointer
      child: GestureDetector(
        onTap: _flip,
        // :host 108×54 with margin 89px 21px 20px — headroom the drawing and
        // splash need (canvas 150×162.5 hangs out of the switch on all sides).
        child: SizedBox(
          width: 150, // 21 + 108 + 21
          height: 163, // 89 + 54 + 20
          child: Column(
            children: [
              const SizedBox(height: 89),
              SizedBox(
                width: 108,
                height: 54,
                child: CustomPaint(
                  painter: _TogglePainter(_k.x, _stretch, widget.value),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TogglePainter extends CustomPainter {
  _TogglePainter(this.knobX, this.stretch, this.on);

  final double knobX;
  final double stretch;
  final bool on;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final track = RRect.fromRectAndRadius(rect, const Radius.circular(27));
    canvas.drawRRect(track, Paint()..color = on ? Sk.shadeDeep : Sk.fill);
    canvas.drawRRect(
      track,
      Paint()
        ..color = Sk.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = SkChrome.bw,
    );
    final knobR = 20.0;
    final cx = 4 + knobX * (size.width - 8 - knobR * 2) + knobR;
    canvas.save();
    canvas.translate(cx, size.height / 2);
    canvas.scale(stretch, 1 / stretch);
    canvas.drawCircle(Offset.zero, knobR, Paint()..color = Sk.fill);
    canvas.drawCircle(
      Offset.zero,
      knobR,
      Paint()
        ..color = Sk.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = SkChrome.bw,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TogglePainter old) =>
      old.knobX != knobX || old.stretch != stretch || old.on != on;
}
