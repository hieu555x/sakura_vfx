import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../fx/sakuga_fx.dart';
import '../theme.dart';
import '../widgets/chrome.dart';

// The value bubble label has ~101 possible strings (0..100) — cache the
// laid-out TextPainter per label instead of re-laying-out during drags.
final _valTpCache = <String, TextPainter>{};

TextPainter _valTp(String text) {
  return _valTpCache.putIfAbsent(text, () {
    return TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 13,
          height: 1.1,
          fontWeight: FontWeight.w800,
          color: Sk.ink,
          fontFamily: Sk.fontFamily,
        ),
      ),
    )..layout();
  });
}

/// `<sakuga-slider>` — value bubble rides the thumb; a fast drag leaves a smear
/// and letting go mid-motion throws ticks.
///
/// Strictly controlled: [value] comes from the parent, drags/taps report
/// through [onChanged] and [onChangeEnd]. Set [fx] to `false` to draw nothing
/// on the global SakugaFX overlay.
class SkSlider extends StatefulWidget {
  const SkSlider({
    super.key,
    required this.value,
    this.onChanged,
    this.onChangeEnd,
    this.fx = true,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final bool fx;

  @override
  State<SkSlider> createState() => _SkSliderState();
}

class _SkSliderState extends State<SkSlider>
    with SingleTickerProviderStateMixin, SkFrameDt {
  double _prevV = 0.30;
  double _thumbSquash = 1;
  Offset? _lastGlobal;
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _bub = Spring(1, 300, 12);

  void _tick(Duration t) {
    _bub.step(skDt(t));
    _thumbSquash = 1 + (_bub.v.abs() * 0.02).clamp(0.0, 0.3);
    if (_bub.settled) _ticker.stop();
    setState(() {});
  }

  void _drag(Offset global, double width) {
    final box = context.findRenderObject() as RenderBox;
    final local = box.globalToLocal(global);
    final nv = (local.dx / width).clamp(0.04, 1.0);
    if (_lastGlobal != null && widget.fx) {
      final dx = (global.dx - _lastGlobal!.dx).abs();
      if (dx > 26) {
        SakugaFX.instance.smear(
          _lastGlobal!,
          global,
          width: 20,
          color: SkFxColors.shade,
        );
        _bub.v += dx * 0.05;
        if (!_ticker.isActive) _ticker.start();
      }
    }
    _lastGlobal = global;
    setState(() {});
    widget.onChanged?.call(nv);
  }

  void _end() {
    final speed = (widget.value - _prevV).abs();
    if (speed > 0.08 && widget.fx) {
      final fx = SakugaFX.instance;
      final c = fx.at(context, widget.value, 0.3);
      fx.ticks(
        c,
        dir: widget.value > _prevV ? 0.4 : math.pi - 0.4,
        n: 4,
        r: 3,
        len: 18,
      );
    }
    _prevV = widget.value;
    widget.onChangeEnd?.call(widget.value);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, cons) {
        final width = math.min(230.0, cons.maxWidth);
        return MouseRegion(
          cursor: SystemMouseCursors.resizeLeftRight, // input cursor: ew-resize
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (_) => _prevV = widget.value,
            onHorizontalDragUpdate: (d) => _drag(d.globalPosition, width),
            onHorizontalDragEnd: (_) => _end(),
            onTapDown: (d) {
              _prevV = widget.value;
              _drag(d.globalPosition, width);
            },
            child: SizedBox(
              width: width,
              height: 76, // :host 30px headroom + .sld 46px
              child: CustomPaint(
                painter: _SliderPainter(
                  widget.value,
                  _thumbSquash,
                  (widget.value * 100).round().toString(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SliderPainter extends CustomPainter {
  _SliderPainter(this.v, this.squash, this.label);

  final double v;
  final double squash;
  final String label;

  @override
  void paint(Canvas canvas, Size size) {
    const hostTop = 30.0; // :host margin-top — headroom for the value bubble
    const trkTop = 16.0; // .trk top within the 46px-tall .sld
    final trackTop = hostTop + trkTop;
    const trackH = 14.0;
    final trackRect = Rect.fromLTWH(0, trackTop, size.width, trackH);
    final track = RRect.fromRectAndRadius(trackRect, const Radius.circular(7));
    canvas.drawRRect(track, Paint()..color = Sk.fill);
    // .trk i: width calc(var(--v) * 100% + 6px), max-width 100%.
    final fillW = math.min(size.width, v * size.width + 6);
    canvas.save();
    canvas.clipRRect(track);
    canvas.drawRect(
      Rect.fromLTWH(0, trackTop, fillW, trackH),
      Paint()..color = Sk.shadeDeep,
    );
    canvas.restore();
    canvas.drawRRect(
      track,
      Paint()
        ..color = Sk.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = SkChrome.bw,
    );
    // .th: left 0 + translateX(v * (w - 28)) — 28px wide, so centre 14..w-14.
    final cx = 14.0 + v * (size.width - 28);
    final cy = hostTop + 9.0 + 14.0; // .th top 9, 28px tall
    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(squash, 1 / squash);
    canvas.drawCircle(Offset.zero, 14, Paint()..color = Sk.fill);
    canvas.drawCircle(
      Offset.zero,
      14,
      Paint()
        ..color = Sk.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = SkChrome.bw,
    );
    canvas.restore();
    // value bubble — .val: top -30 inside the host margin, centred on the thumb.
    final tp = _valTp(label);
    final bubH = 2.6 * 2 + 3 * 2 + 13 * 1.1; // border 2.6 + padding 3 + line
    final bubW = math.max(46.0, tp.width + 8 + 5.2); // padding 4+4 + border
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - bubW / 2, 0, bubW, bubH),
      const Radius.circular(9),
    );
    canvas.drawRRect(rrect, Paint()..color = Sk.fill);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = Sk.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
    tp.paint(canvas, Offset(cx - tp.width / 2, bubH / 2 - tp.height / 2));
    // .val::after — 10×7 ink triangle at the bubble's bottom centre.
    final arrow = Path()
      ..moveTo(cx - 5, bubH)
      ..lineTo(cx + 5, bubH)
      ..lineTo(cx, bubH + 7)
      ..close();
    canvas.drawPath(arrow, Paint()..color = Sk.ink);
  }

  @override
  bool shouldRepaint(_SliderPainter old) =>
      old.v != v || old.squash != squash || old.label != label;
}
