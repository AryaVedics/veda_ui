// The same heads seen from behind, for friends who are looking at something
// further away: ears, manes and crests, and no faces.
part of 'forest_animals.dart';

/// Draws the back of a head where [paintAnimalHead] would draw its face. The
/// long-necked birds and Thalassa are drawn with their bodies instead.
void paintAnimalHeadBack(
  Canvas canvas,
  ForestAnimal animal,
  Offset centre,
  double radius, {
  bool special = false,
}) {
  canvas.save();
  canvas.translate(centre.dx, centre.dy);
  canvas.scale(radius);
  void ears(double x, double y, double r, Color c, [Color? spot]) {
    for (final s in [-1.0, 1.0]) {
      _disc(canvas, Offset(s * x, y), r, c);
      if (spot != null) _disc(canvas, Offset(s * x, y), r * 0.5, spot);
    }
  }

  void both(List<Offset> right, Color c) {
    for (final s in [-1.0, 1.0]) {
      canvas.drawPath(
        _smoothShape([for (final p in right) Offset(s * p.dx, p.dy)]),
        _fill(c),
      );
    }
  }

  void tufts(int n, double w, double h, Color a, Color b, [double r = 0.8]) {
    for (var i = 0; i < n; i++) {
      final t = i * 2 * math.pi / n;
      _oval(
        canvas,
        Offset(math.cos(t) * r, math.sin(t) * r * h - 0.04),
        w,
        w * 0.62,
        i.isEven ? a : b,
        tilt: t + math.pi / 2,
      );
    }
  }

  // short strokes of fur or feather lying down the back of the head
  void strokes(Color c, List<(double, double)> at, [double len = 0.2]) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 0.035
      ..color = c;
    for (final (x, y) in at) {
      canvas.drawLine(Offset(x, y), Offset(x * 1.08, y + len), p);
    }
  }

  const fur = [
    (-0.4, -0.3), (0.4, -0.3), (0.0, -0.42), (-0.2, 0.06), (0.2, 0.06), //
    (-0.55, 0.1), (0.55, 0.1),
  ];
  switch (animal) {
    case ForestAnimal.tiger:
      ears(0.62, -0.62, 0.26, _ink, Colors.white);
      _oval(canvas, Offset.zero, 1.7, 1.5, const Color(0xFFF0A24A));
      final stripe = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 0.075
        ..color = _ink;
      for (final (y, w) in [
        (-0.48, 0.3),
        (-0.2, 0.42),
        (0.1, 0.44),
        (0.4, 0.34),
      ]) {
        for (final s in [-1.0, 1.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(s * 0.1, y)
              ..quadraticBezierTo(s * w * 0.6, y - 0.02, s * w, y + 0.09),
            stripe,
          );
          canvas.drawLine(
            Offset(s * 0.8, y * 0.7),
            Offset(s * 0.62, y * 0.7 + 0.03),
            stripe,
          );
        }
      }
    case ForestAnimal.elephant:
      ears(0.82, -0.05, 0.5, const Color(0xFF8E9BAA));
      _oval(canvas, Offset.zero, 1.4, 1.5, const Color(0xFF9DAAB8));
      _oval(
        canvas,
        const Offset(-0.24, -0.4),
        0.5,
        0.36,
        const Color(0x22FFFFFF),
      );
      _oval(
        canvas,
        const Offset(0.24, -0.4),
        0.5,
        0.36,
        const Color(0x22FFFFFF),
      );
    case ForestAnimal.panda:
      const black = Color(0xFF2F2F33), white = Color(0xFFFBF7EF);
      if (special) {
        ears(0.78, -0.55, 0.27, black);
        _oval(canvas, Offset.zero, 2.0, 1.5, white);
        // the flower is on the other side from here
        for (var i = 0; i < 5; i++) {
          final a = i * 2 * math.pi / 5;
          _disc(
            canvas,
            const Offset(0.7, -0.62) + Offset(math.cos(a), math.sin(a)) * 0.1,
            0.1,
            const Color(0xFFE2735B),
          );
        }
        _disc(canvas, const Offset(0.7, -0.62), 0.06, const Color(0xFFE5A53A));
      } else {
        ears(0.72, -0.62, 0.3, black);
        _oval(canvas, const Offset(0, 0.05), 1.9, 1.62, white);
      }
      strokes(const Color(0xFFE3DCCF), fur);
    case ForestAnimal.lion:
      const mane = Color(0xFFB7692E), light = Color(0xFFD08A45);
      for (var i = 0; i < 14; i++) {
        final a = i * 2 * math.pi / 14;
        _disc(
          canvas,
          Offset(math.cos(a), math.sin(a)) * 0.78,
          0.32,
          i.isEven ? mane : light,
        );
      }
      _disc(canvas, Offset.zero, 0.86, mane);
      for (final (n, r, size) in [(9, 0.5, 0.27), (5, 0.2, 0.25)]) {
        for (var i = 0; i < n; i++) {
          final a = i * 2 * math.pi / n + 0.3;
          _disc(
            canvas,
            Offset(math.cos(a), math.sin(a)) * r,
            size,
            i.isEven ? light : mane,
          );
        }
      }
    case ForestAnimal.bear:
      ears(0.6, -0.62, 0.27, const Color(0xFF7D5336));
      _oval(canvas, Offset.zero, 1.7, 1.55, const Color(0xFF9A6A47));
      strokes(const Color(0xFF7D5336), fur);
      for (var i = 0; i < 5; i++) {
        final a = i * 2 * math.pi / 5 - math.pi / 2;
        _disc(
          canvas,
          const Offset(-0.5, -0.55) + Offset(math.cos(a), math.sin(a)) * 0.085,
          0.07,
          const Color(0xFFFFFBF0),
        );
      }
      _disc(canvas, const Offset(-0.5, -0.55), 0.04, const Color(0xFFF2C14E));
    case ForestAnimal.monkey:
      ears(0.86, -0.02, 0.3, const Color(0xFF6B4329));
      _oval(canvas, const Offset(0, -0.04), 1.6, 1.5, const Color(0xFF7D5236));
    case ForestAnimal.peacock:
      final stem = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.03
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF14506A);
      for (final deg in [-112.0, -90.0, -68.0]) {
        final a = deg * math.pi / 180;
        final tip =
            Offset(math.cos(a), math.sin(a)) * 0.6 + const Offset(0, -0.2);
        canvas.drawLine(const Offset(0, -0.2), tip, stem);
        _disc(canvas, tip, 0.075, const Color(0xFF9BE8F7));
      }
      _oval(canvas, const Offset(0, 0.8), 0.72, 0.9, const Color(0xFF2873B3));
      _oval(canvas, const Offset(0, 0.18), 1.0, 1.04, const Color(0xFF2F80C8));
    case ForestAnimal.hippo:
      ears(0.55, -0.62, 0.2, const Color(0xFF7C86AA));
      _oval(canvas, const Offset(0, -0.02), 1.7, 1.56, const Color(0xFF9AA3C4));
      _oval(canvas, const Offset(0, 0.6), 0.9, 0.05, const Color(0xFF7C86AA));
    case ForestAnimal.owl:
      const plum = Color(0xFF6C4F73);
      for (final sd in [-1.0, 1.0]) {
        final tuft = Path()
          ..moveTo(sd * 0.3, -0.7)
          ..lineTo(sd * 0.85, -1.15)
          ..lineTo(sd * 0.95, -0.4)
          ..close();
        canvas.drawPath(tuft, _fill(plum));
        canvas.drawPath(
          tuft,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.12
            ..strokeJoin = StrokeJoin.round
            ..color = plum,
        );
      }
      _oval(canvas, Offset.zero, 2.1, 2.0, plum);
      final feather = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.035
        ..color = const Color(0xFF8E7196);
      for (final (y, xs) in const [
        (-0.5, [-0.3, 0.0, 0.3]),
        (-0.18, [-0.6, -0.2, 0.2, 0.6]),
        (0.14, [-0.75, -0.38, 0.0, 0.38, 0.75]),
        (0.46, [-0.6, -0.2, 0.2, 0.6]),
      ]) {
        for (final x in xs) {
          canvas.drawArc(
            Rect.fromCenter(center: Offset(x, y), width: 0.3, height: 0.24),
            0.2,
            2.7,
            false,
            feather,
          );
        }
      }
    case ForestAnimal.fox:
      both(const [
        Offset(0.25, -0.7),
        Offset(0.95, -1.2),
        Offset(1.1, -0.25),
        Offset(0.6, -0.2),
      ], const Color(0xFF4B3A33));
      canvas.drawPath(
        _smoothShape(const [
          Offset(0, -0.85),
          Offset(0.8, -0.5),
          Offset(1.12, 0.28),
          Offset(0.5, 0.78),
          Offset(0, 0.86),
          Offset(-0.5, 0.78),
          Offset(-1.12, 0.28),
          Offset(-0.8, -0.5),
        ]),
        _fill(const Color(0xFFEE8A3C)),
      );
      strokes(const Color(0xFFCC6F28), fur);
    case ForestAnimal.redPanda:
      ears(0.66, -0.62, 0.3, const Color(0xFFFFF4EA));
      ears(0.66, -0.6, 0.22, const Color(0xFF8E3A20));
      _oval(canvas, Offset.zero, 1.78, 1.56, const Color(0xFFC2532F));
      strokes(const Color(0xFF9A3D20), fur);
    case ForestAnimal.polarBear:
      ears(0.62, -0.62, 0.27, const Color(0xFFDCE6F2));
      _oval(canvas, Offset.zero, 1.74, 1.56, const Color(0xFFF6F8FC));
      strokes(const Color(0xFFCBD8E8), fur);
    case ForestAnimal.llama:
      const wool = Color(0xFFEAD9BE);
      for (final sd in [-1.0, 1.0]) {
        _oval(
          canvas,
          Offset(sd * 0.5, -0.78),
          0.34,
          0.78,
          const Color(0xFFDCC8A6),
          tilt: sd * 0.22,
        );
        for (final (dy, r, c) in const [
          (0.0, 0.075, Color(0xFFE5586B)),
          (0.13, 0.065, Color(0xFFF2B63A)),
          (0.25, 0.055, Color(0xFF3FA79B)),
        ]) {
          _disc(canvas, Offset(sd * 0.76, -0.38 + dy), r, c);
        }
      }
      _oval(canvas, const Offset(0, -0.02), 1.5, 1.55, wool);
      for (final (x, y) in const [
        (-0.16, -0.72), (0.16, -0.72), (0.0, -0.74), (-0.38, -0.4), //
        (0.38, -0.4), (0.0, -0.36), (-0.5, 0.0), (-0.18, 0.02), //
        (0.18, 0.02), (0.5, 0.0), (-0.36, 0.38), (0.0, 0.4), (0.36, 0.38),
      ]) {
        _disc(canvas, Offset(x, y), 0.17, const Color(0xFFD8C39F));
        _disc(canvas, Offset(x, y - 0.025), 0.16, const Color(0xFFF0E2CA));
      }
    case ForestAnimal.koala:
      ears(0.82, -0.5, 0.42, const Color(0xFFD3D1CE));
      ears(0.8, -0.48, 0.34, const Color(0xFF8C9198));
      _oval(canvas, const Offset(0, 0.02), 1.6, 1.5, const Color(0xFF9EA3AA));
      strokes(const Color(0xFF80858D), fur);
    case ForestAnimal.orangutan:
      const coat = Color(0xFFC9682D), dark = Color(0xFFA94F1E);
      tufts(18, 0.5, 0.93, coat, dark, 0.84);
      _oval(canvas, const Offset(0, -0.04), 1.78, 1.62, coat);
      for (final dx in [-0.3, 0.0, 0.3]) {
        _oval(
          canvas,
          Offset(dx, -0.84 - (dx == 0 ? 0.06 : 0)),
          0.42,
          0.5,
          const Color(0xFFE08A45),
          tilt: dx * 0.8,
        );
      }
      strokes(dark, fur, 0.3);
    case ForestAnimal.horse:
      const coat = Color(0xFFE2B462);
      both(const [
        Offset(0.26, -0.66),
        Offset(0.46, -1.3),
        Offset(0.74, -0.66),
        Offset(0.5, -0.46),
      ], const Color(0xFFD2A24F));
      _longSkull(canvas, coat);
      // the mane, all the way down
      for (var j = 5; j >= 0; j--) {
        for (final s in [-1.0, 1.0]) {
          _oval(
            canvas,
            Offset(s * (0.14 + 0.03 * j), -0.78 + 0.34 * j),
            0.36,
            0.66,
            (j + (s > 0 ? 1 : 0)).isEven
                ? const Color(0xFFFFF0D2)
                : const Color(0xFFF0D8A6),
            tilt: s * -0.24,
          );
        }
      }
    case ForestAnimal.gorilla:
      const coat = Color(0xFF3F3F49);
      ears(0.9, 0.04, 0.17, const Color(0xFF55555F));
      _oval(canvas, const Offset(0, -0.04), 1.8, 1.66, coat);
      _oval(canvas, const Offset(0, -0.62), 1.14, 0.84, coat);
      _oval(canvas, const Offset(0, -0.7), 0.7, 0.36, const Color(0x99A6ACBB));
      strokes(const Color(0xFF5E5E6B), fur);
    case ForestAnimal.kiwi:
      const feather = Color(0xFF8C6B44), dark = Color(0xFF6C5032);
      tufts(16, 0.44, 0.93, feather, dark);
      _oval(canvas, const Offset(0, -0.04), 1.72, 1.6, feather);
      strokes(dark, fur, 0.24);
    case ForestAnimal.capybara:
      ears(0.62, -0.6, 0.18, const Color(0xFF8A6340));
      _oval(canvas, Offset.zero, 1.86, 1.52, const Color(0xFFA67B50));
      strokes(const Color(0xFF8A6340), fur);
      const fruit = Offset(0, -0.84);
      _disc(canvas, fruit, 0.22, const Color(0xFFF2A238));
      _oval(
        canvas,
        fruit + const Offset(-0.1, -0.22),
        0.16,
        0.08,
        const Color(0xFF7DB07E),
        tilt: 0.5,
      );
    case ForestAnimal.camel:
      const coat = Color(0xFF8E6B46), dark = Color(0xFF6D4F33);
      tufts(20, 0.5, 1.15, coat, dark, 0.78);
      ears(0.56, -0.72, 0.17, dark);
      _oval(canvas, Offset.zero, 1.56, 1.9, coat);
      for (final dx in [-0.3, -0.15, 0.0, 0.15, 0.3]) {
        _oval(
          canvas,
          Offset(dx, -0.84 + dx.abs() * 0.3),
          0.34,
          0.56,
          dx.abs() > 0.2 ? coat : const Color(0xFFB48B5C),
          tilt: dx * 0.9,
        );
      }
      strokes(dark, fur, 0.26);
    case ForestAnimal.penguin:
      _oval(
        canvas,
        const Offset(0, -0.02),
        1.72,
        1.64,
        const Color(0xFF2B2E3A),
      );
      for (final sd in [-1.0, 1.0]) {
        _oval(
          canvas,
          Offset(sd * 0.82, 0.1),
          0.1,
          0.3,
          const Color(0xFFF7CC5E),
          tilt: sd * 0.16,
        );
      }
      _oval(
        canvas,
        const Offset(-0.2, -0.42),
        0.7,
        0.3,
        const Color(0x18FFFFFF),
        tilt: -0.3,
      );
    case ForestAnimal.falcon:
      const slate = Color(0xFF627086), dark = Color(0xFF465266);
      tufts(16, 0.44, 0.93, slate, dark);
      _oval(canvas, const Offset(0, -0.04), 1.72, 1.62, slate);
      _oval(canvas, const Offset(0, -0.36), 1.4, 0.84, dark);
      strokes(dark, const [
        (-0.4, 0.2),
        (0.4, 0.2),
        (0.0, 0.24),
        (-0.6, 0.0),
        (0.6, 0.0),
      ]);
    case ForestAnimal.onager:
      both(const [
        Offset(0.2, -0.62),
        Offset(0.4, -1.42),
        Offset(0.78, -0.7),
        Offset(0.5, -0.44),
      ], const Color(0xFFBB8D5C));
      for (final sd in [-1.0, 1.0]) {
        _oval(
          canvas,
          Offset(sd * 0.42, -1.3),
          0.2,
          0.22,
          const Color(0xFF6E4E34),
          tilt: sd * 0.3,
        );
      }
      _longSkull(canvas, const Color(0xFFCFA070));
      for (var j = 0; j < 8; j++) {
        _oval(
          canvas,
          Offset(0, -0.86 + 0.24 * j),
          0.28,
          0.36,
          Color(j.isEven ? 0xFF6E4E34 : 0xFF7F5C3F),
        );
      }
    case ForestAnimal.jaguar:
      const spot = Color(0xFF4A3322);
      ears(0.66, -0.64, 0.27, spot, const Color(0xFFFFF1D6));
      _oval(canvas, Offset.zero, 1.8, 1.56, const Color(0xFFE8B24E));
      for (final (x, y) in const [
        (0.0, -0.52), (-0.34, -0.42), (0.34, -0.42), (-0.62, -0.14), //
        (0.62, -0.14), (-0.2, -0.12), (0.2, -0.12), (-0.44, 0.2), //
        (0.44, 0.2), (0.0, 0.2), (-0.24, 0.5), (0.24, 0.5),
      ]) {
        canvas.drawCircle(
          Offset(x, y),
          0.1,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.05
            ..color = spot,
        );
        _disc(canvas, Offset(x, y), 0.028, spot);
      }
    case ForestAnimal.bison:
      const mane = Color(0xFF5B3E2A), dark = Color(0xFF3F2B1E);
      both(const [
        Offset(0.6, -0.36),
        Offset(0.96, -0.42),
        Offset(1.02, -0.84),
        Offset(0.9, -0.76),
        Offset(0.78, -0.52),
      ], const Color(0xFFEADBB5));
      tufts(22, 0.5, 1.1, mane, dark, 0.74);
      _oval(canvas, const Offset(0, -0.08), 1.5, 1.66, mane);
      for (final (x, y) in const [
        (-0.34, -0.6), (0.0, -0.7), (0.34, -0.6), (-0.48, -0.16), //
        (0.48, -0.16), (0.0, -0.2), (-0.3, 0.3), (0.3, 0.3), (0.0, 0.46),
      ]) {
        _oval(
          canvas,
          Offset(x, y),
          0.4,
          0.52,
          const Color(0xFF6B4932),
          tilt: x * 0.6,
        );
      }
    case ForestAnimal.wolf:
      const cap = Color(0xFF5C646B);
      both(const [
        Offset(0.2, -0.7),
        Offset(0.52, -1.48),
        Offset(0.92, -0.62),
        Offset(0.6, -0.4),
      ], const Color(0xFF4C545B));
      both(const [
        Offset(0.4, -0.2),
        Offset(1.12, 0.1),
        Offset(0.8, 0.24),
        Offset(1.08, 0.5),
        Offset(0.72, 0.56),
        Offset(0.84, 0.86),
        Offset(0.3, 0.7),
      ], const Color(0xFFCFCBC2));
      canvas.drawPath(
        _smoothShape(const [
          Offset(0, -0.92),
          Offset(0.64, -0.7),
          Offset(0.84, -0.05),
          Offset(0.66, 0.6),
          Offset(0, 0.86),
          Offset(-0.66, 0.6),
          Offset(-0.84, -0.05),
          Offset(-0.64, -0.7),
        ]),
        _fill(cap),
      );
      strokes(const Color(0xFF8B949B), fur, 0.24);
    case ForestAnimal.crane ||
        ForestAnimal.stork ||
        ForestAnimal.monal ||
        ForestAnimal.dolphin:
      break;
  }
  canvas.restore();
}

/// The back of a horse's long head, broad between the ears.
void _longSkull(Canvas canvas, Color c) => canvas.drawPath(
  _smoothShape(const [
    Offset(0, -0.88),
    Offset(0.6, -0.66),
    Offset(0.74, -0.02),
    Offset(0.62, 0.6),
    Offset(0.4, 0.94),
    Offset(0, 1.0),
    Offset(-0.4, 0.94),
    Offset(-0.62, 0.6),
    Offset(-0.74, -0.02),
    Offset(-0.6, -0.66),
  ]),
  _fill(c),
);
