import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/fx/squashy.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-notify-stack>` — toasts curve in on itano contrails; Clear all
/// launches the whole stack off with シュババ.
class SkNotifyStackDemo extends StatefulWidget {
  const SkNotifyStackDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkNotifyStackDemo> createState() => _SkNotifyStackDemoState();
}

class _SkNotifyStackDemoState extends State<SkNotifyStackDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  final _toasts = <String>[];
  var _ids = 0;
  int? _hoverToast;
  var _addHover = false;
  late final Ticker _ticker = createTicker(_tick);
  final Map<int, Spring> _entries = {};

  void _tick(Duration t) {
    final dt = skDt(t);
    var any = false;
    for (final s in _entries.values) {
      s.step(dt);
      if (!s.settled) any = true;
    }
    if (!any) _ticker.stop();
    setState(() {});
  }

  void _incoming() {
    final id = _ids++;
    setState(() {
      _toasts.add('Build passed · #$_ids');
      _entries[id] = Spring(0, 320, 12);
    });
    final s = _entries[id]!;
    s.x = 0;
    s.to = 1;
    s.v = 8;
    if (!_ticker.isActive) _ticker.start();
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.4);
    // itano contrail: curving smoke + sparks
    fx.smear(c + const Offset(180, -60), c, width: 10, color: SkFxColors.shade);
    fx.puffs(c + const Offset(60, -30), n: 4, size: 9);
    fx.ticks(c, dir: math.pi - 0.4, n: 3, r: 6, len: 15);
    fx.sfx('bon', c + const Offset(0, -40), size: 52);
  }

  void _dismiss(int i) {
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.3);
    fx.puffs(c, n: 3, size: 10);
    setState(() {
      _toasts.removeAt(i);
    });
  }

  void _clearAll() {
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.4);
    fx.ticks(c, dir: math.pi - 0.6, n: 4, r: 6, len: 18);
    fx.sfx('shubaba', c - const Offset(0, 30), size: 62);
    for (var i = 0; i < _toasts.length; i++) {
      Future.delayed(Duration(milliseconds: 70 * i), () {
        if (!mounted) return;
        setState(() {
          if (_toasts.isNotEmpty) _toasts.removeLast();
        });
      });
    }
    widget.said('Cleared stack');
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 224,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            // .body: min-height 142px, padding-top 2px.
            constraints: const BoxConstraints(minHeight: 142),
            padding: const EdgeInsets.only(top: 2),
            child: _toasts.isEmpty
                ? Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: SkChrome.box(
                        radius: 13,
                        shadowOff: const Offset(4, 5),
                      ),
                      child: Text(
                        'All clear!',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          color: Sk.text,
                          fontFamily: Sk.fontFamily,
                        ),
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < _toasts.length; i++)
                        Transform.translate(
                          offset: Offset((1 - (_entries[i]?.x ?? 1)) * 260, 0),
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            onEnter: (_) => setState(() => _hoverToast = i),
                            onExit: (_) => setState(() => _hoverToast = null),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: SkChrome.box(
                                radius: 12,
                                shadowOff: const Offset(4, 5),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _toasts[i],
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        height: 1.15,
                                        color: Sk.text,
                                        fontFamily: Sk.fontFamily,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _dismiss(i),
                                    child: Text(
                                      '×',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        height: 1.15,
                                        // .toast:hover .x { color: var(--sk-acc) }
                                        color: _hoverToast == i
                                            ? Sk.acc
                                            : Sk.dim,
                                        fontFamily: Sk.fontFamily,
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
          // .stage gap: 10px between .body and .acts.
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Squashy(
                low: 0.86,
                child: SkControl(
                  onTap: _incoming,
                  onHover: (h) => setState(() => _addHover = h),
                  // .add-btn: 2px ink border, pill radius, no hard shadow;
                  // hover background #efeeff.
                  decoration: ShapeDecoration(
                    color: _addHover ? const Color(0xFFEFEEFF) : Sk.fill,
                    shape: StadiumBorder(
                      side: BorderSide(color: Sk.ink, width: 2),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Text(
                    '+ Incoming',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1,
                      color: Sk.text,
                      fontFamily: Sk.fontFamily,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: _clearAll,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: ShapeDecoration(
                    color: Sk.ink,
                    shape: StadiumBorder(),
                  ),
                  child: Text(
                    'Clear all',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      color: Sk.fill,
                      fontFamily: Sk.fontFamily,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
