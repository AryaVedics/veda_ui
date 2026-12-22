// Snow and rain, more of the year's festivals, and games.
part of 'forest_bodies.dart';

/// Proud of a snowfriend.
void paintForestSnowfriend(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  paintForestDressed(
    ForestOutfit.winter,
    () => paintForestFriend(
      canvas,
      animal,
      ground - Offset(0.62 * radius, 0),
      radius,
      special: special,
      pose: const ForestPose(
        face: 1,
        handR: Offset(1.2, -1.12),
        mood: ForestMood.happy,
        tailLeft: true,
      ),
    ),
  );
  canvas.save();
  canvas.translate(ground.dx + 1.2 * radius, ground.dy);
  canvas.scale(radius);
  _oval(canvas, const Offset(0, 0.02), 1.7, 0.26, const Color(0xFFB9CDDF));
  _oval(canvas, const Offset(0, 0), 1.64, 0.22, const Color(0xFFF1F8FD));
  canvas.save();
  for (final (y, r) in const [(-0.46, 0.5), (-1.14, 0.34)]) {
    canvas.drawCircle(Offset(0, y), r + 0.025, _fill(const Color(0xFFB9CDDF)));
    canvas.drawCircle(Offset(0, y), r, _fill(const Color(0xFFF8FCFF)));
  }
  for (final x in [-0.12, 0.12]) {
    canvas.drawCircle(Offset(x, -1.2), 0.045, _fill(_ink));
  }
  canvas.drawPath(
    Path()
      ..moveTo(-0.02, -1.14)
      ..lineTo(0.3, -1.06)
      ..lineTo(-0.02, -1.02)
      ..close(),
    _fill(const Color(0xFFF2903A)),
  );
  for (final y in [-0.62, -0.42]) {
    canvas.drawCircle(Offset(0, y), 0.05, _fill(const Color(0xFF45505C)));
  }
  canvas.drawArc(
    Rect.fromCenter(center: const Offset(0, -1.08), width: 0.3, height: 0.24),
    0.5,
    2.1,
    false,
    _stroke(const Color(0xFF45505C), 0.035),
  );
  // twigs for arms, one of them waving
  final twig = _stroke(const Color(0xFF6B431C), 0.055);
  canvas.drawPath(
    Path()
      ..moveTo(0.44, -0.62)
      ..lineTo(0.92, -1.0)
      ..moveTo(0.76, -0.88)
      ..lineTo(0.96, -0.82)
      ..moveTo(-0.46, -0.46)
      ..lineTo(-0.78, -0.3)
      ..moveTo(-0.66, -0.36)
      ..lineTo(-0.72, -0.18),
    twig,
  );
  canvas.drawPath(
    Path()
      ..moveTo(0.14, -0.86)
      ..lineTo(0.24, -0.6),
    _stroke(const Color(0xFFC2443F), 0.13),
  );
  canvas.drawLine(
    const Offset(-0.26, -0.86),
    const Offset(0.26, -0.86),
    _stroke(const Color(0xFFD9544F), 0.14),
  );
  canvas.restore();
  canvas.restore();
}

