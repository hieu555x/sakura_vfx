import 'package:flutter/material.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-tabs>` — the picked label hops up; a smear dashes between tabs.
class SkTabsDemo extends StatefulWidget {
  const SkTabsDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkTabsDemo> createState() => _SkTabsDemoState();
}

class _SkTabsDemoState extends State<SkTabsDemo>
    with SingleTickerProviderStateMixin {
  int _selected = 0;
  static const _tabs = ['Home', 'Profile', 'Settings'];

  void _pick(int i) {
    if (i == _selected) return;
    final fx = SakugaFX.instance;
    final from = fx.at(context, (_selected + 0.5) / _tabs.length, 0.2);
    setState(() => _selected = i);
    final to = fx.at(context, (i + 0.5) / _tabs.length, 0.2);
    fx.smear(from, to, width: 18, color: SkFxColors.shade);
    fx.sfx('shun', to + const Offset(0, -34), size: 48);
    widget.said('Tab: ${_tabs[i]}');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: SkChrome.box(radius: 12),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < _tabs.length; i++)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _pick(i),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: const Cubic(0.3, 1.6, 0.5, 1),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 10,
                      ),
                      transform: Matrix4.translationValues(
                        0,
                        i == _selected ? -5 : 0,
                        0,
                      ),
                      decoration: BoxDecoration(
                        border: i > 0
                            ? Border(
                                left: BorderSide(
                                  color: i == _selected || i == _selected + 1
                                      ? Colors.transparent
                                      : Sk.ink,
                                  width: 2.4,
                                ),
                              )
                            : null,
                      ),
                      child: Text(
                        _tabs[i],
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.2,
                          fontWeight: i == _selected
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: Sk.text,
                          fontFamily: Sk.fontFamily,
                        ),
                      ),
                    ),
                    // `.ind` — a folder-tab flap poking above the picked tab.
                    if (i == _selected)
                      const Positioned(
                        left: -4.8,
                        top: -11,
                        bottom: -1,
                        child: CustomPaint(
                          size: Size(10, 0),
                          painter: _TabFlapPainter(),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// `.ind` — the little bookmark that marks the active tab's left seam.
class _TabFlapPainter extends CustomPainter {
  const _TabFlapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final path = Path()
      ..moveTo(0, h)
      ..lineTo(0, 5)
      ..quadraticBezierTo(0, 0, 5, 0)
      ..lineTo(5, 0)
      ..quadraticBezierTo(10, 0, 10, 5)
      ..lineTo(10, h)
      ..close();
    canvas.drawPath(path, Paint()..color = Sk.fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = Sk.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );
  }

  @override
  bool shouldRepaint(_TabFlapPainter old) => false;
}
