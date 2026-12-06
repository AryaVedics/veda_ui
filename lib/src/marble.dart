// White marble shot through with gold, drawn in code (see AppColors.marble).
//
// A few wide "rivers" of gold foil cross the page on a diagonal: each is a
// braid of strands that swell, thin and drift apart and together, with slivers
// of white left between them, flecks of light and dark in the foil, and fine
// hairlines that wander off and fade. Behind them lie faint smoky streaks and
// cloud in a cool grey. Most of the page stays clean white.
//
// Drawn once, with fixed seeds, so it never moves.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_colors.dart';

class MarblePainter extends CustomPainter {
  const MarblePainter(this.colors);

  final AppColors colors;

  /// A river: four control points (as fractions of the page), the width of its
  /// foil at the broadest (in 360-wide units), how many strands make it up and
  /// how many hairlines leave it.
  static const _rivers = <_River>[
    // the great river, in from the lower right and out along the bottom
    _River(
      Offset(1.12, 0.97),
      Offset(0.94, 0.88),
      Offset(0.84, 0.78),
      Offset(0.60, 0.70),
      22,
      5,
      12,
    ),
    // a second, in from the lower left
    _River(
      Offset(-0.12, 0.84),
      Offset(0.06, 0.82),
      Offset(0.16, 0.90),
      Offset(0.34, 1.06),
      12,
      3,
      9,
    ),
    // a thread along the top, behind the clock and the signal
    _River(
      Offset(-0.10, 0.00),
      Offset(0.25, 0.015),
      Offset(0.55, -0.005),
      Offset(0.95, 0.07),
      4,
      2,
      8,
    ),
    // down the right edge
    _River(
      Offset(1.08, 0.12),
      Offset(1.00, 0.20),
      Offset(1.01, 0.32),
      Offset(0.92, 0.46),
      10,
      3,
      8,
    ),
    // down the left edge
    _River(
      Offset(-0.12, 0.36),
      Offset(0.00, 0.46),
      Offset(0.06, 0.58),
      Offset(-0.04, 0.72),
      7,
      2,
      7,
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 360;
    final page = Offset.zero & size;
    canvas.drawRect(
      page,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.4),
          radius: 1.3,
          colors: [colors.canvas, colors.canvas, colors.canvasDeep],
          stops: const [0, 0.5, 1],
        ).createShader(page),
    );

