// What the friends might be when they grow up, and the hats that go with it.
part of 'forest_bodies.dart';

/// White coats, a postie's blue and a space suit, over the fur.
_Coat _suited(ForestAnimal animal, _Coat coat) {
  final (cloth, shade, edge) = switch (_outfit) {
    ForestOutfit.doctor || ForestOutfit.chef => (
      const Color(0xFFFCFDFE),
      const Color(0xFFEFF4F8),
      const Color(0xFFA9BACA),
    ),
    ForestOutfit.astronaut => (
      const Color(0xFFF1F4F8),
      const Color(0xFFDCE4EC),
      const Color(0xFF8FA0B4),
    ),
    ForestOutfit.postie => (
      const Color(0xFF3F6FA8),
      const Color(0xFF4F82BE),
      const Color(0xFF274A74),
    ),
    _ => (null, null, null),
  };
  if (cloth == null || _small) return coat;
  _Coat dressed() => coat.like(
    torso: cloth,
    belly: shade,
    limb: cloth,
    edge: edge,
    marks: _Marks.none,
    fluff: cloth,
    shines: false,
  );
  return _front ? dressed() : _suits[(animal, _outfit, _parent)] ??= dressed();
}

final _suits = <(ForestAnimal, ForestOutfit, ForestParent?), _Coat>{};

