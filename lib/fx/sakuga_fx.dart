import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'katakana.dart';
import 'katakana_data.dart';

/// The sakuga palette used by the effects layer (mirrors `const P` and the
/// `--sk-*` defaults of the web components).
abstract final class SkFxColors {
  static const ink = Color(0xFF1D1A4A);
  static const accent = Color(0xFFFF5FA8);
  static const shade = Color(0xFFB8B3FF);
  static const shadeDeep = Color(0xFF8F8DF7);
  static const line = Color(0xFF5A4FD8);
  static const fill = Color(0xFFFFFFFF);
  static const dim = Color(0xFF7E79A8);
}

/// Real-time delta for ticker callbacks. Feeding `Ticker` elapsed time into
/// `Spring.step` keeps animation speed (and smoothness) correct on any
/// refresh rate — 60, 120 or 144Hz — instead of assuming a fixed 60fps tick.
mixin SkFrameDt<T extends StatefulWidget> on State<T> {
  Duration _skLast = Duration.zero;

  /// Seconds since the previous tick, clamped to ≤1/20s so jank or a ticker
  /// restart never jumps the simulation.
  double skDt(Duration t) {
    final dt = _skLast == Duration.zero
        ? 1 / 60
        : (t - _skLast).inMicroseconds / 1e6;
    _skLast = t;
    if (dt <= 0 || dt > 0.05) return 1 / 60;
    return dt;
  }
}

/// A critically-ish damped spring, integrated like the web core's `Spring`.
class Spring {
  Spring(this.x, this.k, this.d, {this.precision = 0.001}) : v = 0, to = x;

  double x;
  double v;
  double to;
  final double k;
  final double d;
  final double precision;

  double step(double dt) {
    // Sub-step for stability with big frames.
    final steps = (dt / (1 / 240)).ceil().clamp(1, 16);
    final h = dt / steps;
    for (var i = 0; i < steps; i++) {
      final a = (to - x) * k - v * d;
      v += a * h;
      x += v * h;
    }
    if ((x - to).abs() < precision && v.abs() < 0.01) {
      x = to;
      v = 0;
    }
    return x;
  }

  bool get settled => x == to && v == 0;
}

/// A living effect on the shared overlay.
abstract class FxEffect {
  double t = 0;
  bool dead = false;

  /// Returns true while still alive.
  void update(double dt) {
    t += dt;
  }

  void paint(Canvas canvas, double dt);
}

class _FxParticle extends FxEffect {
  _FxParticle({
    required this.pos,
    required this.vel,
    required this.life,
    required this.kind,
    this.size = 6,
    this.color = SkFxColors.ink,
    this.rot = 0,
    this.vr = 0,
    this.grow = 0,
    this.gravity = 0,
    this.stroke = 0,
  });

  final Offset pos;
  final Offset vel;
  final double life;
  final String kind; // tick | spark | shard | puff | ring | glint | cube | drop
  final double size;
  final Color color;
  final double rot;
  final double vr;
  final double grow;
  final double gravity;
  final double stroke;

  double get k => math.min(1.0, math.max(0.0, t / life));

  @override
  void update(double dt) {
    super.update(dt);
    if (t >= life) dead = true;
  }

