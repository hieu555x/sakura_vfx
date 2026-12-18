import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'shared.dart';

/// `<sakuga-dropzone>` — drop a file (or tap) and it meteor-craters in:
/// burst, yutapon cubes, ドゴォン!! and a smoke plume.
class SkDropzoneDemo extends StatefulWidget {
  const SkDropzoneDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkDropzoneDemo> createState() => _SkDropzoneDemoState();
}

class _SkDropzoneDemoState extends State<SkDropzoneDemo> {
  bool _inv = false; // .zone.inv — drag-over, wired to hover
  bool _resetHover = false;
  String? _dropped;

  void _crash({String name = 'sakuga-sample.png'}) {
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.45);
    fx.burst(c, size: 1.3);
    fx.cubes(c + const Offset(0, -10), n: 7, size: 11);
    fx.sfx('dogon', c - const Offset(0, 10), size: 120);
    fx.smokePlume(c + const Offset(0, 26), n: 7, size: 20);
    fx.ring(
      c,
      size: 18,
      grow: 3.4,
      stroke: 6,
      color: SkFxColors.shade,
      life: 0.6,
    );
    setState(() => _dropped = name);
    widget.said('Dropped: $name');
  }

  @override
  Widget build(BuildContext context) {
    final done = _dropped != null;
    return GestureDetector(
      onTap: () => _crash(),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _inv = true),
        onExit: (_) => setState(() => _inv = false),
        child: CustomPaint(
          painter: _DashedBorder(
            radius: 15,
            color: _inv ? Sk.fill : Sk.ink,
            strokeWidth: 2.1,
            dash: 7,
            gap: 5,
            dashOpacity: done ? 0 : .78,
            dashInset: 10,
            dashRadius: 10,
            fill: _inv ? Sk.ink : Sk.fill,
            solidColor: Sk.ink,
            solidWidth: 3.4,
            shadowColor: Sk.shade,
            shadowOff: const Offset(6, 7),
          ),
          child: SizedBox(
            width: 216,
            height: 176,
            child: done ? _uploaded() : _idleCopy(),
          ),
        ),
      ),
    );
  }

  // .lbl + .sub
  Widget _idleCopy() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text(
            'Drop a file here',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              height: 1.15,
              fontWeight: FontWeight.w800,
              color: _inv ? Sk.fill : Sk.ink,
              fontFamily: Sk.fontFamily,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'or tap to crash a sample in',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            height: 1.2,
            fontWeight: FontWeight.w600,
            color: _inv ? Sk.fill : Sk.dim,
            fontFamily: Sk.fontFamily,
          ),
        ),
      ],
    );
  }

  // .uploaded: .chk + .fname + .reset
  Widget _uploaded() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        const CheckIcon(color: Sk.acc, size: Size(34, 26), strokeWidth: 5),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 176),
          child: Text(
            _dropped!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              height: 1.15,
              fontWeight: FontWeight.w800,
              color: Sk.ink,
              fontFamily: Sk.fontFamily,
            ),
          ),
        ),
        const SizedBox(height: 2),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _resetHover = true),
          onExit: (_) => setState(() => _resetHover = false),
          child: GestureDetector(
            onTap: () => setState(() => _dropped = null),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                'tap to crash another one',
                style: TextStyle(
                  fontSize: 12,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: _resetHover ? Sk.ink : Sk.dim,
                  fontFamily: Sk.fontFamily,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A dashed rounded-rect border (the dropzone seam), over the solid ink frame
/// and hard offset shadow of the `svg.box`.
class _DashedBorder extends CustomPainter {
  _DashedBorder({
    required this.radius,
    required this.color,
    required this.strokeWidth,
    required this.dash,
    required this.gap,
    required this.fill,
    this.solidColor,
    this.solidWidth,
    this.shadowColor,
    this.shadowOff = Offset.zero,
    this.dashInset = 0,
    this.dashRadius,
    this.dashOpacity = 1,
  });

  final double radius;
  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;
  final Color fill;
  final Color? solidColor;
  final double? solidWidth;
  final Color? shadowColor;
  final Offset shadowOff;
  final double dashInset;
  final double? dashRadius;
  final double dashOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    if (shadowColor != null) {
      canvas.drawRRect(rrect.shift(shadowOff), Paint()..color = shadowColor!);
    }
    if (fill != Colors.transparent) {
      canvas.drawRRect(rrect, Paint()..color = fill);
    }
    if (solidColor != null) {
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = solidColor!
          ..style = PaintingStyle.stroke
          ..strokeWidth = solidWidth!,
      );
    }
    final inner = RRect.fromRectAndRadius(
      rect.deflate(dashInset),
      Radius.circular(dashRadius ?? radius),
    );
    final path = Path()..addRRect(inner);
    final paint = Paint()
      ..color = color.withValues(alpha: dashOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    for (final m in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < m.length) {
        canvas.drawPath(
          m.extractPath(dist, math.min(dist + dash, m.length)),
          paint,
        );
        dist += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) =>
      old.fill != fill ||
      old.color != color ||
      old.dashOpacity != dashOpacity ||
      old.solidColor != solidColor;
}