/// Hats in the frame of [_onHead], the brow at the origin; false for none.
bool _moreHats(Canvas c, ForestAnimal animal) {
  switch (_outfit) {
    case ForestOutfit.graduate:
      const cloth = Color(0xFF39455F);
      _shape(
        c,
        Path()
          ..moveTo(-0.44, 0.08)
          ..lineTo(-0.4, -0.26)
          ..lineTo(0.4, -0.26)
          ..lineTo(0.44, 0.08)
          ..quadraticBezierTo(0, -0.08, -0.44, 0.08)
          ..close(),
        cloth,
      );
      _shape(
        c,
        Path()
          ..moveTo(0, -0.58)
          ..lineTo(0.86, -0.32)
          ..lineTo(0, -0.08)
          ..lineTo(-0.86, -0.32)
          ..close(),
        const Color(0xFF4A587A),
      );
      c.drawPath(
        Path()
          ..moveTo(0, -0.33)
          ..quadraticBezierTo(0.5, -0.34, 0.68, -0.22)
          ..lineTo(0.7, 0.08),
        _stroke(const Color(0xFFF4C542), 0.045),
      );
      c.drawLine(
        const Offset(0.7, 0.08),
        const Offset(0.7, 0.24),
        _stroke(const Color(0xFFF4C542), 0.11),
      );
      c.drawCircle(
        const Offset(0, -0.33),
        0.05,
        _fill(const Color(0xFFF4C542)),
      );
    case ForestOutfit.wedding:
      if (_parent == ForestParent.dad) {
        // a turban with a plume
        const red = Color(0xFFC8324A), light = Color(0xFFE0566A);
        c.save();
        c.translate(0.14, -0.56);
        c.rotate(0.25);
        _shape(
          c,
          Path()
            ..moveTo(0, 0.1)
            ..cubicTo(-0.2, -0.16, -0.12, -0.4, 0.04, -0.5)
            ..cubicTo(0.18, -0.36, 0.2, -0.12, 0, 0.1)
            ..close(),
          const Color(0xFFFFE9A8),
          line: 0.03,
        );
        c.restore();
        _shape(
          c,
          Path()
            ..moveTo(-0.56, 0.08)
            ..cubicTo(-0.74, -0.46, -0.3, -0.72, 0, -0.68)
            ..cubicTo(0.3, -0.72, 0.74, -0.46, 0.56, 0.08)
            ..quadraticBezierTo(0, -0.12, -0.56, 0.08)
            ..close(),
          red,
        );
        for (final (from, bend, to) in const [
          (Offset(-0.56, -0.02), Offset(-0.1, -0.24), Offset(0.24, -0.62)),
          (Offset(-0.6, -0.26), Offset(-0.24, -0.4), Offset(0.0, -0.64)),
          (Offset(-0.3, -0.02), Offset(0.24, -0.16), Offset(0.52, -0.46)),
          (Offset(0.1, -0.02), Offset(0.4, -0.08), Offset(0.6, -0.2)),
        ]) {
          c.drawPath(
            Path()
              ..moveTo(from.dx, from.dy)
              ..quadraticBezierTo(bend.dx, bend.dy, to.dx, to.dy),
            _stroke(light, 0.055),
          );
        }
        c.drawCircle(
          const Offset(0.1, -0.34),
          0.1,
          _fill(const Color(0xFFB98A1E)),
        );
        c.drawCircle(
          const Offset(0.1, -0.34),
          0.08,
          _fill(const Color(0xFFF6D36B)),
        );
        c.drawCircle(
          const Offset(0.1, -0.34),
          0.035,
          _fill(const Color(0xFF3FA08A)),
        );
      } else {
        // a veil edged in gold, falling behind, and a gold drop on the brow
        const veil = Color(0xFFD9435E);
        _shape(
          c,
          Path()
            ..moveTo(-0.66, 0.34)
            ..cubicTo(-0.78, -0.36, -0.3, -0.5, 0, -0.48)
            ..cubicTo(0.3, -0.5, 0.78, -0.36, 0.66, 0.34)
            ..cubicTo(0.5, -0.04, 0.24, -0.12, 0, -0.12)
            ..cubicTo(-0.24, -0.12, -0.5, -0.04, -0.66, 0.34)
            ..close(),
          veil,
        );
        c.drawPath(
          Path()
            ..moveTo(-0.62, 0.26)
            ..cubicTo(-0.48, -0.08, -0.24, -0.16, 0, -0.16)
            ..cubicTo(0.24, -0.16, 0.48, -0.08, 0.62, 0.26),
          _stroke(const Color(0xFFF6D36B), 0.055),
        );
        c.drawLine(
          const Offset(0, -0.16),
          const Offset(0, 0.02),
          _stroke(const Color(0xFFF6D36B), 0.03),
        );
        c.drawCircle(
          const Offset(0, 0.06),
          0.06,
          _fill(const Color(0xFFF6D36B)),
        );
        c.drawCircle(
          const Offset(0, 0.06),
          0.03,
          _fill(const Color(0xFFC8324A)),
        );
      }
    case ForestOutfit.doctor:
      final band = Path()
        ..moveTo(-0.54, 0.08)
        ..quadraticBezierTo(0, -0.12, 0.54, 0.08);
      c.drawPath(band, _stroke(const Color(0xFF3A4654), 0.09));
      c.drawCircle(
        const Offset(0.16, -0.12),
        0.2,
        _fill(const Color(0xFF7F8F9E)),
      );
      c.drawCircle(
        const Offset(0.16, -0.12),
        0.17,
        _fill(const Color(0xFFE6F0F6)),
      );
      c.drawCircle(
        const Offset(0.16, -0.12),
        0.05,
        _fill(const Color(0xFF7F8F9E)),
      );
    case ForestOutfit.chef:
      const white = Color(0xFFFFFFFF), edge = Color(0xFFA9BACA);
      final puff = Path()
        ..moveTo(-0.4, -0.18)
        ..cubicTo(-0.9, -0.3, -0.72, -0.86, -0.34, -0.72)
        ..cubicTo(-0.24, -1.02, 0.24, -1.02, 0.34, -0.72)
        ..cubicTo(0.72, -0.86, 0.9, -0.3, 0.4, -0.18)
        ..close();
      _shape(c, puff, white, edge: edge);
      for (final x in [-0.2, 0.0, 0.2]) {
        c.drawLine(
          Offset(x, -0.24),
          Offset(x * 1.3, -0.5),
          _stroke(const Color(0xFFD5DFE8), 0.035),
        );
      }
      _shape(
        c,
        Path()
          ..moveTo(-0.44, 0.08)
          ..lineTo(-0.42, -0.24)
          ..lineTo(0.42, -0.24)
          ..lineTo(0.44, 0.08)
          ..quadraticBezierTo(0, -0.08, -0.44, 0.08)
          ..close(),
        white,
        edge: edge,
      );
    case ForestOutfit.farmer:
      const straw = Color(0xFFF0CC78);
      final brim = Path()
        ..moveTo(-0.96, 0.02)
        ..cubicTo(-0.6, -0.26, 0.6, -0.26, 0.96, 0.02)
        ..cubicTo(0.6, 0.12, 0.4, -0.02, 0, -0.02)
        ..cubicTo(-0.4, -0.02, -0.6, 0.12, -0.96, 0.02)
        ..close();
      _shape(
        c,
        Path()
          ..moveTo(-0.46, -0.1)
          ..cubicTo(-0.46, -0.66, 0.46, -0.66, 0.46, -0.1)
          ..close(),
        straw,
        edge: const Color(0xFFA9792E),
      );
      c.drawPath(
        Path()
          ..moveTo(-0.44, -0.2)
          ..quadraticBezierTo(0, -0.32, 0.44, -0.2),
        _stroke(const Color(0xFFC2443F), 0.12)..strokeCap = StrokeCap.butt,
      );
      _shape(c, brim, straw, edge: const Color(0xFFA9792E));
      for (final x in [-0.6, -0.3, 0.0, 0.3, 0.6]) {
        c.drawLine(
          Offset(x, -0.12 + x.abs() * 0.12),
          Offset(x * 1.16, -0.06 + x.abs() * 0.1),
          _stroke(const Color(0xFFC99A44), 0.03),
        );
      }
    case ForestOutfit.postie:
      const blue = Color(0xFF3F6FA8);
      _shape(
        c,
        Path()
          ..moveTo(-0.46, 0.0)
          ..cubicTo(-0.62, -0.5, 0.62, -0.5, 0.46, 0.0)
          ..quadraticBezierTo(0, -0.14, -0.46, 0.0)
          ..close(),
        blue,
      );
      _shape(
        c,
        Path()
          ..moveTo(-0.48, 0.06)
          ..quadraticBezierTo(0, -0.12, 0.48, 0.06)
          ..quadraticBezierTo(0.3, 0.2, 0, 0.12)
          ..quadraticBezierTo(-0.3, 0.2, -0.48, 0.06)
          ..close(),
        const Color(0xFF27303E),
      );
      c.drawPath(
        Path()
          ..moveTo(-0.46, -0.02)
          ..quadraticBezierTo(0, -0.18, 0.46, -0.02),
        _stroke(const Color(0xFFF4C542), 0.06),
      );
      c.drawCircle(
        const Offset(0, -0.24),
        0.08,
        _fill(const Color(0xFFF4C542)),
      );
    case ForestOutfit.witch:
      const cloth = Color(0xFF4B3A6B);
      _shape(
        c,
        Path()
          ..moveTo(-0.46, -0.04)
          ..cubicTo(-0.3, -0.5, -0.16, -0.8, 0.02, -1.04)
          ..cubicTo(0.16, -1.2, 0.42, -1.12, 0.5, -0.92)
          ..cubicTo(0.3, -0.98, 0.22, -0.86, 0.26, -0.7)
          ..cubicTo(0.34, -0.44, 0.42, -0.24, 0.46, -0.04)
          ..close(),
        cloth,
      );
      c.drawPath(
        Path()
          ..moveTo(-0.4, -0.16)
          ..quadraticBezierTo(0, -0.28, 0.42, -0.16),
        _stroke(const Color(0xFFF08A24), 0.13)..strokeCap = StrokeCap.butt,
      );
      c.drawRect(
        const Rect.fromLTRB(-0.09, -0.3, 0.09, -0.14),
        _stroke(const Color(0xFFFFE08A), 0.045),
      );
      _shape(
        c,
        Path()
          ..moveTo(-0.9, 0.06)
          ..cubicTo(-0.5, -0.2, 0.5, -0.2, 0.9, 0.06)
          ..cubicTo(0.5, 0.1, 0.3, 0.02, 0, 0.02)
          ..cubicTo(-0.3, 0.02, -0.5, 0.1, -0.9, 0.06)
          ..close(),
        const Color(0xFF5B4880),
      );
    case ForestOutfit.astronaut || ForestOutfit.hero:
      break;
    default:
      return false;
  }
  return true;
}

