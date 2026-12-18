import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-copy>` — click: a 2-frame impact flash, カシャッ!, and the value is
/// copied to the clipboard.
class SkCopyDemo extends StatefulWidget {
  const SkCopyDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkCopyDemo> createState() => _SkCopyDemoState();
}

class _SkCopyDemoState extends State<SkCopyDemo> {
  static const _value = 'npm i sakuga-vfx';
  bool _invert = false;

  void _copy() {
    final fx = SakugaFX.instance;
    setState(() => _invert = true);
    final c = fx.at(context, 0.5, 0.5);
    fx.sfx('kasha', c + const Offset(0, -40), size: 56);
    fx.ticks(c + const Offset(24, -6), dir: -0.4, n: 3, r: 4, len: 13);
    Clipboard.setData(const ClipboardData(text: _value));
    Future.delayed(const Duration(milliseconds: 110), () {
      if (mounted) setState(() => _invert = false);
    });
    widget.said('Copied: $_value');
  }

  @override
  Widget build(BuildContext context) {
    // `.pill { min-width: 248px; height: 52px; padding: 0 8px 0 18px;
    // border-radius: 999px; box-shadow: 5px 6px 0 soft; gap: 14px;
    // justify-content: space-between }`
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 248, minHeight: 52),
      child: SkControl(
        onTap: _copy,
        padding: const EdgeInsets.only(left: 18, right: 8),
        decoration: SkChrome.box(
          fill: _invert ? Sk.ink : Sk.fill,
          border: _invert ? Sk.fill : Sk.ink,
          radius: 999,
          shadowOff: const Offset(5, 6),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // `.code { font: 700 14px/1 mono; letter-spacing: -.01em }`
              Text(
                _value,
                style: TextStyle(
                  fontSize: 14,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.14,
                  color: _invert ? Sk.fill : Sk.ink,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(width: 14),
              // `.btn { 34x34; border-radius: 10px; bg ink; color card }`;
              // copied: `.chk { stroke: acc }` replaces `.ico` on `.pill.inv .btn`
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: _invert ? Sk.fill : Sk.ink,
                ),
                alignment: Alignment.center,
                child: Icon(
                  _invert ? Icons.check_rounded : Icons.copy_rounded,
                  size: 17,
                  color: _invert ? Sk.acc : Sk.fill,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
