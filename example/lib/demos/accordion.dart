import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-accordion>` — cracks open with curling wind ribbons (cape whip).
class SkAccordionDemo extends StatefulWidget {
  const SkAccordionDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkAccordionDemo> createState() => _SkAccordionDemoState();
}

class _SkAccordionDemoState extends State<SkAccordionDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  static const _steps = [
    '1. Plan the key frames',
    '2. Brush the in-betweens',
    '3. Fire the impact frame',
  ];

  bool _open = false;
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _s = Spring(0, 340, 12);

  void _tick(Duration t) {
    _s.step(skDt(t));
    if (_s.settled) _ticker.stop();
    setState(() {});
  }

  void _toggle() {
    setState(() => _open = !_open);
    _s.to = _open ? 1 : 0;
    _s.v = _open ? 7 : -7;
    if (!_ticker.isActive) _ticker.start();
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.25);
    if (_open) {
      fx.ribbon(c - const Offset(60, 0), dir: -1.2, len: 80, curl: 1.4);
      fx.ribbon(
        c + const Offset(60, 0),
        dir: -math.pi + 1.2,
        len: 80,
        curl: 1.4,
      );
      fx.sfx('basa', c + const Offset(110, -30), size: 54);
    } else {
      fx.puffs(c, n: 3, size: 11);
    }
    widget.said(_open ? 'Opened' : 'Closed');
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 256,
      decoration: SkChrome.box(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggle,
            // `.hdr { height: 48px; padding: 0 16px; font: 800 14.5px/1.1 }`;
            // `.card.open .hdr-fill` tints the header soft over .12s
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              color: _open ? Sk.shade : Colors.transparent,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tool trace · 3 steps',
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: Sk.text,
                        fontFamily: Sk.fontFamily,
                      ),
                    ),
                  ),
                  // `.chev-wrap { 24x24 }` + `.chev { 16px ink stroke 3.0 }`,
                  // `transition: transform .1s`
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Center(
                      child: AnimatedRotation(
                        turns: _open ? 0.25 : 0,
                        duration: const Duration(milliseconds: 100),
                        curve: Curves.ease,
                        child: const Icon(
                          Icons.expand_more_rounded,
                          size: 16,
                          color: Sk.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ClipRect(
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: _s.x01,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // `.rows { border-top: 2.4px solid var(--sk-ink) }`
                  const Divider(color: Sk.ink, thickness: 2.4, height: 2.4),
                  // `.row { padding: 11px 16px; font: 700 13.5px/1.2; color: ink;
                  // border-bottom: 1.8px solid rgba(29,26,74,.18) }`,
                  // `.row:last-child { border-bottom: 0 }`
                  for (var i = 0; i < _steps.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 11,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        border: i == _steps.length - 1
                            ? null
                            : Border(
                                bottom: BorderSide(
                                  color: Sk.ink.withValues(alpha: 0.18),
                                  width: 1.8,
                                ),
                              ),
                      ),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _steps[i],
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          color: Sk.ink,
                          fontFamily: Sk.fontFamily,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