/// Outfits with something round the neck.
bool get _collared => switch (_outfit) {
  ForestOutfit.winter ||
  ForestOutfit.diwali ||
  ForestOutfit.wedding ||
  ForestOutfit.doctor ||
  ForestOutfit.hero => true,
  _ => false,
};

/// A wedding garland, a stethoscope, or the knot of a cape. [half] is half the
/// neck, [drop] how far things hang.
bool _moreNeckwear(Canvas c, double half, double drop) {
  switch (_outfit) {
    case ForestOutfit.wedding:
      final m =
          (Path()
                ..moveTo(-half, -0.1)
                ..cubicTo(-half, drop, -half * 0.5, drop * 1.12, 0, drop * 1.12)
                ..cubicTo(half * 0.5, drop * 1.12, half, drop, half, -0.1))
              .computeMetrics()
              .first;
      final n = math.max(9, (m.length / 0.12).round());
      for (var i = 0; i <= n; i++) {
        final at = m.getTangentForOffset(m.length * i / n)!.position;
        final petal = Color(i % 3 == 0 ? 0xFFD9355A : 0xFFFFF6EC);
        c.drawCircle(at, 0.1, _fill(Color.lerp(petal, _ink, 0.25)!));
        c.drawCircle(at, 0.082, _fill(petal));
        c.drawCircle(
          at,
          0.035,
          _fill(Color(i % 3 == 0 ? 0xFFF28AA2 : 0xFFF4D68A)),
        );
      }
    case ForestOutfit.doctor:
      const tube = Color(0xFF3A4654);
      final k = drop / 0.62;
      final path = Path()
        ..moveTo(-half, -0.1)
        ..cubicTo(-half, 0.3 * k, -0.1, 0.34 * k, 0.02, 0.36 * k)
        ..cubicTo(half * 0.7, 0.34 * k, half, 0.2 * k, half, -0.1)
        ..moveTo(0.02, 0.36 * k)
        ..lineTo(0.02, 0.56 * k);
      c.drawPath(path, _stroke(tube, 0.055));
      c.drawCircle(Offset(0.02, 0.62 * k), 0.1, _fill(const Color(0xFF7F8F9E)));
      c.drawCircle(
        Offset(0.02, 0.62 * k),
        0.07,
        _fill(const Color(0xFFDDE7EE)),
      );
    case ForestOutfit.hero:
      const red = Color(0xFFD9443C);
      final band = Path()
        ..moveTo(-half, -0.1)
        ..quadraticBezierTo(0, 0.22, half, -0.1);
      c.drawPath(band, _stroke(const Color(0xFF8E2A26), 0.2));
      c.drawPath(band, _stroke(red, 0.15));
      for (final s in [-1.0, 1.0]) {
        c.save();
        c.translate(s * 0.1, 0.1);
        c.rotate(s * 0.5);
        _oval(c, Offset(s * 0.05, 0.02), 0.26, 0.17, const Color(0xFF8E2A26));
        _oval(c, Offset(s * 0.05, 0.02), 0.22, 0.13, const Color(0xFFEA6A5E));
        c.restore();
      }
      c.drawCircle(const Offset(0, 0.09), 0.07, _fill(red));
    default:
      return false;
  }
  return true;
}

