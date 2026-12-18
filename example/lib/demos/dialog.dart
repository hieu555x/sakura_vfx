import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/fx/squashy.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-dialog>` — the panel sky-drops and ground-slams into place (crater
/// smoke, ヅドン!); closing zip-dismisses it upward.
class SkDialogDemo extends StatefulWidget {
  const SkDialogDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkDialogDemo> createState() => _SkDialogDemoState();
}

class _SkDialogDemoState extends State<SkDialogDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  bool _open = false;
  bool _landed = false;
  bool _hoverTrig = false;
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _y = Spring(0, 300, 11); // 0 above → 1 landed

  void _tick(Duration t) {
    _y.step(skDt(t));
    if (!_landed && _y.x >= 1) {
      _landed = true;
      _slam();
    }
    if (_y.settled) _ticker.stop();
    setState(() {});
  }

  void _slam() {
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.55);
    fx.impactRays(c, n: 8, inner: 60, outer: 60);
    fx.smokePlume(c + const Offset(0, 50), n: 8, size: 16);
    fx.droplets(c + const Offset(0, 40), n: 8, speed: 180);
    fx.sfx('zudon', c + const Offset(0, 30), size: 96);
    widget.said('');
  }

  void _openDialog() {
    setState(() {
      _open = true;
      _landed = false;
      _y.x = -1.2; // start high above
      _y.to = 1;
      _y.v = 0;
    });
    if (!_ticker.isActive) _ticker.start();
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.5);
    fx.sfx('hyun', c + const Offset(90, -40), size: 44);
  }

  void _close(String reason) {
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.5);
    fx.smear(c, c - const Offset(0, 160), width: 40, color: SkFxColors.shade);
    fx.sfx('shu', c + const Offset(80, -50), size: 44);
    setState(() => _open = false);
    widget.said('Closed ($reason)');
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!_open)
            Squashy(
              low: 0.86,
              child: SkControl(
                onTap: _openDialog,
                onHover: (h) => setState(() => _hoverTrig = h),
                // `.trig`: padding 11px 22px, radius 12, shadow 5px 6px 0.
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 11,
                ),
                decoration: SkChrome.box(
                  radius: 12,
                  shadowOff: const Offset(5, 6),
                ),
                child: Transform.translate(
                  offset: Offset(0, _hoverTrig ? -1 : 0),
                  child: Text(
                    'Open Dialog',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      color: Sk.text,
                      fontFamily: Sk.fontFamily,
                    ),
                  ),
                ),
              ),
            ),
          if (_open)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _close('dismiss'),
                child: Container(
                  color: Sk.ink.withValues(alpha: 0.06),
                  alignment: Alignment.center,
                  child: GestureDetector(
                    onTap: () {},
                    child: Transform.translate(
                      offset: Offset(0, -260 * (1 - math.max(0.0, _y.x))),
                      child: Container(
                        // `.modal`: width 256, padding 18px 18px 16px.
                        width: 256,
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                        decoration: SkChrome.box(),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Deploy release?',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 17,
                                height: 1.2,
                                fontWeight: FontWeight.w800,
                                color: Sk.text,
                                fontFamily: Sk.fontFamily,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'v2.0 lands on everyone at once.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.35,
                                fontWeight: FontWeight.w600,
                                color: Sk.dim,
                                fontFamily: Sk.fontFamily,
                              ),
                            ),
                            const SizedBox(height: 15),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // `.acts button`: flex 1, padding 8px 12px,
                                // border 2.4px ink, radius 9, 800 13px/1.
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _close('cancel'),
                                    child: MouseRegion(
                                      cursor: SystemMouseCursors.click,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: const ShapeDecoration(
                                          color: Sk.fill,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(9),
                                            ),
                                            side: BorderSide(
                                              color: Sk.ink,
                                              width: 2.4,
                                            ),
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Cancel',
                                          style: TextStyle(
                                            fontSize: 13,
                                            height: 1,
                                            fontWeight: FontWeight.w800,
                                            color: Sk.text,
                                            fontFamily: Sk.fontFamily,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _close('deploy'),
                                    child: MouseRegion(
                                      cursor: SystemMouseCursors.click,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: const ShapeDecoration(
                                          color: Sk.ink,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(9),
                                            ),
                                            side: BorderSide(
                                              color: Sk.ink,
                                              width: 2.4,
                                            ),
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Deploy',
                                          style: TextStyle(
                                            fontSize: 13,
                                            height: 1,
                                            fontWeight: FontWeight.w800,
                                            color: Sk.fill,
                                            fontFamily: Sk.fontFamily,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