/// A snowball on its way.
void paintForestSnowball(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  final side = _coats[animal]!.sideFace;
  final hand = side ? const Offset(1.1, -1.24) : const Offset(1.08, -1.46);
  paintForestDressed(
    ForestOutfit.winter,
    () => paintForestFriend(
      canvas,
      animal,
      ground,
      radius,
      special: special,
      pose: ForestPose(
        face: 1,
        handL: const Offset(-0.9, -0.9),
        handR: hand,
        footR: const Offset(0.44, -0.24),
        lean: -0.08,
        mood: ForestMood.laugh,
      ),
    ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  final at = hand + Offset(side ? 0.42 : 0.3, side ? -0.24 : -0.4);
  canvas.drawCircle(at, 0.24, _fill(const Color(0xFFC6DAEA)));
  canvas.drawCircle(at - const Offset(0.02, 0.03), 0.2, _fill(Colors.white));
  for (final d in const [
    Offset(-0.34, 0.14),
    Offset(-0.4, -0.08),
    Offset(0.3, -0.26),
  ]) {
    canvas.drawCircle(at + d, 0.045, _fill(Colors.white));
  }
  canvas.restore();
}

/// Both feet into the puddle.
void paintForestPuddle(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  final side = _coats[animal]!.sideFace;
  void water(double w, double h, Color c) =>
      _oval(canvas, ground, w * radius, h * radius, c);
  water(2.9, 0.52, const Color(0xFF3F7D9F));
  water(2.76, 0.44, const Color(0xFF66A9CB));
  water(1.9, 0.26, const Color(0xFF8CC6E2));
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  // still raining a little
  for (final (x, y) in const [
    (-1.5, -2.5), (-1.7, -1.5), (1.56, -2.3), (1.74, -1.4), (1.3, -2.9), //
  ]) {
    canvas.drawLine(
      Offset(x, y),
      Offset(x - 0.07, y + 0.26),
      _stroke(const Color(0x999AD6F0), 0.045),
    );
  }
  canvas.restore();
  _floating = true;
  paintForestFriend(
    canvas,
    animal,
    ground - Offset(0, 0.1 * radius),
    radius,
    special: special,
    pose: ForestPose(
      face: 1,
      handL: Offset(-1.06, side ? -1.3 : -1.36),
      handR: Offset(1.06, side ? -1.3 : -1.36),
      footL: const Offset(-0.42, -0.1),
      footR: const Offset(0.42, -0.1),
      mood: ForestMood.laugh,
    ),
  );
  _floating = false;
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  for (final s in [-1.0, 1.0]) {
    canvas.save();
    canvas.scale(s, 1);
    // a sheet of water thrown up from under the feet, and drops off its edge
    final splash = Path()
      ..moveTo(0.42, 0.06)
      ..cubicTo(0.7, -0.06, 0.86, -0.3, 0.98, -0.66)
      ..cubicTo(1.02, -0.46, 1.06, -0.4, 1.2, -0.44)
      ..cubicTo(1.18, -0.3, 1.24, -0.24, 1.42, -0.26)
      ..cubicTo(1.24, -0.06, 0.94, 0.12, 0.42, 0.06)
      ..close();
    canvas.drawPath(splash, _stroke(const Color(0xFF4E8FB3), 0.05));
    canvas.drawPath(splash, _fill(const Color(0xFFB4E2F5)));
    for (final (x, y, r) in const [
      (1.12, -0.82, 0.08),
      (1.4, -0.62, 0.065),
      (0.84, -0.8, 0.05),
      (1.6, -0.36, 0.05),
    ]) {
      canvas.drawCircle(Offset(x, y), r, _fill(const Color(0xFFB4E2F5)));
    }
    canvas.restore();
  }
  canvas.restore();
}

/// A paper boat to set sailing.
void paintForestPaperBoat(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _holding(
  canvas,
  animal,
  ground,
  radius,
  special: special,
  grip: const Offset(0.42, 0.06),
  (c, side) {
    c.save();
    final sail = Path()
      ..moveTo(0, -0.46)
      ..lineTo(0.28, -0.04)
      ..lineTo(-0.28, -0.04)
      ..close();
    c.drawPath(sail, _fill(const Color(0xFFFFE9A8)));
    c.drawPath(sail, _stroke(const Color(0xFFB98A2E), 0.04));
    final hull = Path()
      ..moveTo(-0.52, -0.08)
      ..lineTo(0.52, -0.08)
      ..lineTo(0.28, 0.22)
      ..lineTo(-0.28, 0.22)
      ..close();
    c.drawPath(hull, _fill(const Color(0xFFFFD978)));
    c.drawPath(hull, _stroke(const Color(0xFFB98A2E), 0.04));
    c.drawLine(
      const Offset(0, -0.44),
      const Offset(0, -0.06),
      _stroke(const Color(0xFFD9A93B), 0.025),
    );
    c.restore();
  },
);

/// A rakhi, ready to tie on someone's wrist.
void paintForestRakhi(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _holding(
  canvas,
  animal,
  ground,
  radius,
  special: special,
  grip: const Offset(0.5, -0.02),
  size: 1.3,
  (c, side) {
    c.save();
    for (final s in [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(s * 0.26, 0.1, s * 0.5, -0.02)
          ..quadraticBezierTo(s * 0.56, 0.1, s * 0.5, 0.24),
        _stroke(const Color(0xFFD9443C), 0.055),
      );
      c.drawCircle(Offset(s * 0.5, 0.26), 0.06, _fill(const Color(0xFFF4C542)));
    }
    _marigold(c, Offset.zero, 0.27, true);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      c.drawCircle(
        Offset(math.cos(a), math.sin(a)) * 0.16,
        0.028,
        _fill(const Color(0xFFFFF2B8)),
      );
    }
    c.drawCircle(Offset.zero, 0.09, _fill(const Color(0xFFD9443C)));
    c.drawCircle(Offset.zero, 0.04, _fill(const Color(0xFFFFF2B8)));
    c.restore();
  },
);

/// A red lantern for the Lunar New Year.
void paintForestRedLantern(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _raised(canvas, animal, ground, radius, special, (c, hand) {
  final top = hand + const Offset(0.1, 0.02);
  c.drawLine(
    hand,
    top + const Offset(0, 0.14),
    _stroke(const Color(0xFF6B431C), 0.04),
  );
  final at = top + const Offset(0, 0.44);
  c.drawCircle(
    at,
    0.62,
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x66FFB04A), Color(0x00FFB04A)],
      ).createShader(Rect.fromCircle(center: at, radius: 0.62)),
  );
  _oval(c, at, 0.58, 0.52, const Color(0xFFD9362E));
  for (final w in [0.4, 0.17]) {
    c.drawOval(
      Rect.fromCenter(center: at, width: w, height: 0.52),
      _stroke(const Color(0xFFF4C542), 0.022),
    );
  }
  for (final y in [-0.27, 0.27]) {
    c.drawLine(
      at + Offset(-0.13, y),
      at + Offset(0.13, y),
      _stroke(const Color(0xFFF4C542), 0.08),
    );
  }
  c.drawLine(
    at + const Offset(0, 0.3),
    at + const Offset(0, 0.52),
    _stroke(const Color(0xFFF4C542), 0.05),
  );
});

/// One paw raised with something in it.
void _raised(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius,
  bool special,
  void Function(Canvas c, Offset hand) prop, {
  ForestMood mood = ForestMood.happy,
}) {
  final coat = _coats[animal]!, side = coat.sideFace;
  final hand = side ? const Offset(1.08, -1.2) : const Offset(1.08, -1.36);
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    pose: ForestPose(
      face: 1,
      handL: Offset(side ? -0.66 : -0.76, side ? -0.66 : -0.8),
      handR: hand,
      headTilt: side ? 0 : -0.06,
      mood: mood,
    ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  prop(canvas, hand);
  if (!side) _grip(canvas, coat, hand);
  canvas.restore();
}

/// Sweets and a crescent lantern for Eid.
void paintForestEid(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  _holding(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    grip: const Offset(0.44, 0.1),
    (c, side) {
      c.save();
      _oval(c, const Offset(0, 0.1), 0.96, 0.24, const Color(0xFFD9A93B));
      _oval(c, const Offset(0, 0.08), 0.82, 0.16, const Color(0xFFF6D782));
      for (final (x, y) in const [
        (-0.24, 0.02),
        (0.0, 0.04),
        (0.24, 0.02),
        (-0.12, -0.14),
        (0.12, -0.14),
        (0.0, -0.29),
      ]) {
        c.drawCircle(Offset(x, y), 0.11, _fill(const Color(0xFFC77B2E)));
        c.drawCircle(
          Offset(x - 0.02, y - 0.02),
          0.085,
          _fill(const Color(0xFFE9A74B)),
        );
      }
      c.restore();
    },
  );
  canvas.save();
  canvas.translate(ground.dx - 1.62 * radius, ground.dy - 2.86 * radius);
  canvas.scale(radius);
  canvas.drawPath(
    Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 0.3)),
      Path()..addOval(
        Rect.fromCircle(center: const Offset(0.15, -0.08), radius: 0.26),
      ),
    ),
    _fill(const Color(0xFFF6D36B)),
  );
  paintSparks(canvas, const Offset(0.34, -0.02), 0.16);
  canvas.restore();
}