/// The doctor will see you now.
void paintForestDoctor(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  paintForestDressed(
    ForestOutfit.doctor,
    () => _holding(
      c,
      animal,
      Offset.zero,
      1,
      special: special,
      grip: const Offset(0.4, -0.02),
      size: 1,
      (c, side) {
        c.translate(0, 0.16);
        c.drawPath(
          _box(-0.15, -0.42, 0.15, -0.2, 0.08),
          _stroke(const Color(0xFF6B3A1C), 0.07),
        );
        _shape(
          c,
          _box(-0.42, -0.28, 0.42, 0.28, 0.12),
          const Color(0xFFA9653A),
        );
        c.drawLine(
          const Offset(-0.4, -0.1),
          const Offset(0.4, -0.1),
          _stroke(const Color(0xFF7E4622), 0.04),
        );
        c.drawCircle(
          const Offset(0, 0.06),
          0.16,
          _fill(const Color(0xFFFFF8EA)),
        );
        _heart(c, const Offset(0, 0.07), 0.22);
      },
    ),
  );
});

/// At the board.
void paintForestTeacher(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  c.save();
  c.translate(1.0, 0);
  for (final s in [-1.0, 1.0]) {
    c.drawLine(
      Offset(s * 0.62, -1.0),
      Offset(s * 0.86, 0),
      _stroke(const Color(0xFF8A5A2C), 0.09),
    );
  }
  _shape(c, _box(-1.12, -2.76, 1.12, -1.0, 0.07), const Color(0xFFB07A42));
  c.drawPath(
    _box(-1.0, -2.64, 1.0, -1.12, 0.03),
    _fill(const Color(0xFF26453F)),
  );
  final chalk = _stroke(const Color(0xFFF4F1E6), 0.05);
  // a sun, a leaf, a drop, a sprout: how a plant grows
  const sun = Offset(-0.34, -2.2);
  c.drawCircle(sun, 0.16, _stroke(const Color(0xFFFFE08A), 0.05));
  for (var i = 0; i < 8; i++) {
    final d = Offset(math.cos(i * math.pi / 4), math.sin(i * math.pi / 4));
    c.drawLine(
      sun + d * 0.24,
      sun + d * 0.33,
      _stroke(const Color(0xFFFFE08A), 0.045),
    );
  }
  c.drawLine(const Offset(0.1, -2.2), const Offset(0.28, -2.2), chalk);
  c.drawLine(const Offset(0.19, -2.29), const Offset(0.19, -2.11), chalk);
  c.drawPath(
    Path()
      ..moveTo(0.62, -2.42)
      ..cubicTo(0.86, -2.1, 0.76, -2.0, 0.62, -2.0)
      ..cubicTo(0.48, -2.0, 0.38, -2.1, 0.62, -2.42),
    _stroke(const Color(0xFF9BDCF4), 0.05),
  );
  c.drawPath(
    Path()
      ..moveTo(0.2, -1.24)
      ..lineTo(0.2, -1.62)
      ..cubicTo(0.2, -1.82, 0.0, -1.86, -0.1, -1.82)
      ..cubicTo(-0.06, -1.66, 0.06, -1.6, 0.2, -1.62)
      ..cubicTo(0.2, -1.78, 0.36, -1.86, 0.5, -1.82)
      ..cubicTo(0.46, -1.66, 0.34, -1.6, 0.2, -1.62),
    _stroke(const Color(0xFFB8E6A0), 0.05),
  );
  c.restore();
  final coat = _coats[animal]!;
  _raised(c, animal, Offset(coat.sideFace ? -1.1 : -0.86, 0), 0.94, special, (
    c,
    hand,
  ) {
    final to = hand + const Offset(0.62, -0.44);
    c.drawLine(
      hand - const Offset(0.1, -0.07),
      to,
      _stroke(const Color(0xFF6B431C), 0.09),
    );
    c.drawLine(
      hand - const Offset(0.1, -0.07),
      to,
      _stroke(const Color(0xFFE8C48A), 0.05),
    );
  });
  c.save();
  c.translate(-1.5, 0);
  for (final (i, col) in const [0xFF3F8FB8, 0xFFE2A03A, 0xFFC2443F].indexed) {
    _shape(
      c,
      _box(
        -0.34 + i * 0.03,
        -0.18 - i * 0.18,
        0.34 - i * 0.03,
        -0.01 - i * 0.18,
        0.03,
      ),
      Color(col),
      line: 0.035,
    );
  }
  c.restore();
});