  @override
  void paint(Canvas canvas, double dt) {
    final p = pos + vel * t + Offset(0, gravity * t * t * 0.5);
    final r = rot + vr * t;
    final alpha = 1.0 - k;
    if (alpha <= 0) return;
    final paint = Paint()..color = color.withValues(alpha: alpha);

    switch (kind) {
      case 'tick':
      case 'spark':
        final len = kind == 'tick'
            ? size * (1 - k * 0.7)
            : size * (0.4 + 0.9 * math.sin(math.pi * (1 - k)));
        if (len <= 0) return;
        final dir = Offset(math.cos(r), math.sin(r));
        canvas.drawLine(
          p - dir * len * 0.5,
          p + dir * len * 0.5,
          paint
            ..strokeWidth = stroke > 0 ? stroke : 2.6
            ..strokeCap = StrokeCap.round,
        );
      case 'puff':
        final rad = size * (0.55 + grow * k);
        paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2);
        canvas.drawCircle(p, rad, paint);
      case 'ring':
        canvas.drawCircle(
          p,
          size * (0.3 + grow * k),
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke * (1 - k * 0.6),
        );
      case 'glint':
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(r);
        final s = size * math.sin(math.pi * (1 - k)).clamp(0.0, 1.0);
        final path = Path()
          ..moveTo(0, -s)
          ..quadraticBezierTo(s * 0.14, -s * 0.14, s, 0)
          ..quadraticBezierTo(s * 0.14, s * 0.14, 0, s)
          ..quadraticBezierTo(-s * 0.14, s * 0.14, -s, 0)
          ..quadraticBezierTo(-s * 0.14, -s * 0.14, 0, -s)
          ..close();
        canvas.drawPath(path, paint);
        canvas.restore();
      case 'shard':
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(r);
        final s = size;
        final path = Path()
          ..moveTo(-s, s * 0.7)
          ..lineTo(0, -s)
          ..lineTo(s, s * 0.5)
          ..close();
        canvas.drawPath(path, paint);
        canvas.restore();
      case 'cube':
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(r);
        final s = size * (1 - k * 0.25);
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: s, height: s),
          paint,
        );
        // top face for the fake-3D debris look
        canvas.drawPath(
          Path()
            ..moveTo(-s / 2, -s / 2)
            ..lineTo(-s / 2 + s * 0.22, -s / 2 - s * 0.22)
            ..lineTo(s / 2 + s * 0.22, -s / 2 - s * 0.22)
            ..lineTo(s / 2, -s / 2)
            ..close(),
          Paint()
            ..color = const Color(0xFFFFFFFF).withValues(alpha: alpha * 0.75),
        );
        canvas.restore();
      case 'drop':
        canvas.drawCircle(p, size * (1 - k * 0.4), paint);
    }
  }
}

/// A brushed katakana word that pops into place, wobbles, then fades.
class FxWord extends FxEffect {
  FxWord({
    required this.word,
    required this.pos,
    required this.size,
    this.hollow = false,
    this.dotted = false,
    this.life = 0.95,
    Color? ink,
    Color? edge,
  }) : ink = ink ?? SkFxColors.ink,
       edge = edge ?? SkFxColors.fill;

  final String word;
  final Offset pos;
  final double size;
  final bool hollow;
  final bool dotted;
  final double life;
  final Color ink;
  final Color edge;

  @override
  void update(double dt) {
    super.update(dt);
    if (t >= life) dead = true;
  }

  @override
  void paint(Canvas canvas, double dt) {
    final overshoot = 1 + 0.65 * math.exp(-t * 9) * math.cos(t * 26); // pop
    final wob = 0.1 * math.exp(-t * 6) * math.sin(t * 30);
    var alpha = 1.0;
    if (t > life * 0.55) alpha = 1 - (t - life * 0.55) / (life * 0.45);
    if (alpha <= 0) return;
    final entry = kKatakanaWords[word];
    if (entry == null) return;
    // Unit-scale cached glyph drawn through canvas.scale: the SVG string is
    // parsed once per word, not once per frame. k = target width / natural.
    final glyph = fxGlyph(word);
    final k = size / (entry[0] as num).toDouble();
    if (k <= 0 || k.isNaN || k.isInfinite) return;
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(wob);
    canvas.scale(overshoot * k, overshoot * k);
    // Stroke widths divided by k so they stay constant on screen.
    final edgePaint = Paint()
      ..color = edge.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (dotted ? 7.5 : 9) / k
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final inkPaint = Paint()..color = ink.withValues(alpha: alpha);
    if (dotted) {
      // dotted outline: punch dashes out of the fill by stroking dashes of edge
      for (final metric in glyph.path.computeMetrics()) {
        var dist = 0.0;
        final dash = 5.0 / k, gap = 5.0 / k;
        while (dist < metric.length) {
          final seg = metric.extractPath(
            dist,
            math.min(dist + dash, metric.length),
          );
          canvas.drawPath(seg, edgePaint..strokeWidth = 12 / k);
          dist += dash + gap;
        }
      }
      canvas.drawPath(glyph.path, inkPaint);
    } else if (hollow) {
      canvas.drawPath(glyph.path, edgePaint);
      canvas.drawPath(
        glyph.path,
        Paint()
          ..color = ink.withValues(alpha: 0)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        glyph.path,
        Paint()
          ..color = ink.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 / k
          ..strokeCap = StrokeCap.round,
      );
    } else {
      canvas.drawPath(glyph.path, edgePaint);
      canvas.drawPath(glyph.path, inkPaint);
    }
    canvas.restore();
  }
}