/// Sprouts and a painted egg for Nowruz.
void paintForestNowruz(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _holding(
  canvas,
  animal,
  ground,
  radius,
  special: special,
  grip: const Offset(0.44, 0.1),
  (c, side) {
    c.save();
    for (var i = 0; i < 17; i++) {
      final x = -0.3 + i * 0.0375;
      c.drawLine(
        Offset(x, -0.02),
        Offset(x * 1.24, -0.34 - 0.08 * ((i * 5) % 4) / 3),
        _stroke(Color(i.isEven ? 0xFF5FBF5A : 0xFF8BD96A), 0.035),
      );
    }
    c.drawPath(
      Path()
        ..moveTo(-0.38, -0.04)
        ..lineTo(0.38, -0.04)
        ..lineTo(0.28, 0.26)
        ..lineTo(-0.28, 0.26)
        ..close(),
      _fill(const Color(0xFF3E8FB0)),
    );
    c.drawLine(
      const Offset(-0.34, 0.07),
      const Offset(0.34, 0.07),
      _stroke(const Color(0xFFD9443C), 0.09),
    );
    _oval(c, const Offset(0.1, 0.13), 0.27, 0.33, const Color(0xFF9A3F58));
    _oval(c, const Offset(0.1, 0.13), 0.23, 0.29, const Color(0xFFF2849E));
    c.drawLine(
      const Offset(0.0, 0.13),
      const Offset(0.2, 0.13),
      _stroke(const Color(0xFFFFF2B8), 0.045),
    );
    c.restore();
  },
);

/// A red hat and a parcel tied with ribbon.
void paintForestChristmas(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => paintForestDressed(
  ForestOutfit.santa,
  () => _holding(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    grip: const Offset(0.36, 0.06),
    (c, side) {
      c.save();
      c.drawRect(
        const Rect.fromLTRB(-0.34, -0.2, 0.34, 0.26),
        _fill(const Color(0xFF3F8F5A)),
      );
      c.drawRect(
        const Rect.fromLTRB(-0.38, -0.28, 0.38, -0.16),
        _fill(const Color(0xFF4FA66C)),
      );
      c.drawRect(
        const Rect.fromLTRB(-0.06, -0.28, 0.06, 0.26),
        _fill(const Color(0xFFD9443C)),
      );
      for (final s in [-1.0, 1.0]) {
        c.save();
        c.translate(s * 0.14, -0.35);
        c.rotate(s * -0.35);
        _oval(c, Offset.zero, 0.28, 0.17, const Color(0xFFD9443C));
        _oval(c, Offset(s * 0.02, 0), 0.13, 0.07, const Color(0xFFA82F2A));
        c.restore();
      }
      c.drawCircle(
        const Offset(0, -0.31),
        0.06,
        _fill(const Color(0xFFE8605A)),
      );
      c.restore();
    },
  ),
);

/// Bat up, ball coming.
void paintForestCricket(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  // the stumps behind
  canvas.save();
  canvas.translate(ground.dx - 1.44 * radius, ground.dy);
  canvas.scale(radius);
  _oval(canvas, Offset.zero, 0.7, 0.12, const Color(0x33000000));
  for (final x in [-0.17, 0.0, 0.17]) {
    canvas.drawLine(
      Offset(x, -0.02),
      Offset(x, -1.02),
      _stroke(const Color(0xFFA9793C), 0.085),
    );
    canvas.drawLine(
      Offset(x, -0.02),
      Offset(x, -1.02),
      _stroke(const Color(0xFFE8C48A), 0.05),
    );
  }
  canvas.drawLine(
    const Offset(-0.19, -1.06),
    const Offset(0.19, -1.06),
    _stroke(const Color(0xFFD9443C), 0.055),
  );
  canvas.restore();
  _raised(canvas, animal, ground, radius, special, mood: ForestMood.plain, (
    c,
    hand,
  ) {
    c.save();
    c.translate(hand.dx, hand.dy);
    c.rotate(0.55);
    c.drawLine(
      const Offset(0, 0.1),
      const Offset(0, -0.3),
      _stroke(const Color(0xFF8A3B1C), 0.11),
    );
    final blade = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-0.14, -1.14, 0.14, -0.28),
      const Radius.circular(0.09),
    );
    c.drawRRect(blade, _fill(const Color(0xFFE8C48A)));
    c.drawRRect(blade, _stroke(const Color(0xFFB08A50), 0.03));
    c.restore();
  });
  final at = ground + const Offset(1.62, -0.86) * radius;
  for (final (y, long) in const [(-0.08, 0.24), (0.06, 0.32)]) {
    canvas.drawLine(
      at + Offset(0.2, y) * radius,
      at + Offset(0.2 + long, y - long * 0.24) * radius,
      _stroke(const Color(0x99FFFFFF), 0.035 * radius),
    );
  }
  canvas.drawCircle(at, 0.15 * radius, _fill(const Color(0xFFC0392B)));
  canvas.drawArc(
    Rect.fromCircle(center: at, radius: 0.09 * radius),
    -0.6,
    1.9,
    false,
    _stroke(const Color(0xFFFFF2E0), 0.025 * radius),
  );
}

