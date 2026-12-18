import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-composer>` — type for key pulses (カタカタ), Enter or the socket
/// button rockets the message off as a beam.
class SkComposerDemo extends StatefulWidget {
  const SkComposerDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkComposerDemo> createState() => _SkComposerDemoState();
}

class _SkComposerDemoState extends State<SkComposerDemo> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  int _pulse = 0;
  DateTime _lastPulse = DateTime.now();

  void _onChanged(String s) {
    final now = DateTime.now();
    if (now.difference(_lastPulse).inMilliseconds > 90) {
      _lastPulse = now;
      _pulse++;
      final fx = SakugaFX.instance;
      final c = fx.at(context, 0.5, 0.5);
      fx.glints(
        c + Offset(math.Random().nextDouble() * 60 - 30, 0),
        n: 1,
        size: 4,
        spread: 8,
      );
      if (_pulse % 4 == 0) {
        fx.sfx('katakata', c + const Offset(0, -34), size: 44);
      }
    }
  }

  void _send() {
    final text = _controller.text.trim();
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.5);
    // beam launch: fast capsule + sparks + puffs, then ドーン above
    fx.smear(
      c,
      c - const Offset(0, 150),
      width: 34,
      color: SkFxColors.shadeDeep,
    );
    fx.ticks(c - const Offset(0, 30), dir: -math.pi / 2, n: 5, r: 8, len: 22);
    fx.puffs(c + const Offset(0, 16), n: 4, size: 12);
    fx.sfx('doon', c - const Offset(0, 60), size: 72);
    _controller.clear();
    setState(() {});
    widget.said('Sent: ${text.isEmpty ? '(empty)' : text}');
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 276,
      height: 52,
      padding: const EdgeInsets.only(left: 16, right: 7),
      decoration: SkChrome.box(radius: 999, shadowOff: const Offset(5, 6)),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              onChanged: _onChanged,
              onSubmitted: (_) => _send(),
              cursorColor: Sk.ink,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Sk.text,
                fontFamily: Sk.fontFamily,
              ),
              decoration: InputDecoration(
                hintText: 'Ask anything...',
                hintStyle: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: Sk.dim,
                  fontFamily: Sk.fontFamily,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          // `.socket` (38×38 #efeeff) with the `.send` ink button on top.
          GestureDetector(
            onTap: _send,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFEFEEFF),
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Sk.ink,
                  ),
                  child: const Icon(
                    Icons.rocket_launch_rounded,
                    size: 18,
                    color: Sk.fill,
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
