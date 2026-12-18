import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-sortable>` — grab & drag any row; it hops slots and clunks home
/// with ガチャン!! and lock dust.
class SkSortableDemo extends StatefulWidget {
  const SkSortableDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkSortableDemo> createState() => _SkSortableDemoState();
}

class _SkSortableDemoState extends State<SkSortableDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  final _items = ['Alpha', 'Bravo', 'Charlie', 'Delta'];
  int? _dragIndex;
  double _dragDy = 0;
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _settle = Spring(0, 420, 13);

  void _tick(Duration t) {
    _settle.step(skDt(t));
    if (_settle.settled) _ticker.stop();
    setState(() {});
  }

  static const _rowH = 48.0;
  static const _gap = 10.0;

  void _onDragUpdate(int i, double dy) {
    setState(() {
      _dragIndex ??= i;
      _dragDy += dy;
    });
    // hop when passing a row boundary
    final moved = (_dragDy / (_rowH + _gap)).round();
    final target = (i + moved).clamp(0, _items.length - 1);
    if (target != i && _dragIndex == i) {
      // live reorder preview
      setState(() {
        final item = _items.removeAt(i);
        _items.insert(target, item);
        _dragDy -= (target - i) * (_rowH + _gap);
      });
    }
  }

  void _onDragEnd() {
    if (_dragIndex == null) return;
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.5);
    fx.sfx('gachan', c + const Offset(0, -34), size: 54);
    fx.puffs(c + const Offset(0, 20), n: 3, size: 9);
    setState(() {
      _dragIndex = null;
      _dragDy = 0;
    });
    _settle.x = 0.2;
    _settle.to = 0;
    _settle.v = -4;
    if (!_ticker.isActive) _ticker.start();
    widget.said('Order: ${_items.map((e) => e.substring(0, 2)).join(' → ')}');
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
        for (var i = 0; i < _items.length; i++)
          Listener(
            onPointerDown: (_) {},
            onPointerMove: (e) => _onDragUpdate(i, e.delta.dy),
            onPointerUp: (_) => _onDragEnd(),
            onPointerCancel: (_) => _onDragEnd(),
            child: MouseRegion(
              // .item: cursor grab; .item.lifted: grabbing.
              cursor: _dragIndex == i
                  ? SystemMouseCursors.grabbing
                  : SystemMouseCursors.grab,
              child: Transform.translate(
                offset: Offset(0, _dragIndex == i ? _dragDy : 0),
                child: Transform.scale(
                  scale: _dragIndex == i ? 1.04 : 1,
                  child: AnimatedContainer(
                    // .item { transition: box-shadow .1s }
                    duration: const Duration(milliseconds: 100),
                    width: 224,
                    height: _rowH,
                    margin: const EdgeInsets.only(bottom: _gap),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: SkChrome.box(
                      radius: 12,
                      shadowOff: _dragIndex == i
                          ? const Offset(9, 14)
                          : const Offset(4, 5),
                    ),
                    child: Row(
                      children: [
                        // .grip: 2x2 grid of 4px dots, 3px gaps, opacity .88.
                        Opacity(
                          opacity: 0.88,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var row = 0; row < 2; row++) ...[
                                if (row > 0) const SizedBox(height: 3),
                                Row(
                                  children: [
                                    for (var col = 0; col < 2; col++) ...[
                                      if (col > 0) const SizedBox(width: 3),
                                      Container(
                                        width: 4,
                                        height: 4,
                                        decoration: const BoxDecoration(
                                          color: Sk.ink,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _items[i],
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            height: 1,
                            color: Sk.text,
                            fontFamily: Sk.fontFamily,
                          ),
                        ),
                      ],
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
