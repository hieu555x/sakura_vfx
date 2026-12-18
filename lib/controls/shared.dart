import 'package:flutter/material.dart';

import '../widgets/chrome.dart';

/// Shared stage chrome for the controls: ink-bordered, hard-shadow base.
class SkControl extends StatelessWidget {
  const SkControl({
    super.key,
    required this.child,
    this.onTap,
    this.onHover,
    this.padding = EdgeInsets.zero,
    this.decoration,
    this.cursor = SystemMouseCursors.click,
  });

  final Widget child;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onHover;
  final EdgeInsetsGeometry padding;
  final ShapeDecoration? decoration;
  final MouseCursor cursor;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: cursor,
      onEnter: (_) => onHover?.call(true),
      onExit: (_) => onHover?.call(false),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: decoration ?? SkChrome.box(),
          child: child,
        ),
      ),
    );
  }
}

/// A stroked check mark.
class CheckIcon extends StatelessWidget {
  const CheckIcon({
    super.key,
    required this.color,
    this.size = const Size(24, 18),
    this.strokeWidth = 4.4,
  });

  final Color color;
  final Size size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: size, painter: _CheckPainter(color, strokeWidth));
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.color, this.strokeWidth);

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(size.width * 0.125, size.height * 0.528)
      ..lineTo(size.width * 0.375, size.height * 0.861)
      ..lineTo(size.width * 0.875, size.height * 0.139);
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}