    final rnd = math.Random(21);
    _clouds(canvas, size, k, rnd);
    final lines = [
      for (final river in _rivers) _centreline(river, size, k, rnd),
    ];
    for (final line in lines) {
      _smoke(canvas, line, k);
    }
    for (final (i, line) in lines.indexed) {
      _hairlines(canvas, line, _rivers[i].hairlines, k, rnd);
    }
    for (final (i, line) in lines.indexed) {
      _foil(canvas, line, _rivers[i], k, rnd);
    }
  }

  /// Faint cool clouds, soft with no edge, and a few paler patches.
  void _clouds(Canvas canvas, Size size, double k, math.Random rnd) {
    for (var i = 0; i < 22; i++) {
      final at = Offset(
        rnd.nextDouble() * size.width,
        rnd.nextDouble() * size.height,
      );
      final radius = (50 + rnd.nextDouble() * 110) * k;
      final grey = rnd.nextInt(3) != 0;
      final tone = grey ? const Color(0xFFC9C7C0) : Colors.white;
      final alpha = grey ? 0.10 + rnd.nextDouble() * 0.12 : 0.6;
      final blot = Rect.fromCircle(center: at, radius: radius);
      canvas.drawOval(
        blot,
        Paint()
          ..shader = RadialGradient(
            colors: [
              tone.withValues(alpha: alpha),
              tone.withValues(alpha: 0),
            ],
          ).createShader(blot),
      );
    }
  }

  /// The points of a river's spine: a smooth curve with a slow wobble.
  List<_P> _centreline(_River r, Size size, double k, math.Random rnd) {
    Offset at(Offset f) => Offset(f.dx * size.width, f.dy * size.height);
    final p0 = at(r.a), p1 = at(r.b), p2 = at(r.c), p3 = at(r.d);
    const n = 150;
    final f1 = 1.5 + rnd.nextDouble() * 1.5, f2 = 3 + rnd.nextDouble() * 3;
    final ph1 = rnd.nextDouble() * 6.28, ph2 = rnd.nextDouble() * 6.28;
    final raw = <Offset>[];
    for (var i = 0; i <= n; i++) {
      final u = i / n, v = 1 - u;
      raw.add(
        p0 * (v * v * v) +
            p1 * (3 * v * v * u) +
            p2 * (3 * v * u * u) +
            p3 * (u * u * u),
      );
    }
    final out = <_P>[];
    for (var i = 0; i <= n; i++) {
      final a = raw[math.max(0, i - 1)], b = raw[math.min(n, i + 1)];
      final d = b - a;
      final len = d.distance == 0 ? 1.0 : d.distance;
      final normal = Offset(-d.dy / len, d.dx / len);
      final u = i / n;
      final wobble =
          (math.sin(u * 6.28 * f1 + ph1) * 7 +
              math.sin(u * 6.28 * f2 + ph2) * 3) *
          k;
      out.add(_P(raw[i] + normal * wobble, normal, u));
    }
    return out;
  }

  /// A wide soft streak of cool grey along the river, like smoke in the stone.
  void _smoke(Canvas canvas, List<_P> line, double k) {
    final path = Path()..moveTo(line.first.at.dx, line.first.at.dy);
    for (final p in line.skip(1)) {
      path.lineTo(p.at.dx, p.at.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 46 * k
        ..color = const Color(0xFFA9A59A).withValues(alpha: 0.10)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 16 * k),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 14 * k
        ..color = const Color(0xFF9E9A8E).withValues(alpha: 0.08)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 * k),
    );
  }

  /// How wide a strand is along its length: thin at both ends, swelling and
  /// pinching in between.
  double _envelope(double u, double a, double b) {
    final ends = math.pow(math.sin(math.pi * u), 0.6).toDouble();
    return ends * (0.62 + 0.38 * math.sin(u * 6.28 * a + b));
  }

  /// Fine wandering lines that leave the river and fade out.
  void _hairlines(
    Canvas canvas,
    List<_P> line,
    int count,
    double k,
    math.Random rnd,
  ) {
    final hair = Color.lerp(colors.accent, const Color(0xFF6B4E14), 0.25)!;
    for (var h = 0; h < count; h++) {
      final side = rnd.nextBool() ? 1.0 : -1.0;
      final reach = (10 + rnd.nextDouble() * 44) * k * side;
      final from = 0.04 + rnd.nextDouble() * 0.4;
      final to = math.min(1.0, from + 0.25 + rnd.nextDouble() * 0.5);
      final width = (0.55 + rnd.nextDouble() * 0.7) * k;
      final f = 2 + rnd.nextDouble() * 4, ph = rnd.nextDouble() * 6.28;
      Offset? prev;
      for (final p in line) {
        if (p.u < from || p.u > to) continue;
        final t = (p.u - from) / (to - from);
        // drift out from the river, wobbling, and come back a little
        final drift =
            reach * math.sin(math.pi * t * 0.9) +
            math.sin(t * 6.28 * f + ph) * 3.2 * k;
        final at = p.at + p.normal * drift;
        if (prev != null) {
          final fade = math.sin(math.pi * t);
          canvas.drawLine(
            prev,
            at,
            Paint()
              ..strokeCap = StrokeCap.round
              ..strokeWidth = width
              ..color = hair.withValues(alpha: 0.85 * fade),
          );
        }
        prev = at;
      }
    }
  }

  /// The gold itself: a braid of strands, bronze at the edge, gold within and
  /// a glint of champagne along one side, flecked.
  void _foil(
    Canvas canvas,
    List<_P> line,
    _River river,
    double k,
    math.Random rnd,
  ) {
    final bronze = Color.lerp(colors.accent, const Color(0xFF5A3F0C), 0.5)!;
    final gold = colors.accent;
    final champagne = Color.lerp(colors.accent, Colors.white, 0.6)!;
    final spread = river.width * 0.55 * k;
    for (var s = 0; s < river.strands; s++) {
      // each strand drifts across the river and back, out of step with the rest
      final home =
          (s - (river.strands - 1) / 2) / math.max(1, river.strands - 1);
      final cross = 0.7 + rnd.nextDouble() * 1.8;
      final ph = rnd.nextDouble() * 6.28;
      final wa = 2 + rnd.nextDouble() * 4, wb = rnd.nextDouble() * 6.28;
      final base = river.width * (0.16 + rnd.nextDouble() * 0.2) * k;

      final left = <Offset>[], right = <Offset>[], glint = <Offset>[];
      for (final p in line) {
        final offset =
            spread * (home * 1.2 + 0.55 * math.sin(p.u * 6.28 * cross + ph));
        final w = math.max(0.35 * k, base * _envelope(p.u, wa, wb));
        final c = p.at + p.normal * offset;
        left.add(c + p.normal * (w / 2));
        right.add(c - p.normal * (w / 2));
        glint.add(c + p.normal * (w * 0.18));
      }
      Path ribbon() {
        final path = Path()..moveTo(left.first.dx, left.first.dy);
        for (final p in left) {
          path.lineTo(p.dx, p.dy);
        }
        for (final p in right.reversed) {
          path.lineTo(p.dx, p.dy);
        }
        return path..close();
      }

      final body = ribbon();
      canvas.drawPath(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 1.1 * k
          ..color = bronze.withValues(alpha: 0.9),
      );
      canvas.drawPath(body, Paint()..color = gold);
      // champagne along the lit side
      final path = Path()..moveTo(glint.first.dx, glint.first.dy);
      for (final p in glint) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = base * 0.28
          ..color = champagne.withValues(alpha: 0.65),
      );
      // flecks of dark and light in the foil
      for (var i = 0; i < left.length; i += 1) {
        final w = (left[i] - right[i]).distance;
        if (w < 2.2 * k) continue;
        for (var d = 0; d < 2; d++) {
          if (rnd.nextDouble() > 0.55) continue;
          final spot = Offset.lerp(left[i], right[i], rnd.nextDouble())!;
          canvas.drawCircle(
            spot,
            (0.35 + rnd.nextDouble() * 0.55) * k,
            Paint()
              ..color = (rnd.nextBool() ? champagne : bronze).withValues(
                alpha: 0.5 + rnd.nextDouble() * 0.4,
              ),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(MarblePainter old) => old.colors != colors;
}

class _River {
  const _River(
    this.a,
    this.b,
    this.c,
    this.d,
    this.width,
    this.strands,
    this.hairlines,
  );

  final Offset a, b, c, d;
  final double width;
  final int strands;
  final int hairlines;
}

/// A point on a river's spine, its unit normal and how far along it is.
class _P {
  const _P(this.at, this.normal, this.u);

  final Offset at;
  final Offset normal;
  final double u;
}