/// Kicking a ball.
void paintForestFootball(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  final side = _coats[animal]!.sideFace;
  paintForestFriend(
    canvas,
    animal,
    ground - Offset(0.32 * radius, 0),
    radius,
    special: special,
    pose: ForestPose(
      face: 1,
      handL: const Offset(-1.04, -1.1),
      handR: side ? const Offset(0.98, -1.1) : const Offset(0.96, -0.9),
      footR: const Offset(0.62, -0.36),
      lean: -0.08,
      mood: ForestMood.happy,
      tailLeft: true,
    ),
  );
  final at = ground + Offset(1.02, -0.32) * radius;
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(radius);
  _oval(canvas, const Offset(0, 0.32), 0.6, 0.1, const Color(0x33000000));
  canvas.rotate(0.2);
  const seam = Color(0xFF3B4350);
  canvas.drawCircle(Offset.zero, 0.36, _fill(seam));
  canvas.drawCircle(Offset.zero, 0.33, _fill(Colors.white));
  canvas.clipPath(
    Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 0.33)),
  );
  Offset way(double k, double far) {
    final a = k * 2 * math.pi / 5 - math.pi / 2;
    return Offset(math.cos(a), math.sin(a)) * far;
  }

  Path patch(Iterable<Offset> corners) =>
      Path()..addPolygon(corners.toList(), true);
  canvas.drawPath(
    patch([for (var i = 0; i < 5; i++) way(i.toDouble(), 0.13)]),
    _fill(seam),
  );
  for (var i = 0; i < 5; i++) {
    final k = i.toDouble();
    canvas.drawLine(way(k, 0.13), way(k, 0.24), _stroke(seam, 0.022));
    // the next dark ones, going round the edge
    canvas.drawPath(
      patch([
        way(k, 0.23),
        way(k + 0.24, 0.29),
        way(k + 0.2, 0.4),
        way(k - 0.2, 0.4),
        way(k - 0.24, 0.29),
      ]),
      _fill(seam),
    );
    canvas.drawLine(
      way(k + 0.24, 0.29),
      way(k + 0.76, 0.29),
      _stroke(seam, 0.02),
    );
  }
  canvas.restore();
}

