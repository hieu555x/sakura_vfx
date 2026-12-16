import 'package:flutter/material.dart';

import '../fx/katakana.dart';
import '../fx/katakana_data.dart';
import '../fx/sakuga_fx.dart';
import '../theme.dart';

/// Shared control chrome: 3.2px ink borders, 15px radius, hard 6x7 offset
/// shadow — the `--sk-*` defaults of the web components.
abstract final class SkChrome {
  static const bw = 3.2;
  static const radius = 15.0;
  static const shadowOff = Offset(6, 7);

  static ShapeDecoration box({
    Color fill = Sk.fill,
    Color border = Sk.ink,
    Color shadow = Sk.shade,
    double radius = radius,
    Offset shadowOff = shadowOff,
  }) {
    return ShapeDecoration(
      color: fill,
      shadows: [BoxShadow(color: shadow, offset: shadowOff)],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: border, width: bw),
      ),
    );
  }

  static const display = TextStyle(
    fontFamily: Sk.displayFamily,
    fontStyle: FontStyle.italic,
    fontWeight: FontWeight.w800,
    color: Sk.ink,
  );
}

/// The one-frame impact frame: invert the control's colours (ink background,
/// fill text), matching `.btn.inv`.
class ImpactFrame extends StatelessWidget {
  const ImpactFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Sk.ink,
      child: IconTheme.merge(
        data: const IconThemeData(color: Sk.fill),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Sk.fill),
          child: child,
        ),
      ),
    );
  }
}

/// A pill button/link used across the gallery (filters, links, card actions).
class SkPill extends StatefulWidget {
  const SkPill({
    super.key,
    required this.label,
    this.onTap,
    this.active = false,
    this.height = 32,
    this.fontSize = 13,
    this.trailing,
    this.tooltip,
  });

  final String label;
  final VoidCallback? onTap;
  final bool active;
  final double height;
  final double fontSize;
  final Widget? trailing;
  final String? tooltip;

  @override
  State<SkPill> createState() => _SkPillState();
}

class _SkPillState extends State<SkPill> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.active;
    final hover = _hover && !active;
    final child = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (h) => setState(() => _hover = h),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: widget.height,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: ShapeDecoration(
            color: active ? Sk.text : Colors.transparent,
            shape: StadiumBorder(
              side: BorderSide(
                color: active || hover ? Sk.text : Sk.line,
                width: 1.5,
              ),
            ),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: widget.fontSize,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : Sk.text,
                  ),
                ),
              ),
              if (widget.trailing != null) ...[
                const SizedBox(width: 6),
                widget.trailing!,
              ],
            ],
          ),
        ),
      ),
    );
    if (widget.tooltip != null) {
      return Tooltip(message: widget.tooltip!, child: child);
    }
    return child;
  }
}

/// Small live katakana canvas (used by the SFX chips).
class KatakanaView extends StatelessWidget {
  const KatakanaView(this.word, {super.key, this.width = 96, this.height = 44});

  final String word;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _KatakanaPainter(word),
    );
  }
}

class _KatakanaPainter extends CustomPainter {
  _KatakanaPainter(this.word);

  final String word;

  @override
  void paint(Canvas canvas, Size size) {
    final entry = kKatakanaWords[word];
    if (entry == null) return;
    final style = SakugaFX.sfxBarEntries
        .firstWhere((e) => e.$1 == word, orElse: () => ('', '', 'solid'))
        .$3;
    paintKatakana(
      canvas,
      word,
      Offset.zero & size,
      ink: SkFxColors.ink,
      edge: SkFxColors.fill,
      hollow: style == 'hollow',
      dotted: style == 'dotted',
    );
  }

  @override
  bool shouldRepaint(_KatakanaPainter old) => old.word != word;
}
