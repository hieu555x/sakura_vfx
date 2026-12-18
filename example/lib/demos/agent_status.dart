import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/fx/squashy.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-agent-status>` — a status pill that cycles idle → thinking → tool →
/// streaming → done, with a pulse per state change.
class SkAgentStatusDemo extends StatefulWidget {
  const SkAgentStatusDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkAgentStatusDemo> createState() => _SkAgentStatusDemoState();
}

class _SkAgentStatusDemoState extends State<SkAgentStatusDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  int _state = 0;
  static const _states = ['idle', 'thinking', 'tool', 'streaming', 'done'];
  late final Ticker _ticker = createTicker(_tick);
  late final Spring _pulse = Spring(1, 300, 11);
  Timer? _timer;
  bool _runHover = false;

  void _tick(Duration t) {
    _pulse.step(skDt(t));
    if (_pulse.settled) _ticker.stop();
    setState(() {});
  }

  void _setState(int i) {
    setState(() => _state = i);
    _pulse.x = 0.82;
    _pulse.to = 1;
    _pulse.v = 5;
    if (!_ticker.isActive) _ticker.start();
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.5);
    fx.glints(c, n: 3, size: 6, spread: 26);
    if (_states[i] == 'done') {
      fx.sfx('bachi', c + const Offset(0, -34), size: 50);
      fx.glints(c, n: 4, size: 8, spread: 30);
    } else if (_states[i] == 'tool') {
      fx.sfx('gogo', c + const Offset(0, -36), size: 54);
    } else if (_states[i] == 'thinking') {
      fx.sfx('shubaba', c + const Offset(0, -36), size: 56);
    }
    widget.said('State: ${_states[i]}');
  }

  void _runTurn() {
    _timer?.cancel();
    var i = 1;
    _setState(i);
    _timer = Timer.periodic(const Duration(milliseconds: 900), (t) {
      i++;
      if (i >= _states.length) {
        t.cancel();
        return;
      }
      _setState(i);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.scale(
          scale: _pulse.x,
          child: Container(
            constraints: const BoxConstraints(minWidth: 176),
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: SkChrome.box(
              radius: 999,
              shadowOff: const Offset(5, 6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StatusIcon(_iconFor(_state)),
                const SizedBox(width: 10),
                Text(
                  _states[_state],
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    color: Sk.ink,
                    fontFamily: Sk.fontFamily,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 38),
        Squashy(
          low: 0.85,
          child: SkControl(
            onTap: _runTurn,
            onHover: (h) => setState(() => _runHover = h),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: ShapeDecoration(
              color: _runHover ? Sk.acc : Sk.fill,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
                side: const BorderSide(color: Sk.acc, width: 2),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Run turn',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: _runHover ? Colors.white : Sk.acc,
                    fontFamily: Sk.fontFamily,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.play_arrow_rounded,
                  size: 13,
                  color: _runHover ? Colors.white : Sk.acc,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // .dot-h (idle), .dot-l (thinking), .dot-p (tool/streaming), .chk (done).
  _Dot _iconFor(int state) => switch (state) {
    0 => _Dot.hollow,
    1 => _Dot.circle,
    2 || 3 => _Dot.square,
    _ => _Dot.check,
  };
}

enum _Dot { hollow, circle, square, check }

class _StatusIcon extends StatelessWidget {
  const _StatusIcon(this.kind);

  final _Dot kind;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: Center(
        child: switch (kind) {
          _Dot.hollow => Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Sk.ink, width: 2.8),
            ),
          ),
          _Dot.circle => Container(
            width: 15,
            height: 15,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Sk.shadeDeep,
            ),
          ),
          _Dot.square => Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              color: Sk.acc,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          _Dot.check => const CheckIcon(
            color: Sk.acc,
            size: Size(22, 17),
            strokeWidth: 4.5,
          ),
        },
      ),
    );
  }
}
