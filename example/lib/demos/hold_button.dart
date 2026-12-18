import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:sakuga_vfx/fx/sakuga_fx.dart';
import 'package:sakuga_vfx/theme.dart';
import 'package:sakuga_vfx/widgets/chrome.dart';
import 'shared.dart';

/// `<sakuga-hold-button>` — press & hold: the aura charges with ギギギ...; full
/// charge shatters the button (ズバァン!!) and lands Deployed.
class SkHoldButtonDemo extends StatefulWidget {
  const SkHoldButtonDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkHoldButtonDemo> createState() => _SkHoldButtonDemoState();
}

class _SkHoldButtonDemoState extends State<SkHoldButtonDemo>
    with SingleTickerProviderStateMixin, SkFrameDt {
  double _charge = 0; // 0..1
  bool _charging = false;
  bool _done = false;
  bool _shattered = false;
  late final Ticker _ticker = createTicker(_tick);
  Timer? _gigiTimer;
  final math.Random _rnd = math.Random();

  void _tick(Duration t) {
    // Shattered (static until reset) or fully idle — idle the ticker instead
    // of spinning setState at 60fps forever.
    if (_done || (!_charging && _charge <= 0)) {
      _ticker.stop();
      return;
    }
    final dt = skDt(t);
    if (_charging) {
      _charge += 0.84 * dt; // 0.014 per 1/60s frame → per second
      if (_charge >= 1) {
        _charge = 1;
        _shatter();
      }
    } else if (_charge > 0) {
      _charge = math.max(0, _charge - 1.8 * dt); // 0.03 per frame → per second
    }
    setState(() {});
  }

  void _startCharge() {
    if (_done) return;
    setState(() => _charging = true);
    if (!_ticker.isActive) _ticker.start();
    _gigiTimer?.cancel();
    _gigiTimer = Timer.periodic(const Duration(milliseconds: 300), (t) {
      if (!mounted || !_charging || _done) {
        t.cancel();
        return;
      }
      final fx = SakugaFX.instance;
      final c = fx.at(context, 0.5, 0.5);
      fx.glints(
        c + Offset(_rnd.nextDouble() * 40 - 20, -14),
        n: 2,
        size: 5,
        spread: 20,
      );
      if (_charge > 0.3 && _charge.toInt() * 10 % 3 == 0) {
        fx.sfx('gigigi', c + const Offset(0, -40), size: 54);
      }
    });
  }

  void _stopCharge() {
    setState(() => _charging = false);
    _gigiTimer?.cancel();
  }

  void _shatter() {
    _gigiTimer?.cancel();
    setState(() {
      _shattered = true;
      _done = true;
    });
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.5);
    fx.burst(c, size: 1.25);
    fx.shards(c, n: 10, speed: 340);
    fx.sfx('zubaan', c - const Offset(0, 10), size: 110);
    widget.said('Confirmed!');
  }

  void _reset() {
    setState(() {
      _charge = 0;
      _done = false;
      _shattered = false;
      _charging = false;
    });
  }

  @override
  void dispose() {
    _gigiTimer?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Listener(
          onPointerDown: (_) => _startCharge(),
          onPointerUp: (_) => _stopCharge(),
          onPointerCancel: (_) => _stopCharge(),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: _shattered ? _reset : null,
              child: Container(
                height: 54,
                clipBehavior: Clip.antiAlias,
                decoration: SkChrome.box(
                  fill: _shattered || _charge <= 0.9 ? Sk.fill : Sk.ink,
                  radius: 16,
                  shadowOff: const Offset(5, 6),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // .fill — absolute left/top/bottom, bg var(--sk-soft);
                    // hidden once inverted (charge > 0.9).
                    if (!_shattered && _charge > 0 && _charge <= 0.9)
                      Positioned.fill(
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: _charge,
                          child: ColoredBox(color: Sk.shade),
                        ),
                      ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 196),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: _label(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: SizedBox(
            width: 160,
            height: 8,
            child: LinearProgressIndicator(
              value: _charge,
              backgroundColor: Sk.chip,
              color: Sk.acc,
              minHeight: 8,
            ),
          ),
        ),
      ],
    );
  }

  // .lbl — inline-flex, align-items center, gap 8px; .btn.done shows the
  // check mark, .btn.inv shows the triangle.
  List<Widget> _label() {
    if (_shattered) {
      return [
        const SizedBox(
          width: 20,
          height: 16,
          child: CustomPaint(painter: _ChkPainter()),
        ),
        const SizedBox(width: 8),
        Text('Deployed', style: _btnStyle(Sk.ink)),
      ];
    }
    if (_charge > 0.9) {
      return [
        const SizedBox(
          width: 16,
          height: 16,
          child: CustomPaint(painter: _TriPainter()),
        ),
        const SizedBox(width: 8),
        Text('RELEASE!', style: _btnStyle(Sk.fill)),
      ];
    }
    return [Text('Hold to deploy', style: _btnStyle(Sk.ink))];
  }

  // .btn — font: 800 16px/1 system sans (not the display face).
  TextStyle _btnStyle(Color color) => TextStyle(
    fontFamily: Sk.fontFamily,
    fontSize: 16,
    height: 1.0,
    fontWeight: FontWeight.w800,
    color: color,
  );
}

/// `.tri` — 16×16, fill: var(--sk-soft).
class _TriPainter extends CustomPainter {
  const _TriPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.18, size.height * 0.12)
      ..lineTo(size.width * 0.86, size.height * 0.5)
      ..lineTo(size.width * 0.18, size.height * 0.88)
      ..close();
    canvas.drawPath(path, Paint()..color = Sk.shade);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// `.chk` — 20×16, stroke: var(--sk-acc), stroke-width 4.2, round cap/join.
class _ChkPainter extends CustomPainter {
  const _ChkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.12, size.height * 0.55)
      ..lineTo(size.width * 0.36, size.height * 0.85)
      ..lineTo(size.width * 0.88, size.height * 0.16);
    canvas.drawPath(
      path,
      Paint()
        ..color = Sk.acc
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
