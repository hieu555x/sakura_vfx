import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/fx/squashy.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-command>` — ⌘K palette; the panel zip-snaps open, rows invert for a
/// frame on execute. Ctrl/Cmd+K works too.
class SkCommandDemo extends StatefulWidget {
  const SkCommandDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkCommandDemo> createState() => _SkCommandDemoState();
}

class _SkCommandDemoState extends State<SkCommandDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  bool _open = false;
  int _selected = 0;
  int _execRow = -1;
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _s = Spring(0, 420, 13); // 0 closed → 1 open
  final _rows = const ['Deploy to production', 'Open the docs', 'Toggle theme'];

  void _tick(Duration t) {
    _s.step(skDt(t));
    if (_s.settled) _ticker.stop();
    setState(() {});
  }

  void _toggle(bool open) {
    if (open == _open) return;
    setState(() => _open = open);
    _s.to = open ? 1 : 0;
    _s.v = open ? 7 : -7;
    if (!_ticker.isActive) _ticker.start();
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.3);
    if (open) {
      fx.smear(c + const Offset(0, 40), c, width: 30, color: SkFxColors.shade);
      fx.sfx('hyun', c + const Offset(96, -24), size: 44);
    } else {
      fx.puffs(c, n: 3, size: 12);
    }
  }

  void _execute(int i) {
    final fx = SakugaFX.instance;
    setState(() => _execRow = i);
    final c = fx.at(context, 0.5, 0.55);
    fx.ticks(c + const Offset(30, 0), dir: 0.2, n: 3, r: 3, len: 12);
    Future.delayed(const Duration(milliseconds: 130), () {
      if (mounted) {
        setState(() => _execRow = -1);
        _toggle(false);
      }
    });
    widget.said('Executed: ${_rows[i]}');
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () =>
            _toggle(true),
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () =>
            _toggle(true),
      },
      child: Focus(
        autofocus: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Squashy(
              low: 0.86,
              child: SkControl(
                onTap: () => _toggle(true),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 9,
                ),
                decoration: SkChrome.box(
                  radius: 13,
                  shadowOff: const Offset(4, 5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt_rounded, size: 18, color: Sk.ink),
                    const SizedBox(width: 10),
                    Text(
                      'Open',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        color: Sk.text,
                        fontFamily: Sk.fontFamily,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Sk.fill,
                        border: Border.all(color: Sk.ink, width: 2),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        '⌘K',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          color: Sk.ink,
                          fontFamily: Sk.fontFamily,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: _s.x01,
                child: Opacity(
                  opacity: _s.x01,
                  child: Container(
                    width: 310,
                    decoration: SkChrome.box(),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Sk.ink, width: 2.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Text(
                                '⌘',
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1,
                                  fontWeight: FontWeight.w800,
                                  color: Sk.ink,
                                  fontFamily: Sk.fontFamily,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Type a command…',
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.2,
                                    fontWeight: FontWeight.w600,
                                    color: Sk.dim,
                                    fontFamily: Sk.fontFamily,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            children: [
                              for (var i = 0; i < _rows.length; i++)
                                MouseRegion(
                                  onHover: (_) {
                                    if (_selected != i) {
                                      setState(() => _selected = i);
                                    }
                                  },
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _execute(i),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _execRow == i
                                            ? Sk.ink
                                            : _selected == i
                                            ? const Color(0xFFD6D3FF)
                                            : Colors.transparent,
                                        border: i > 0
                                            ? const Border(
                                                top: BorderSide(
                                                  color: Color(0x241D1A4A),
                                                  width: 1.5,
                                                ),
                                              )
                                            : null,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _rows[i],
                                            style: TextStyle(
                                              fontSize: 14.5,
                                              height: 1.2,
                                              fontWeight: FontWeight.w700,
                                              color: _execRow == i
                                                  ? Sk.fill
                                                  : Sk.text,
                                              fontFamily: Sk.fontFamily,
                                            ),
                                          ),
                                          Opacity(
                                            opacity:
                                                _selected == i || _execRow == i
                                                ? 1
                                                : 0,
                                            child: AnimatedScale(
                                              scale:
                                                  _selected == i ||
                                                      _execRow == i
                                                  ? 1
                                                  : 0.8,
                                              duration: const Duration(
                                                milliseconds: 120,
                                              ),
                                              child: Container(
                                                width: 26,
                                                height: 22,
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: _execRow == i
                                                        ? Sk.fill
                                                        : Sk.ink,
                                                    width: 2,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  color: _execRow == i
                                                      ? Sk.acc
                                                      : Sk.fill,
                                                ),
                                                child: Text(
                                                  '↵',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    height: 1,
                                                    fontWeight: FontWeight.w800,
                                                    color: _execRow == i
                                                        ? Colors.white
                                                        : Sk.ink,
                                                    fontFamily: Sk.fontFamily,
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
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