/// A curling wind ribbon (cape whip / unfurl).
class FxRibbon extends FxEffect {
  FxRibbon({
    required this.origin,
    required this.dir,
    this.len = 90,
    this.curl = 1.2,
    this.life = 0.55,
    this.color = SkFxColors.shadeDeep,
    this.width = 5,
  });

  final Offset origin;
  final double dir; // radians
  final double len;
  final double curl;
  final double life;
  final Color color;
  final double width;

  @override
  void update(double dt) {
    super.update(dt);
    if (t >= life) dead = true;
  }

  @override
  void paint(Canvas canvas, double dt) {
    final k = (t / life).clamp(0.0, 1.0);
    final alpha = (1 - k) * 0.9;
    if (alpha <= 0) return;
    final reveal = math.min(1.0, k * 1.6);
    final paint = Paint()
      ..color = color.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * (1 - k * 0.5)
      ..strokeCap = StrokeCap.round;
    final path = Path();
    const segs = 14;
    var started = false;
    for (var i = 0; i <= segs; i++) {
      final f = i / segs;
      if (f > reveal) break;
      // a curling whip: main direction + sine curl that tightens at the tail
      final wobble =
          math.sin(f * math.pi * 2.2 * curl) * len * 0.32 * (0.3 + f);
      final along = f * len * (0.6 + 0.6 * k);
      final a = dir + wobble * 0.02 * curl;
      final pt =
          origin +
          Offset(math.cos(a), math.sin(a)) * along +
          Offset(math.cos(dir + math.pi / 2), math.sin(dir + math.pi / 2)) *
              wobble;
      if (!started) {
        path.moveTo(pt.dx, pt.dy);
        started = true;
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    canvas.drawPath(path, paint);
  }
}

/// A dash smear capsule between two points (flash-step / swipe).
class FxSmear extends FxEffect {
  FxSmear(
    this.from,
    this.to, {
    this.life = 0.3,
    this.width = 26,
    this.color = SkFxColors.shade,
  });

  final Offset from;
  final Offset to;
  final double life;
  final double width;
  final Color color;

  @override
  void update(double dt) {
    super.update(dt);
    if (t >= life) dead = true;
  }

  @override
  void paint(Canvas canvas, double dt) {
    final k = t / life;
    final alpha = (1 - k) * 0.85;
    if (alpha <= 0) return;
    final paint = Paint()
      ..color = color.withValues(alpha: alpha)
      ..strokeWidth = width * (1 - k * 0.6)
      ..strokeCap = StrokeCap.round;
    // the smear lags behind the motion and catches up
    final lag = 1 - math.exp(-k * 6);
    canvas.drawLine(from, Offset.lerp(from, to, lag)!, paint);
  }
}

/// The shared effects layer — the Flutter twin of the site's single fixed
/// canvas over the page. Spawn effects in global (window) coordinates.
class SakugaFX extends ChangeNotifier {
  SakugaFX._();
  static final SakugaFX instance = SakugaFX._();

  final List<FxEffect> effects = [];
  bool get hasLive => effects.isNotEmpty;
  bool paused = false;

  Ticker? _ticker;
  Duration _last = Duration.zero;

  void _ensureTicker(TickerProvider? vsync) {
    if (_ticker != null) return;
    final provider = vsync ?? _RootVsync();
    _ticker = provider.createTicker(_onTick);
  }

  void _kick(TickerProvider? vsync) {
    if (paused) return;
    _ensureTicker(vsync);
    if (_ticker!.isActive) return;
    _last = Duration.zero;
    _ticker!.start();
  }

  /// Public kick so the overlay widget can resume the ticker.
  void kick(TickerProvider vsync) => _kick(vsync);

  void _onTick(Duration elapsed) {
    if (_last == Duration.zero) {
      _last = elapsed;
      return;
    }
    final dt = math.min((elapsed - _last).inMicroseconds / 1e6, 0.05);
    _last = elapsed;
    for (final e in effects) {
      e.update(dt);
    }
    effects.removeWhere((e) => e.dead);
    if (effects.isEmpty) {
      _ticker!.stop();
    }
    notifyListeners();
  }

  void add(FxEffect e, {TickerProvider? vsync}) {
    if (paused) return;
    effects.add(e);
    _kick(vsync);
  }

  void clear() {
    effects.clear();
    notifyListeners();
  }

  // ── spawners (global coordinates) ────────────────────────────────────────

  Offset at(BuildContext context, [double fx = 0.5, double fy = 0.5]) {
    final box = context.findRenderObject()! as RenderBox;
    final tl = box.localToGlobal(Offset.zero);
    return tl + Offset(box.size.width * fx, box.size.height * fy);
  }

  void ticks(
    Offset at, {
    double dir = -math.pi / 2,
    int n = 3,
    double r = 6,
    double len = 16,
    Color? color,
    TickerProvider? vsync,
  }) {
    final rnd = math.Random();
    for (var i = 0; i < n; i++) {
      final a = dir + (rnd.nextDouble() - 0.5) * 0.9;
      final rr = r + rnd.nextDouble() * 8;
      effects.add(
        _FxParticle(
          pos: at + Offset(math.cos(a), math.sin(a)) * rr,
          vel: Offset(math.cos(a), math.sin(a)) * 60,
          rot: a,
          life: 0.32 + rnd.nextDouble() * 0.15,
          kind: 'tick',
          size: len * (0.8 + rnd.nextDouble() * 0.5),
          color: color ?? SkFxColors.ink,
        ),
      );
    }
    _kick(vsync);
  }

  void puff(
    Offset at, {
    double size = 16,
    Color? color,
    double grow = 1.2,
    double life = 0.5,
    Offset drift = Offset.zero,
    TickerProvider? vsync,
  }) {
    effects.add(
      _FxParticle(
        pos: at,
        vel: drift,
        life: life,
        kind: 'puff',
        size: size,
        grow: grow,
        color: color ?? SkFxColors.shade.withValues(alpha: 0.55),
      ),
    );
    _kick(vsync);
  }

  void puffs(
    Offset at, {
    int n = 4,
    double size = 14,
    Color? color,
    double spread = 26,
    TickerProvider? vsync,
  }) {
    final rnd = math.Random();
    for (var i = 0; i < n; i++) {
      final a = -math.pi + rnd.nextDouble() * math.pi * 2;
      effects.add(
        _FxParticle(
          pos:
              at + Offset(math.cos(a), math.sin(a)) * spread * rnd.nextDouble(),
          vel: Offset(math.cos(a), math.sin(a)) * 26,
          life: 0.45 + rnd.nextDouble() * 0.3,
          kind: 'puff',
          size: size * (0.7 + rnd.nextDouble() * 0.8),
          grow: 1.4,
          color: color ?? SkFxColors.shade.withValues(alpha: 0.5),
        ),
      );
    }
    _kick(vsync);
  }

  /// Spiky impact burst: sparks + shards + a couple of smoke clouds.
  void burst(
    Offset at, {
    double size = 1,
    Color? color,
    TickerProvider? vsync,
  }) {
    final rnd = math.Random();
    final spikes = (10 + rnd.nextInt(4)) * size;
    for (var i = 0; i < spikes; i++) {
      final a = i / spikes * tau + rnd.nextDouble() * 0.4;
      final l = (26 + rnd.nextDouble() * 30) * size;
      effects.add(
        _FxParticle(
          pos: at,
          vel: Offset(math.cos(a), math.sin(a)) * l * 3,
          rot: a,
          life: 0.3 + rnd.nextDouble() * 0.14,
          kind: 'spark',
          size: l,
          color: color ?? SkFxColors.ink,
          stroke: 3,
        ),
      );
    }
    for (var i = 0; i < 5 * size; i++) {
      final a = rnd.nextDouble() * tau;
      effects.add(
        _FxParticle(
          pos: at,
          vel:
              Offset(math.cos(a), math.sin(a)) *
              (140 + rnd.nextDouble() * 190) *
              size,
          rot: a,
          vr: (rnd.nextDouble() - 0.5) * 18,
          gravity: 700,
          life: 0.55 + rnd.nextDouble() * 0.3,
          kind: 'shard',
          size: (3.5 + rnd.nextDouble() * 4.5) * size,
          color: i.isEven ? SkFxColors.shadeDeep : SkFxColors.accent,
        ),
      );
    }
    puffs(at, n: 4, size: 16 * size);
    _kick(vsync);
  }

  void shards(
    Offset at, {
    int n = 8,
    double speed = 260,
    Color? color,
    TickerProvider? vsync,
  }) {
    final rnd = math.Random();
    for (var i = 0; i < n; i++) {
      final a = rnd.nextDouble() * tau;
      effects.add(
        _FxParticle(
          pos: at,
          vel:
              Offset(math.cos(a), math.sin(a)) *
              speed *
              (0.5 + rnd.nextDouble()),
          rot: a,
          vr: (rnd.nextDouble() - 0.5) * 20,
          gravity: 760,
          life: 0.5 + rnd.nextDouble() * 0.35,
          kind: 'shard',
          size: 3 + rnd.nextDouble() * 5,
          color: color ?? (i.isEven ? SkFxColors.shadeDeep : SkFxColors.accent),
        ),
      );
    }
    _kick(vsync);
  }

  /// Fake-3D debris cubes (yutapon cubes).
  void cubes(
    Offset at, {
    int n = 6,
    double speed = 300,
    double size = 9,
    Color? color,
    TickerProvider? vsync,
  }) {
    final rnd = math.Random();
    for (var i = 0; i < n; i++) {
      final a = -math.pi * 0.15 - rnd.nextDouble() * math.pi * 0.7;
      effects.add(
        _FxParticle(
          pos: at,
          vel: Offset(
            math.cos(a) * speed * (0.6 + rnd.nextDouble() * 0.8),
            math.sin(a) * speed,
          ),
          rot: rnd.nextDouble() * tau,
          vr: (rnd.nextDouble() - 0.5) * 14,
          gravity: 900,
          life: 0.7 + rnd.nextDouble() * 0.4,
          kind: 'cube',
          size: size * (0.6 + rnd.nextDouble() * 0.9),
          color: color ?? (i.isEven ? SkFxColors.shade : SkFxColors.shadeDeep),
        ),
      );
    }
    _kick(vsync);
  }

  void ring(
    Offset at, {
    double size = 30,
    double grow = 2.2,
    Color? color,
    double stroke = 4,
    double life = 0.5,
    TickerProvider? vsync,
  }) {
    effects.add(
      _FxParticle(
        pos: at,
        vel: Offset.zero,
        life: life,
        kind: 'ring',
        size: size,
        grow: grow,
        stroke: stroke,
        color: color ?? SkFxColors.ink,
      ),
    );
    _kick(vsync);
  }

  void glints(
    Offset at, {
    int n = 5,
    double size = 9,
    Color? color,
    double spread = 40,
    TickerProvider? vsync,
  }) {
    final rnd = math.Random();
    for (var i = 0; i < n; i++) {
      final a = rnd.nextDouble() * tau;
      effects.add(
        _FxParticle(
          pos:
              at + Offset(math.cos(a), math.sin(a)) * spread * rnd.nextDouble(),
          vel: Offset(math.cos(a), math.sin(a)) * 40,
          rot: rnd.nextDouble() * tau,
          vr: (rnd.nextDouble() - 0.5) * 6,
          life: 0.4 + rnd.nextDouble() * 0.3,
          kind: 'glint',
          size: size * (0.5 + rnd.nextDouble()),
          color:
              color ?? (rnd.nextBool() ? SkFxColors.accent : SkFxColors.fill),
        ),
      );
    }
    _kick(vsync);
  }

  void droplets(
    Offset at, {
    int n = 8,
    double speed = 220,
    Color? color,
    TickerProvider? vsync,
  }) {
    final rnd = math.Random();
    for (var i = 0; i < n; i++) {
      final a = -math.pi * (0.15 + 0.7 * rnd.nextDouble());
      effects.add(
        _FxParticle(
          pos: at,
          vel: Offset(
            math.cos(a) * speed * 0.8 * (0.4 + rnd.nextDouble()),
            math.sin(a) * speed * (0.8 + rnd.nextDouble() * 0.6),
          ),
          gravity: 980,
          life: 0.55 + rnd.nextDouble() * 0.3,
          kind: 'drop',
          size: 3 + rnd.nextDouble() * 4,
          color: color ?? SkFxColors.shadeDeep,
        ),
      );
    }
    _kick(vsync);
  }

  /// A brushed katakana word pops at [at].
  void sfx(
    String word,
    Offset at, {
    double size = 96,
    bool hollow = false,
    bool dotted = false,
    Color? ink,
    Color? edge,
    TickerProvider? vsync,
  }) {
    if (!kKatakanaWords.containsKey(word)) return;
    add(
      FxWord(
        word: word,
        pos: at,
        size: size,
        hollow: hollow,
        dotted: dotted,
        ink: ink,
        edge: edge,
      ),
      vsync: vsync,
    );
  }

  void ribbon(
    Offset at, {
    double dir = -math.pi / 2,
    double len = 90,
    double curl = 1.2,
    Color? color,
    TickerProvider? vsync,
  }) {
    add(
      FxRibbon(
        origin: at,
        dir: dir,
        len: len,
        curl: curl,
        color: color ?? SkFxColors.shadeDeep,
      ),
      vsync: vsync,
    );
  }

  void smear(
    Offset from,
    Offset to, {
    double width = 26,
    Color? color,
    TickerProvider? vsync,
  }) {
    add(
      FxSmear(from, to, width: width, color: color ?? SkFxColors.shade),
      vsync: vsync,
    );
  }

  /// Star-nova: a big spiky flash with rings and glints.
  void nova(Offset at, {double size = 1.4, TickerProvider? vsync}) {
    burst(at, size: size);
    ring(
      at,
      size: 20,
      grow: 4.2,
      stroke: 5,
      color: SkFxColors.accent,
      life: 0.55,
    );
    ring(
      at,
      size: 12,
      grow: 3.2,
      stroke: 3.5,
      color: SkFxColors.ink,
      life: 0.6,
    );
    glints(at, n: 8, size: 12, spread: 60 * size);
  }

  /// Impact rays: short radial lines around a point.
  void impactRays(
    Offset at, {
    int n = 8,
    double inner = 30,
    double outer = 70,
    Color? color,
    TickerProvider? vsync,
  }) {
    final rnd = math.Random();
    for (var i = 0; i < n; i++) {
      final a = i / n * tau + rnd.nextDouble() * 0.3;
      final p0 = at + Offset(math.cos(a), math.sin(a)) * inner;
      final p1 =
          at +
          Offset(math.cos(a), math.sin(a)) *
              (inner + outer * (0.6 + rnd.nextDouble() * 0.5));
      effects.add(
        _FxParticle(
          pos: p0,
          vel: (p1 - p0) / 0.25,
          rot: a,
          life: 0.25 + rnd.nextDouble() * 0.12,
          kind: 'tick',
          size: (p1 - p0).distance,
          color: color ?? SkFxColors.ink,
          stroke: 3.2,
        ),
      );
    }
    _kick(vsync);
  }

  /// Smoke plume drifting up (ground slam / engines).
  void smokePlume(
    Offset at, {
    int n = 6,
    double size = 18,
    TickerProvider? vsync,
  }) {
    final rnd = math.Random();
    for (var i = 0; i < n; i++) {
      effects.add(
        _FxParticle(
          pos: at + Offset((rnd.nextDouble() - 0.5) * size * 2, 0),
          vel: Offset(
            (rnd.nextDouble() - 0.5) * 40,
            -40 - rnd.nextDouble() * 60,
          ),
          life: 0.7 + rnd.nextDouble() * 0.5,
          kind: 'puff',
          size: size * (0.6 + rnd.nextDouble() * 0.9),
          grow: 1.8,
          color: SkFxColors.shade.withValues(alpha: 0.5),
        ),
      );
    }
    _kick(vsync);
  }

  /// The word-id → jp label pairs for the SFX bar.
  static const sfxBarEntries = <(String, String, String)>[
    ('dogon', 'ドゴォン!!', 'solid'),
    ('bashi', 'バシッ!', 'solid'),
    ('supa', 'スパッ!', 'dotted'),
    ('bachi', 'バチッ!', 'solid'),
    ('shubaba', 'シュババ', 'solid'),
    ('kira', 'キラッ!', 'hollow'),
    ('shupa', 'シュパッ!', 'solid'),
    ('patapata', 'パタパタ', 'hollow'),
    ('pachin', 'パチン!', 'solid'),
    ('basha', 'バシャッ!', 'solid'),
    ('hyun', 'ヒュン!', 'solid'),
    ('kacha', 'カチャッ!', 'solid'),
    ('kasha', 'カシャッ!', 'solid'),
    ('basa', 'バサッ!', 'solid'),
    ('shun', 'シュンッ!', 'solid'),
    ('kyu', 'キュッ!', 'solid'),
    ('katakata', 'カタカタ', 'solid'),
    ('doon', 'ドーン!!', 'solid'),
    ('ka', 'カッ!', 'solid'),
    ('zudon', 'ズドン!', 'solid'),
    ('gigigi', 'ギギギ...', 'solid'),
    ('zubaan', 'ズバァン!!', 'solid'),
    ('shakin', 'シャキン!', 'solid'),
    ('kiraan', 'キラァン!!', 'solid'),
    ('hyururu', 'ヒュルル!', 'solid'),
    ('bon', 'ボンッ!!', 'solid'),
    ('shururu', 'シュルル!', 'solid'),
    ('fuwa', 'フワッ', 'solid'),
    ('gachan', 'ガチャン!!', 'solid'),
    ('byun', 'ビュン!', 'solid'),
    ('buon', 'ブォン!!', 'solid'),
    ('dododo', 'ドドド!!', 'solid'),
    ('don', 'ドン!', 'solid'),
    ('gogo', 'ゴゴゴゴ', 'solid'),
    ('kachi', 'カチッ', 'hollow'),
    ('pon', 'ポン', 'hollow'),
    ('shu', 'シュッ', 'solid'),
    ('zuza', 'ズザッ', 'dotted'),
  ];
}

/// Fallback ticker provider when the spawner has no widget context.
class _RootVsync extends TickerProvider {
  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}

const tau = math.pi * 2;

/// The spring position clamped to 0..1 — safe for heightFactor, opacity and
/// scale, which all misbehave (or assert) when an underdamped spring
/// overshoots past its 0 target.
extension SpringUnit on Spring {
  double get x01 => math.min(1.0, math.max(0.0, x));
}