/// Something smells good.
void paintForestChef(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  paintForestDressed(
    ForestOutfit.chef,
    () => _raised(c, animal, Offset.zero, 1, special, (c, hand) {
      c.save();
      c.translate(hand.dx, hand.dy);
      c.rotate(0.3);
      c.drawLine(
        const Offset(0, 0.2),
        const Offset(0, -0.3),
        _stroke(const Color(0xFF6B431C), 0.1),
      );
      for (final w in [0.4, 0.22, 0.02]) {
        c.drawOval(
          Rect.fromCenter(
            center: const Offset(0, -0.62),
            width: w,
            height: 0.68,
          ),
          _stroke(const Color(0xFF6F808C), 0.06),
        );
        c.drawOval(
          Rect.fromCenter(
            center: const Offset(0, -0.62),
            width: w,
            height: 0.68,
          ),
          _stroke(const Color(0xFFDDE5EA), 0.03),
        );
      }
      c.restore();
    }),
  );
});

/// In from the field.
void paintForestFarmer(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  paintForestDressed(
    ForestOutfit.farmer,
    () => _holding(
      c,
      animal,
      Offset.zero,
      1,
      special: special,
      grip: const Offset(0.48, 0.04),
      (c, side) {
        for (final (x, a) in const [(-0.32, -0.3), (-0.18, -0.08)]) {
          c.save();
          c.translate(x, -0.06);
          c.rotate(a);
          for (final t in [-0.4, 0.0, 0.4]) {
            c.drawLine(
              const Offset(0, -0.3),
              Offset(t * 0.3, -0.54),
              _stroke(const Color(0xFF5BA463), 0.05),
            );
          }
          _shape(
            c,
            Path()
              ..moveTo(-0.1, -0.28)
              ..quadraticBezierTo(0, -0.38, 0.1, -0.28)
              ..lineTo(0.03, 0.12)
              ..lineTo(-0.03, 0.12)
              ..close(),
            const Color(0xFFF2903A),
          );
          c.restore();
        }
        _shape(
          c,
          Path()..addOval(
            Rect.fromCircle(center: const Offset(0.08, -0.16), radius: 0.17),
          ),
          const Color(0xFFD9443C),
        );
        c.drawPath(
          Path()
            ..moveTo(-0.02, -0.32)
            ..lineTo(0.08, -0.28)
            ..lineTo(0.18, -0.33),
          _stroke(const Color(0xFF4C9156), 0.05),
        );
        for (final (x, y) in const [
          (0.28, -0.26),
          (0.4, -0.18),
          (0.32, -0.12),
        ]) {
          c.drawCircle(Offset(x, y), 0.13, _fill(const Color(0xFF3F7D49)));
          c.drawCircle(
            Offset(x, y - 0.01),
            0.105,
            _fill(const Color(0xFF6FBF6A)),
          );
        }
        _basket(c);
      },
    ),
  );
});

