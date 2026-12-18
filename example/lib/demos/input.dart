import 'package:flutter/material.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-input>` — focusing pops a couple of キラ glints.
class SkInputDemo extends StatefulWidget {
  const SkInputDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkInputDemo> createState() => _SkInputDemoState();
}

class _SkInputDemoState extends State<SkInputDemo> {
  final _controller = TextEditingController();

  void _onFocus(bool has) {
    if (!has) {
      widget.said(
        'change: ${_controller.text.isEmpty ? '""' : _controller.text}',
      );
      return;
    }
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.5);
    fx.glints(c, n: 3, size: 7, spread: 34);
    fx.sfx('kira', c + const Offset(58, -26), size: 40, hollow: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Text',
          style: TextStyle(
            fontSize: 13.5,
            color: Sk.mute,
            fontFamily: Sk.fontFamily,
          ),
        ),
        const SizedBox(height: 4),
        Focus(
          onFocusChange: _onFocus,
          child: Container(
            width: 230,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SkChrome.radius),
              boxShadow: const [
                BoxShadow(color: Sk.shade, offset: Offset(6, 7)),
              ],
            ),
            child: TextField(
              controller: _controller,
              cursorColor: Sk.ink,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Sk.text,
                fontFamily: Sk.fontFamily,
              ),
              decoration: InputDecoration(
                hintText: 'Type something',
                hintStyle: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Sk.dim,
                  fontFamily: Sk.fontFamily,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                filled: true,
                fillColor: Sk.fill,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(SkChrome.radius),
                  borderSide: const BorderSide(
                    color: Sk.ink,
                    width: SkChrome.bw,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(SkChrome.radius),
                  borderSide: const BorderSide(
                    color: Sk.ink,
                    width: SkChrome.bw,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