/// Peeping out from behind a bush.
void paintForestHideAndSeek(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  paintForestFriend(
    canvas,
    animal,
    ground + Offset(0.34 * radius, -0.16 * radius),
    radius,
    special: special,
    pose: const ForestPose(
      face: -1,
      headTilt: -0.16,
      headShift: -0.16,
      mood: ForestMood.gazing,
    ),
  );
  canvas.save();
  canvas.translate(ground.dx - 0.34 * radius, ground.dy);
  canvas.scale(radius);
  for (final (x, y, r, c) in const [
    (-0.6, -0.4, 0.5, 0xFF3F7D49),
    (0.5, -0.36, 0.46, 0xFF3F7D49),
    (0.0, -0.66, 0.6, 0xFF4C9156),
    (-0.34, -0.26, 0.4, 0xFF5BA463),
    (0.34, -0.22, 0.38, 0xFF5BA463),
  ]) {
    canvas.drawCircle(Offset(x, y), r, _fill(Color(c)));
  }
  for (final (x, y, r) in const [
    (0.0, -0.66, 0.46),
    (-0.34, -0.26, 0.28),
    (0.34, -0.22, 0.26),
  ]) {
    canvas.drawArc(
      Rect.fromCircle(center: Offset(x, y), radius: r),
      3.6,
      1.5,
      false,
      _stroke(const Color(0x668ACB8C), 0.05),
    );
  }
  for (final (x, y) in const [
    (-0.5, -0.66),
    (0.1, -0.9),
    (0.46, -0.4),
    (-0.1, -0.34),
  ]) {
    for (var i = 0; i < 5; i++) {
      final a = i * 2 * math.pi / 5;
      canvas.drawCircle(
        Offset(x + math.cos(a) * 0.06, y + math.sin(a) * 0.06),
        0.05,
        _fill(const Color(0xFFF7A8BC)),
      );
    }
    canvas.drawCircle(Offset(x, y), 0.035, _fill(const Color(0xFFFFE38A)));
  }
  // a paw parts the leaves
  _grip(canvas, _coats[animal]!, const Offset(0.5, -0.82));
  canvas.restore();
}

