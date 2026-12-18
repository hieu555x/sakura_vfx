import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/fx/squashy.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-toast>` — Save slides the toast up on a spring; it bounces, holds,
/// then hides. The × dismisses with a puff.
class SkToastDemo extends StatefulWidget {
  const SkToastDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkToastDemo> createState() => _SkToastDemoState();
}

class _SkToastDemoState extends State<SkToastDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _y = Spring(0, 380, 12); // 0 hidden → 1 shown
  bool _visible = false;

  void _tick(Duration t) {
    _y.step(skDt(t));
    if (_y.settled) _ticker.stop();
    setState(() {});
  }

  void _show() {
    setState(() => _visible = true);
    _y.to = 1;
    _y.v = 9;
    if (!_ticker.isActive) _ticker.start();
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.7);
    fx.sfx('bon', c + const Offset(0, -50), size: 56);
    Future.delayed(const Duration(milliseconds: 2600), _hide);
  }

  void _hide() {
    if (!mounted || !_visible) return;
    setState(() => _visible = false);
    _y.to = 0;
    _y.v = -5;
    if (!_ticker.isActive) _ticker.start();
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.7);
    fx.puffs(c, n: 3, size: 12);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 70,
          child: Transform.translate(
            offset: Offset(0, (1 - _y.x) * 70),
            child: Opacity(
              opacity: _visible ? 1 : 0,
              child: SkControl(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: SizedBox(
                  width: 236 - 28 - 6.4,
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: Sk.shadeDeep,
                          shape: BoxShape.circle,
                          border: Border.fromBorderSide(
                            BorderSide(color: Sk.ink, width: 2.4),
                          ),
                        ),
                        child: const CheckIcon(
                          color: Sk.fill,
                          size: Size(15, 12),
                          strokeWidth: 4,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Saved successfully!',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Sk.text,
                            fontFamily: Sk.fontFamily,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _hide,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: SizedBox(
                            width: 26,
                            height: 26,
                            child: Center(
                              child: Text(
                                '×',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: Sk.ink,
                                  fontFamily: Sk.fontFamily,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Squashy(
          low: 0.72,
          wide: 0.3,
          child: SkControl(
            onTap: _show,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
            child: Text('Save', style: SkChrome.display.copyWith(fontSize: 19)),
          ),
        ),
      ],
    );
  }
}