/// A woven basket from the front, its rim at -0.08.
void _basket(Canvas c) {
  final side = Path()
    ..moveTo(-0.5, -0.08)
    ..lineTo(0.5, -0.08)
    ..lineTo(0.38, 0.28)
    ..lineTo(-0.38, 0.28)
    ..close();
  _shape(c, side, const Color(0xFFC08A4A));
  c.save();
  c.clipPath(side);
  for (var row = 0; row < 3; row++) {
    for (var i = -4; i < 5; i++) {
      c.drawLine(
        Offset(i * 0.13 + (row.isEven ? 0.0 : 0.065) - 0.03, 0.04 + row * 0.1),
        Offset(i * 0.13 + (row.isEven ? 0.0 : 0.065) + 0.04, 0.04 + row * 0.1),
        _stroke(const Color(0xFFE6BE80), 0.05),
      );
    }
  }
  c.restore();
  c.drawLine(
    const Offset(-0.5, -0.08),
    const Offset(0.5, -0.08),
    _stroke(const Color(0xFF7E5226), 0.13),
  );
  c.drawLine(
    const Offset(-0.5, -0.08),
    const Offset(0.5, -0.08),
    _stroke(const Color(0xFFD9A866), 0.08),
  );
}

/// One for you.
void paintForestPostie(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace;
  paintForestDressed(
    ForestOutfit.postie,
    () => _raised(c, animal, Offset.zero, 1, special, (c, hand) {
      _envelope(c, hand + Offset(side ? 0.2 : 0.1, -0.24), 0.72, turn: 0.12);
    }),
  );
  c.save();
  if (!side) {
    c.clipRect(const Rect.fromLTRB(-3, -0.94, 3, 1));
    c.drawLine(
      const Offset(0.4, -1.06),
      const Offset(-0.5, -0.5),
      _stroke(const Color(0xFF6B3A1C), 0.1),
    );
  }
  c.translate(side ? -0.1 : -0.52, side ? -0.66 : -0.4);
  _envelope(c, const Offset(-0.08, -0.3), 0.42, turn: -0.2);
  _envelope(c, const Offset(0.12, -0.3), 0.42, turn: 0.15);
  _shape(c, _box(-0.36, -0.26, 0.36, 0.28, 0.08), const Color(0xFFB4703A));
  _shape(c, _box(-0.37, -0.27, 0.37, 0.0, 0.08), const Color(0xFFCB8750));
  c.drawCircle(const Offset(0, 0.0), 0.05, _fill(const Color(0xFFF6D36B)));
  c.restore();
});