/// Over the rope.
void paintForestSkipping(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  final side = _coats[animal]!.sideFace;
  final left = Offset(-1.1, side ? -1.4 : -0.92);
  final right = Offset(1.1, side ? -1.4 : -0.92);
  final rope = Path()
    ..moveTo(left.dx, left.dy)
    ..cubicTo(-1.5, 0.46, 1.5, 0.46, right.dx, right.dy);
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  _shadow(canvas);
  canvas.restore();
  _floating = true;
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    pose: ForestPose(
      face: 1,
      hop: 0.34,
      handL: left + const Offset(0, 0.34),
      handR: right + const Offset(0, 0.34),
      footL: const Offset(-0.26, -0.2),
      footR: const Offset(0.26, -0.2),
      mood: ForestMood.laugh,
    ),
  );
  _floating = false;
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  canvas.drawPath(rope, _stroke(const Color(0xFFA9793C), 0.085));
  canvas.drawPath(rope, _stroke(const Color(0xFFF2D49A), 0.05));
  for (final at in [left, right]) {
    canvas.drawLine(
      at + const Offset(0, 0.12),
      at - const Offset(0, 0.1),
      _stroke(const Color(0xFFD9443C), 0.13),
    );
    _grip(canvas, _coats[animal]!, at);
  }
  canvas.restore();
}

/// Down to a game of marbles.
void paintForestMarbles(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  paintForestFriend(
    canvas,
    animal,
    ground - Offset(0.46 * radius, 0),
    radius,
    special: special,
    pose: const ForestPose(
      face: 1,
      sitting: true,
      handR: Offset(0.96, -0.36),
      headTilt: 0.12,
      mood: ForestMood.gazing,
    ),
  );
  // a chalk ring, and one marble flicked at the rest
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  canvas.drawOval(
    Rect.fromCenter(
      center: const Offset(1.42, -0.1),
      width: 1.24,
      height: 0.44,
    ),
    _stroke(const Color(0xCCFFFFFF), 0.035),
  );
  for (final (x, y, c) in const [
    (1.4, -0.28, 0xFF35B36B),
    (1.66, -0.2, 0xFFFFC02E),
    (1.24, -0.14, 0xFFE8408A),
    (1.52, -0.06, 0xFF8A5BC0),
    (0.8, -0.1, 0xFF2F8FE0),
  ]) {
    final at = Offset(x, y);
    _oval(
      canvas,
      at + const Offset(0, 0.13),
      0.26,
      0.07,
      const Color(0x33000000),
    );
    canvas.drawCircle(at, 0.15, _fill(Color.lerp(Color(c), _ink, 0.35)!));
    canvas.drawCircle(at, 0.13, _fill(Color(c)));
    canvas.drawArc(
      Rect.fromCircle(center: at + const Offset(0.05, 0.02), radius: 0.08),
      1.2,
      2.4,
      false,
      _stroke(const Color(0xBBFFFFFF), 0.03),
    );
    canvas.drawCircle(
      at - const Offset(0.045, 0.055),
      0.03,
      _fill(Colors.white),
    );
  }
  canvas.restore();
}
