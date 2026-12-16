import 'package:flutter/material.dart';

/// The sakuga palette, lifted from the site's `:root` variables and the
/// components' `const P` object.
abstract final class Sk {
  // Page.
  static const page = Color(0xFFFFFFFF);
  static const text = Color(0xFF1D1A4A);
  static const mute = Color(0xFF8580B0);
  static const line = Color(0xFFDCDAF0);
  static const chip = Color(0xFFF4F3FC);
  static const acc = Color(0xFFFF5FA8);

  // Component palette (const P in the web components).
  static const fill = Color(0xFFFFFFFF);
  static const shade = Color(0xFFB8B3FF);
  static const shadeDeep = Color(0xFF8F8DF7);
  static const lineInk = Color(0xFF5A4FD8);
  static const ink = Color(0xFF1D1A4A);
  static const dim = Color(0xFF7E79A8);
  static const track = Color(0xFFC9CBE0);

  // Badge.
  static const newBg = Color(0xFFFFF0F7);
  static const newBorder = Color(0xFFFFB8DA);

  static const fontFamily = 'Inter';
  static const displayFamily = 'Avenir Next';

  static const italicDisplay = TextStyle(
    fontFamily: displayFamily,
    fontSize: 30,
    height: 1.1,
    fontWeight: FontWeight.w800,
    fontStyle: FontStyle.italic,
    letterSpacing: -0.01,
    color: text,
  );

  static const secHead = TextStyle(
    fontFamily: displayFamily,
    fontSize: 18,
    height: 1.1,
    fontWeight: FontWeight.w800,
    fontStyle: FontStyle.italic,
    color: text,
  );

  static const lede = TextStyle(
    fontSize: 15,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: mute,
  );

  static const pillLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: text,
  );
}
