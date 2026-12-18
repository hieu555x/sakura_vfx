import 'dart:math' as math;

import 'package:flutter/material.dart';

export 'package:sakuga_vfx/controls/shared.dart';

typedef Said = ValueChanged<String>;

/// A five-point star shape (demo painters only).
Path starPath(double r) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final a = -math.pi / 2 + i * math.pi / 5;
    final rad = i.isEven ? r : r * 0.45;
    final pt = Offset(math.cos(a) * rad, math.sin(a) * rad);
    if (i == 0) {
      path.moveTo(pt.dx, pt.dy);
    } else {
      path.lineTo(pt.dx, pt.dy);
    }
  }
  path.close();
  return path;
}
