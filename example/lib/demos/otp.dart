import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/fx/squashy.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-otp>` — type 4 digits: each box pops with バチッ; the 4th triggers a
/// 4-hit finisher and ドン!.
class SkOtpDemo extends StatefulWidget {
  const SkOtpDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkOtpDemo> createState() => _SkOtpDemoState();
}

class _SkOtpDemoState extends State<SkOtpDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  final _digits = List.filled(4, '');
  late final Ticker _ticker = createTicker(_tick);
  final List<Spring> _pops = List.generate(4, (_) => Spring(1, 380, 11));
  final _focus = FocusNode();
  int _hits = 0;

  void _tick(Duration t) {
    final dt = skDt(t);
    var any = false;
    for (final s in _pops) {
      s.step(dt);
      if (!s.settled) any = true;
    }
    if (_hits > 0) any = true;
    if (!any) _ticker.stop();
    if (_hits > 0) _hits--;
    setState(() {});
  }

  void _onKey(KeyEvent e) {
    if (e is KeyDownEvent) {
      final ch = e.character;
      if (ch != null && RegExp(r'^\d$').hasMatch(ch)) {
        final i = _digits.indexWhere((d) => d.isEmpty);
        if (i >= 0) {
          setState(() => _digits[i] = ch);
          _pop(i);
          if (i == 3) _finisher();
        }
      } else if (e.logicalKey == LogicalKeyboardKey.backspace) {
        final i = _digits.lastIndexWhere((d) => d.isNotEmpty);
        if (i >= 0) setState(() => _digits[i] = '');
      }
    }
  }

  void _pop(int i) {
    _pops[i].x = 0.6;
    _pops[i].to = 1;
    _pops[i].v = 7;
    if (!_ticker.isActive) _ticker.start();
    final fx = SakugaFX.instance;
    final c = fx.at(context, (i + 0.5) / 4, 0.5);
    fx.ticks(c, dir: -0.8, n: 2, r: 3, len: 10);
    fx.sfx('bachi', c + const Offset(0, -34), size: 44);
  }

  void _finisher() {
    final fx = SakugaFX.instance;
    for (var i = 0; i < 4; i++) {
      Future.delayed(Duration(milliseconds: 90 * i), () {
        if (!mounted) return;
        final c = fx.at(context, (i + 0.5) / 4, 0.5);
        fx.smear(
          c + const Offset(-60, -40),
          c + const Offset(40, 30),
          width: 6,
          color: SkFxColors.ink,
        );
        fx.glints(c, n: 2, size: 6, spread: 14);
      });
    }
    Future.delayed(const Duration(milliseconds: 380), () {
      if (!mounted) return;
      final c = fx.at(context, 0.5, 0.4);
      fx.sfx('don', c - const Offset(0, 10), size: 90);
      fx.burst(c, size: 1.1);
    });
    widget.said('Verified: ${_digits.join()}');
  }

  void _simulate() {
    setState(() {
      for (var i = 0; i < 4; i++) {
        _digits[i] = '${(i + 1) % 10}';
      }
    });
    for (var i = 0; i < 4; i++) {
      Future.delayed(Duration(milliseconds: 120 * i), () => _pop(i));
    }
    Future.delayed(const Duration(milliseconds: 500), _finisher);
  }

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KeyboardListener(
          focusNode: _focus,
          autofocus: true,
          onKeyEvent: _onKey,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 4; i++)
                Transform.scale(
                  scale: _pops[i].x,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 48,
                        height: 56,
                        margin: EdgeInsets.only(right: i < 3 ? 10 : 0),
                        alignment: Alignment.center,
                        decoration: SkChrome.box(
                          radius: 13,
                          shadowOff: const Offset(4, 5),
                          // `.cell.hot` #e8e6ff while next up, `.cell.done`
                          // #d5d1ff once filled.
                          fill: _digits[i].isNotEmpty
                              ? const Color(0xFFD5D1FF)
                              : (i == _digits.indexWhere((d) => d.isEmpty)
                                    ? const Color(0xFFE8E6FF)
                                    : Sk.fill),
                        ),
                        child: Text(
                          _digits[i],
                          style: TextStyle(
                            fontSize: 24,
                            height: 1,
                            fontWeight: FontWeight.w900,
                            color: Sk.ink,
                            fontFamily: Sk.fontFamily,
                          ),
                        ),
                      ),
                      // `.badge` — 26×26 acc coin that pops on a filled cell.
                      if (_digits[i].isNotEmpty && _pops[i].x < 0.97)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Transform.scale(
                            scale: (1.3 - _pops[i].x).clamp(0.0, 1.0),
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Sk.acc,
                                border: Border.fromBorderSide(
                                  BorderSide(color: Sk.ink, width: 2.5),
                                ),
                              ),
                              child: const CheckIcon(
                                color: Sk.fill,
                                size: Size(14, 11),
                                strokeWidth: 3.4,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Squashy(
          low: 0.86,
          child: SkControl(
            onTap: _simulate,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: const ShapeDecoration(
              color: Sk.fill,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(9)),
                side: BorderSide(color: Sk.ink, width: 2),
              ),
            ),
            child: Text(
              'Simulate combo',
              style: TextStyle(
                fontSize: 12,
                height: 1,
                fontWeight: FontWeight.w700,
                color: Sk.text,
                fontFamily: Sk.fontFamily,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