/// A long way up.
void paintForestAstronaut(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final coat = _coats[animal]!;
  for (final (x, y, size) in const [
    (-1.5, -3.1, 0.12), (1.3, -3.3, 0.1), (-1.7, -1.7, 0.08), //
    (1.7, -1.2, 0.09), (1.66, -2.5, 0.13), (-1.3, -0.5, 0.07),
  ]) {
    c.drawPath(
      Path()
        ..moveTo(x, y - size)
        ..quadraticBezierTo(x, y, x + size, y)
        ..quadraticBezierTo(x, y, x, y + size)
        ..quadraticBezierTo(x, y, x - size, y)
        ..quadraticBezierTo(x, y, x, y - size)
        ..close(),
      _fill(const Color(0xFFFFF2B8)),
    );
  }
  _oval(c, const Offset(0, 0.1), 2.7, 0.52, const Color(0xFF97A1AE));
  _oval(c, const Offset(0, 0.07), 2.64, 0.46, const Color(0xFFD5DBE2));
  for (final (x, y, w) in const [
    (-0.86, 0.06, 0.4),
    (0.8, 0.14, 0.32),
    (1.0, -0.02, 0.18),
  ]) {
    _oval(c, Offset(x, y), w, w * 0.32, const Color(0xFFB4BDC8));
  }
  final side = coat.sideFace;
  final pose = ForestPose(
    face: 1,
    handL: const Offset(-0.76, -0.62),
    handR: Offset(1.12, side ? -1.0 : -0.96),
    footL: const Offset(-0.34, -0.2),
    footR: const Offset(0.36, -0.1),
    hop: 0.2,
    mood: ForestMood.happy,
  );
  _floating = true;
  paintForestDressed(
    ForestOutfit.astronaut,
    () => paintForestFriend(
      c,
      animal,
      Offset.zero,
      1,
      special: special,
      pose: pose,
    ),
  );
  _floating = false;
  if (!side) {
    c.save();
    c.translate(0, -0.2);
    _shape(
      c,
      _box(-0.24, -0.78 + coat.lift * 0.2, 0.24, -0.46 + coat.lift * 0.2, 0.05),
      const Color(0xFF6E9FC8),
      line: 0.035,
    );
    for (final (x, col) in const [
      (-0.13, 0xFFD9443C),
      (0.0, 0xFFF4C542),
      (0.13, 0xFF5BA463),
    ]) {
      c.drawCircle(
        Offset(x, -0.62 + coat.lift * 0.2),
        0.045,
        _fill(Color(col)),
      );
    }
    c.restore();
  }
  // a great glass bubble, big enough for ears and beaks
  final head = _headAt(coat, pose) - const Offset(0, 0.2);
  final reach = switch (animal) {
    ForestAnimal.stork => 0.14,
    ForestAnimal.crane => -0.1,
    ForestAnimal.dolphin => 0.1,
    _ => 0.0,
  };
  final up = _ears(animal) * 0.42;
  final glass = Rect.fromCenter(
    center: head + Offset(reach, -up),
    width: (1.22 + reach * 0.92) * 2,
    height: (1.1 + up + reach * 0.3) * 2,
  );
  c.drawOval(glass, _fill(const Color(0x2ECFEBFF)));
  c.drawOval(glass, _stroke(const Color(0xFF8FA0B4), 0.1));
  c.drawOval(glass, _stroke(const Color(0xFFF1F4F8), 0.06));
  c.drawArc(
    glass.deflate(0.16),
    3.5,
    0.8,
    false,
    _stroke(const Color(0xBBFFFFFF), 0.08),
  );
});

/// The blanket off the bed makes a very good cape.
void paintForestHero(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final coat = _coats[animal]!, side = coat.sideFace;
  final head = _headAt(coat, const ForestPose(face: 1));
  final neck = side && coat.profile != null
      ? coat.profile!.body + const Offset(0.2, -0.4)
      : Offset(0, head.dy + 0.66 + coat.lift * 0.9);
  final cape = Path()
    ..moveTo(neck.dx + 0.3, neck.dy)
    ..cubicTo(neck.dx - 0.5, neck.dy - 0.3, -1.2, -1.6, -1.94, -1.3)
    ..quadraticBezierTo(-1.7, -1.0, -1.9, -0.76)
    ..quadraticBezierTo(-1.56, -0.62, -1.62, -0.3)
    ..quadraticBezierTo(-1.1, -0.34, -0.86, -0.12)
    ..quadraticBezierTo(-0.1, -0.2, neck.dx + 0.44, -0.5)
    ..close();
  _shape(c, cape, const Color(0xFFD9443C));
  c.save();
  c.clipPath(cape);
  for (final (x, y) in const [
    (-1.6, -1.1), (-1.2, -1.3), (-1.3, -0.7), (-0.9, -0.96), (-0.9, -0.44), //
    (-1.6, -0.5), (-0.5, -0.3),
  ]) {
    c.drawCircle(Offset(x, y), 0.1, _fill(const Color(0xFFF6D36B)));
  }
  c.restore();
  paintForestDressed(
    ForestOutfit.hero,
    () => paintForestFriend(
      c,
      animal,
      Offset.zero,
      1,
      special: special,
      pose: ForestPose(
        face: 1,
        handL: side ? _flip(_pawsAtRest) : const Offset(-0.5, -0.62),
        elbowL: side ? null : const Offset(-1.16, -0.72),
        handR: Offset(1.0, side ? -1.3 : -1.8),
        footL: const Offset(-0.4, -0.1),
        footR: const Offset(0.4, -0.1),
        mood: ForestMood.happy,
      ),
    ),
  );
  // a paper star pinned on the front
  final star = Path();
  final at = side
      ? Offset(
          coat.profile == null ? 0.2 : 0.16,
          coat.profile == null ? -0.66 : -0.92,
        )
      : const Offset(0, -0.56);
  for (var i = 0; i < 10; i++) {
    final a = i * math.pi / 5, r = i.isEven ? 0.2 : 0.09;
    final p = at + Offset(math.sin(a) * r, -math.cos(a) * r);
    i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
  }
  _shape(c, star..close(), const Color(0xFFF6D36B));
});
