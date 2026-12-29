// Summer days and journeys, and the rest of the year's festivals.
part of 'forest_bodies.dart';

/// A castle with a flag, before the tide comes.
void paintForestBeach(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  _oval(c, const Offset(0, -0.02), 4.3, 0.8, const Color(0xFF3F9AB8));
  _oval(c, const Offset(0, 0.03), 4.24, 0.7, const Color(0xFFB4E2F5));
  _oval(c, const Offset(0, 0.07), 4.1, 0.6, const Color(0xFFD9B672));
  _oval(c, const Offset(0, 0.05), 4.0, 0.54, const Color(0xFFF3D99C));
  paintForestFriend(
    c,
    animal,
    const Offset(-0.72, 0.06),
    0.94,
    special: special,
    pose: const ForestPose(
      face: 1,
      sitting: true,
      handR: Offset(0.98, -0.62),
      headTilt: 0.08,
      tailLeft: true,
      mood: ForestMood.happy,
    ),
  );
  final hand = const Offset(-0.72, 0.06) + const Offset(0.98, -0.62) * 0.94;
  c.save();
  c.translate(hand.dx, hand.dy);
  c.rotate(-0.5);
  c.drawLine(
    const Offset(0, -0.1),
    const Offset(0, 0.3),
    _stroke(const Color(0xFF9A6A1E), 0.1),
  );
  c.drawLine(
    const Offset(0, -0.1),
    const Offset(0, 0.3),
    _stroke(const Color(0xFFF4C542), 0.065),
  );
  _shape(
    c,
    Path()
      ..moveTo(-0.13, 0.24)
      ..lineTo(0.13, 0.24)
      ..quadraticBezierTo(0.13, 0.48, 0, 0.56)
      ..quadraticBezierTo(-0.13, 0.48, -0.13, 0.24)
      ..close(),
    const Color(0xFFE2574C),
    line: 0.035,
  );
  c.restore();
  _grip(c, _coats[animal]!, hand);
  c.save();
  c.translate(1.32, 0.06);
  const sand = Color(0xFFE9C47C), dark = Color(0xFFA9803A);
  Path tower(double l, double r, double top, double b) {
    final p = Path()..moveTo(l, b);
    p.lineTo(l + 0.03, top);
    final n = ((r - l) / 0.16).round(), step = (r - l - 0.06) / (n * 2 - 1);
    for (var i = 0; i < n; i++) {
      final x = l + 0.03 + i * 2 * step;
      p
        ..lineTo(x, top - 0.1)
        ..lineTo(x + step, top - 0.1)
        ..lineTo(x + step, top);
      if (i < n - 1) p.lineTo(x + 2 * step, top);
    }
    return p
      ..lineTo(r, b)
      ..close();
  }

  c.drawLine(
    const Offset(0, -1.14),
    const Offset(0, -1.62),
    _stroke(const Color(0xFF7E5226), 0.04),
  );
  _shape(
    c,
    Path()
      ..moveTo(0.02, -1.6)
      ..lineTo(0.36, -1.48)
      ..lineTo(0.02, -1.34)
      ..close(),
    const Color(0xFFE2574C),
    line: 0.03,
  );
  _shape(c, tower(-0.28, 0.28, -1.06, 0.02), sand, edge: dark, line: 0.04);
  _shape(
    c,
    tower(-0.66, -0.2, -0.62, 0.06),
    const Color(0xFFF0D08E),
    edge: dark,
    line: 0.04,
  );
  _shape(
    c,
    tower(0.2, 0.66, -0.62, 0.06),
    const Color(0xFFF0D08E),
    edge: dark,
    line: 0.04,
  );
  c.drawPath(_box(-0.1, -0.3, 0.1, 0.05, 0.09), _fill(const Color(0xFF8A642A)));
  for (final x in [-0.43, 0.0, 0.43]) {
    c.drawCircle(
      Offset(x, x == 0 ? -0.72 : -0.4),
      0.05,
      _fill(const Color(0xFF8A642A)),
    );
  }
  c.restore();
});

/// Logs and flames standing at the origin, with a glow about them.
void _bonfire(Canvas c, double size) {
  c.save();
  c.scale(size);
  c.drawCircle(
    const Offset(0, -0.5),
    1.5,
    Paint()
      ..shader =
          const RadialGradient(
            colors: [Color(0x88FFC45A), Color(0x33FFA83A), Color(0x00FFA83A)],
            stops: [0, 0.5, 1],
          ).createShader(
            Rect.fromCircle(center: const Offset(0, -0.5), radius: 1.5),
          ),
  );
  for (final (x, size) in const [(-0.24, 1.7), (0.26, 1.6), (0.0, 2.5)]) {
    _flame(c, Offset(x, -0.1), size);
  }
  for (final s in [-1.0, 1.0]) {
    final a = Offset(-s * 0.52, 0.04), b = Offset(s * 0.44, -0.18);
    c.drawLine(a, b, _stroke(const Color(0xFF4A2E18), 0.24));
    c.drawLine(a, b, _stroke(const Color(0xFF8A5A2C), 0.18));
    c.drawCircle(a, 0.07, _fill(const Color(0xFFE0B478)));
  }
  c.restore();
}

/// Something sweet on a stick.
void paintForestCampfire(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  c.save();
  c.translate(-1.2, -0.1);
  _shape(
    c,
    Path()
      ..moveTo(-0.96, 0)
      ..lineTo(0.0, -1.86)
      ..lineTo(1.1, 0)
      ..close(),
    const Color(0xFF6B9A5A),
  );
  _shape(
    c,
    Path()
      ..moveTo(-0.96, 0)
      ..lineTo(0.0, -1.86)
      ..lineTo(-0.36, 0)
      ..close(),
    const Color(0xFF86B473),
    line: 0.03,
  );
  c.restore();
  const me = Offset(-0.5, 0);
  final side = _coats[animal]!.sideFace;
  paintForestFriend(
    c,
    animal,
    me,
    0.96,
    special: special,
    pose: ForestPose(
      face: 1,
      sitting: true,
      handR: Offset(side ? 0.98 : 0.9, side ? -1.0 : -0.7),
      headTilt: 0.06,
      tailLeft: true,
      mood: ForestMood.happy,
    ),
  );
  c.save();
  c.translate(1.44, 0);
  _bonfire(c, 0.8);
  c.restore();
  final hand = me + Offset(side ? 0.98 : 0.9, side ? -1.0 : -0.7) * 0.96;
  const tip = Offset(1.24, -1.18);
  c.drawLine(
    hand - const Offset(0.1, -0.06),
    tip,
    _stroke(const Color(0xFF6B431C), 0.055),
  );
  c.save();
  c.translate(tip.dx, tip.dy);
  c.rotate(-0.5);
  _shape(
    c,
    _box(-0.15, -0.11, 0.15, 0.11, 0.06),
    const Color(0xFFFFF8EC),
    edge: const Color(0xFFC98A4A),
  );
  c.restore();
  _grip(c, _coats[animal]!, hand);
});

/// Fields going by.
void paintForestTrainWindow(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final tall = -2.96 - _ears(animal) * 0.8;
  _oval(c, const Offset(0, 0.1), 4.0, 0.16, const Color(0x33000000));
  for (final x in [-1.2, 1.2]) {
    c.drawCircle(Offset(x, -0.1), 0.24, _fill(const Color(0xFF2A3038)));
    c.drawCircle(Offset(x, -0.1), 0.17, _fill(const Color(0xFF7C8D99)));
    c.drawCircle(Offset(x, -0.1), 0.06, _fill(const Color(0xFF2A3038)));
  }
  _shape(c, _box(-2.02, tall - 0.44, 2.02, -0.2, 0.2), const Color(0xFFB8403C));
  _shape(
    c,
    _box(-2.08, tall - 0.56, 2.08, tall - 0.32, 0.12),
    const Color(0xFF6B7480),
  );
  final hole = _box(-1.3, tall, 1.3, -0.86, 0.2);
  _looksOut(
    c,
    animal,
    special,
    hole,
    room: const Color(0xFFB9DCE8),
    floor: 0.06,
    size: 0.92,
    mood: ForestMood.happy,
  );
  c.save();
  c.clipPath(hole);
  c.drawPath(
    Path()
      ..moveTo(-1.3, tall + 0.9)
      ..lineTo(-0.5, tall)
      ..moveTo(-1.3, tall + 1.24)
      ..lineTo(-0.2, tall),
    _stroke(const Color(0x55FFFFFF), 0.09),
  );
  c.restore();
  c.drawPath(hole, _stroke(const Color(0xFF6B2422), 0.16));
  c.drawPath(hole, _stroke(const Color(0xFFF4E6C8), 0.1));
  c.drawLine(
    const Offset(-1.96, -0.54),
    const Offset(1.96, -0.54),
    _stroke(const Color(0xFFF4D68A), 0.1),
  );
  for (final (y, long) in const [(-1.4, 0.4), (-0.9, 0.5), (-2.2, 0.3)]) {
    c.drawLine(
      Offset(-2.3, y),
      Offset(-2.3 - long, y),
      _stroke(const Color(0x88FFFFFF), 0.045),
    );
  }
});

/// Two seats, four pedals, one song.
void paintForestTandem(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final coat = _coats[animal]!;
  c.scale(0.84);
  final half = coat.profile != null ? 1.3 : 1.06;
  const r = 0.52;
  final wheels = [Offset(-half - 0.62, -r), Offset(half + 0.7, -r)];
  final rear = Offset(-half, -0.5), front = Offset(half - 0.1, -0.5);
  _oval(
    c,
    const Offset(0.04, 0.04),
    half * 2 + 2.6,
    0.16,
    const Color(0x33000000),
  );
  for (final w in wheels) {
    c.drawCircle(w, r, _stroke(const Color(0xFF2A3038), 0.13));
    c.drawCircle(w, r - 0.07, _stroke(const Color(0xFFD5DEE4), 0.04));
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 6;
      final d = Offset(math.cos(a), math.sin(a)) * (r - 0.08);
      c.drawLine(w - d, w + d, _stroke(const Color(0x99D5DEE4), 0.02));
    }
  }
  final hub = [rear + const Offset(0.1, 0.12), front + const Offset(0.1, 0.12)];
  final seats = [
    rear + const Offset(-0.12, -0.5),
    front + const Offset(-0.12, -0.5),
  ];
  final bars = Offset(half + 0.62, -1.42);
  final frame = Path()
    ..moveTo(wheels[0].dx, wheels[0].dy)
    ..lineTo(hub[0].dx, hub[0].dy)
    ..lineTo(hub[1].dx, hub[1].dy)
    ..lineTo(bars.dx - 0.06, bars.dy + 0.3)
    ..moveTo(wheels[0].dx, wheels[0].dy)
    ..lineTo(seats[0].dx, seats[0].dy)
    ..lineTo(bars.dx - 0.06, bars.dy + 0.3)
    ..moveTo(hub[0].dx, hub[0].dy)
    ..lineTo(seats[0].dx, seats[0].dy)
    ..moveTo(hub[1].dx, hub[1].dy)
    ..lineTo(seats[1].dx, seats[1].dy)
    ..moveTo(wheels[1].dx, wheels[1].dy)
    ..lineTo(bars.dx, bars.dy);
  c.drawPath(frame, _stroke(const Color(0xFF2A6A6A), 0.13));
  c.drawPath(frame, _stroke(const Color(0xFF3FA08A), 0.085));
  _floating = true;
  for (final (who, at) in [
    (ForestParent.mum, rear),
    (ForestParent.dad, front),
  ]) {
    paintForestParent(
      who,
      () => paintForestFriend(
        c,
        animal,
        Offset(at.dx - 0.1, -0.36),
        0.94 * _parentSize(animal, who),
        special: _parentSpecial(animal, who, special),
        pose: const ForestPose(
          stepping: true,
          turn: 1,
          handL: Offset(0.72, -0.98),
          handR: Offset(0.76, -1.02),
          footL: Offset(0.36, -0.02),
          footR: Offset(0.1, -0.22),
          lean: 0.04,
          mood: ForestMood.happy,
        ),
      ),
    );
  }
  _floating = false;
  for (final x in [rear.dx + 0.64, front.dx + 0.64]) {
    c.drawLine(
      Offset(x - 0.1, -1.32),
      Offset(x + 0.12, -1.38),
      _stroke(const Color(0xFF2A3038), 0.13),
    );
  }
  for (final at in hub) {
    c.drawCircle(at, 0.13, _stroke(const Color(0xFFD5DEE4), 0.05));
  }
});

/// Nearly home, and somebody has nodded off in the back.
void paintForestNightDrive(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final tall = -2.86 - _ears(animal) * 0.7;
  c.drawPath(
    _box(-2.1, tall - 0.42, 2.1, 0.3, 0.3),
    _fill(const Color(0xFF1E2F4F)),
  );
  for (final (x, y, r) in [
    (-1.8, tall - 0.1, 0.04), (-1.86, -1.7, 0.035), (1.9, -1.9, 0.04), //
    (-1.0, tall - 0.24, 0.03), (0.4, tall - 0.22, 0.04),
    (1.86, -1.3, 0.03),
  ]) {
    c.drawCircle(Offset(x, y), r, _fill(const Color(0xFFFFF2B8)));
  }
  c.drawCircle(Offset(1.68, tall + 0.02), 0.22, _fill(const Color(0xFFF6E6B0)));
  c.drawCircle(Offset(1.58, tall - 0.05), 0.19, _fill(const Color(0xFF1E2F4F)));
  _shape(
    c,
    Path()
      ..moveTo(-1.62, -0.9)
      ..lineTo(-1.34, tall + 0.1)
      ..quadraticBezierTo(0, tall - 0.16, 1.34, tall + 0.1)
      ..lineTo(1.62, -0.9)
      ..close(),
    const Color(0xFF4E9A8C),
  );
  final glass = Path()
    ..moveTo(-1.44, -0.94)
    ..lineTo(-1.2, tall + 0.26)
    ..quadraticBezierTo(0, tall + 0.06, 1.2, tall + 0.26)
    ..lineTo(1.44, -0.94)
    ..close();
  c.drawPath(glass, _fill(const Color(0xFF36527A)));
  c.save();
  c.clipPath(glass);
  _floating = true;
  final side = _coats[animal]!.sideFace;
  _child(
    c,
    animal,
    special,
    Offset(side ? 0.86 : 0.66, -0.56),
    size: 0.84,
    ForestPose(face: 1, sitting: true, calm: true, headTilt: 0.16),
  );
  paintForestFriend(
    c,
    animal,
    Offset(side ? -0.72 : -0.5, -0.36),
    0.72,
    special: special,
    pose: ForestPose(face: 1, headTilt: 0.03, mood: ForestMood.happy),
  );
  _floating = false;
  c.restore();
  final wheel = Offset(side ? -0.36 : -0.5, -0.88);
  c.save();
  c.clipPath(glass);
  c.drawArc(
    Rect.fromCenter(center: wheel, width: 0.7, height: 0.5),
    math.pi,
    math.pi,
    false,
    _stroke(const Color(0xFF20262E), 0.1),
  );
  c.restore();
  if (!side) {
    for (final s in [-1.0, 1.0]) {
      _grip(c, _coats[animal]!, wheel + Offset(s * 0.32, -0.12));
    }
  }
  _shape(c, _box(-1.8, -1.0, 1.8, -0.14, 0.24), const Color(0xFF5FB3A2));
  for (final x in [-1.3, 1.3]) {
    _shape(
      c,
      _box(x - 0.24, -0.26, x + 0.24, 0.12, 0.08),
      const Color(0xFF20262E),
    );
  }
  _shape(c, _box(-1.86, -0.34, 1.86, -0.12, 0.1), const Color(0xFFD5DEE4));
  c.drawPath(
    _box(-0.6, -0.72, 0.6, -0.46, 0.08),
    _fill(const Color(0xFF2F6A60)),
  );
  for (final x in [-0.4, -0.2, 0.0, 0.2, 0.4]) {
    c.drawLine(
      Offset(x, -0.68),
      Offset(x, -0.5),
      _stroke(const Color(0xFFD5DEE4), 0.035),
    );
  }
  for (final x in [-1.24, 1.24]) {
    c.drawCircle(
      Offset(x, -0.62),
      0.62,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xAAFFF2B8), Color(0x00FFF2B8)],
        ).createShader(Rect.fromCircle(center: Offset(x, -0.62), radius: 0.62)),
    );
    c.drawCircle(Offset(x, -0.62), 0.24, _fill(const Color(0xFF2F6A60)));
    c.drawCircle(Offset(x, -0.62), 0.2, _fill(const Color(0xFFFFF6CF)));
  }
  paintZs(
    c,
    Offset(side ? 0.5 : 0.98, tall + 0.62),
    0.5,
    color: const Color(0xFFF4FCFF),
  );
});

// ---- festivals

/// Round the fire at Lohri, with popcorn to throw in.
void paintForestLohri(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace;
  final me = Offset(side ? -0.9 : -0.76, 0);
  final hand = Offset(1.04, side ? -1.16 : -1.2);
  c.save();
  c.translate(1.28, 0);
  _bonfire(c, 1.08);
  c.restore();
  paintForestDressed(
    ForestOutfit.winter,
    () => paintForestFriend(
      c,
      animal,
      me,
      0.96,
      special: special,
      pose: ForestPose(
        face: 1,
        handL: Offset(-0.94, side ? -1.2 : -1.36),
        handR: hand,
        footL: const Offset(-0.38, -0.24),
        lean: 0.03,
        tailLeft: true,
        mood: ForestMood.laugh,
      ),
    ),
  );
  for (final (x, y) in const [
    (0.5, -1.62), (0.76, -1.84), (1.02, -1.7), (1.22, -1.96), //
    (0.94, -2.12), (1.44, -1.66), (1.6, -2.06),
  ]) {
    for (final d in const [
      Offset(-0.045, 0),
      Offset(0.045, 0.01),
      Offset(0, -0.055),
    ]) {
      c.drawCircle(Offset(x, y) + d, 0.062, _fill(const Color(0xFFFFF8E2)));
    }
    c.drawCircle(Offset(x, y), 0.03, _fill(const Color(0xFFF2B63A)));
  }
});

/// The pot boils over at Pongal, which is the whole idea.
void paintForestPongal(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace;
  c.save();
  c.translate(1.22, 0);
  // sugar cane, tied at the top
  for (final s in [-1.0, 1.0]) {
    final foot = Offset(s * 0.74, 0), top = Offset(s * 0.1, -2.7);
    c.drawLine(foot, top, _stroke(const Color(0xFF5A3A5A), 0.13));
    c.drawLine(foot, top, _stroke(const Color(0xFF8E5A86), 0.085));
    for (var i = 1; i < 7; i++) {
      final at = Offset.lerp(foot, top, i / 7)!;
      c.drawLine(
        at - const Offset(0.05, 0),
        at + const Offset(0.05, 0),
        _stroke(const Color(0xFFE6D3A0), 0.035),
      );
    }
    for (final (dx, dy) in const [(0.7, 0.24), (0.52, -0.24), (0.16, -0.5)]) {
      paintLeaf(
        c,
        Offset(0, -2.66),
        Offset(s * dx, -2.66 + dy),
        color: const Color(0xFF6DAA5A),
      );
    }
  }
  for (final x in [-0.34, 0.34]) {
    _shape(
      c,
      _box(x - 0.14, -0.24, x + 0.14, 0.02, 0.03),
      const Color(0xFFB4562E),
    );
  }
  for (final x in [-0.12, 0.1]) {
    _flame(c, Offset(x, 0.0), 0.62);
  }
  final pot = Path()
    ..moveTo(-0.3, -1.0)
    ..cubicTo(-0.74, -0.86, -0.66, -0.24, -0.3, -0.22)
    ..lineTo(0.3, -0.22)
    ..cubicTo(0.66, -0.24, 0.74, -0.86, 0.3, -1.0)
    ..close();
  _shape(c, pot, const Color(0xFFC8743A));
  c.save();
  c.clipPath(pot);
  c.drawPath(
    Path()
      ..moveTo(-0.7, -0.66)
      ..quadraticBezierTo(0, -0.5, 0.7, -0.66),
    _stroke(const Color(0xFFF6D36B), 0.08),
  );
  for (final x in [-0.36, -0.12, 0.12, 0.36]) {
    c.drawCircle(Offset(x, -0.4), 0.045, _fill(const Color(0xFFFFF6E4)));
  }
  c.restore();
  // milk over the rim
  final foam = Path()
    ..moveTo(-0.4, -1.0)
    ..cubicTo(-0.48, -1.3, -0.16, -1.36, -0.08, -1.24)
    ..cubicTo(0.02, -1.42, 0.3, -1.34, 0.28, -1.2)
    ..cubicTo(0.5, -1.2, 0.46, -0.96, 0.44, -0.8)
    ..quadraticBezierTo(0.36, -0.66, 0.28, -0.88)
    ..quadraticBezierTo(0.1, -0.84, 0.04, -0.9)
    ..quadraticBezierTo(-0.08, -0.5, -0.18, -0.88)
    ..quadraticBezierTo(-0.36, -0.7, -0.4, -1.0)
    ..close();
  _shape(
    c,
    foam,
    const Color(0xFFFFFDF6),
    edge: const Color(0xFFC9B99A),
    line: 0.04,
  );
  c.restore();
  paintForestFriend(
    c,
    animal,
    Offset(side ? -1.0 : -0.8, 0),
    0.96,
    special: special,
    pose: ForestPose(
      face: 1,
      handL: Offset(-1.02, side ? -1.3 : -1.5),
      handR: Offset(1.0, side ? -1.2 : -1.46),
      headTilt: 0.05,
      tailLeft: true,
      mood: ForestMood.laugh,
    ),
  );
});

/// A carpet of petals at the door for Onam.
void paintForestOnam(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace;
  paintForestFriend(
    c,
    animal,
    Offset(side ? -0.3 : 0, -0.3),
    0.96,
    special: special,
    pose: ForestPose(
      face: 1,
      handL: side ? _flip(_pawsAtRest) : ForestPose.namaste.handL,
      handR: side ? const Offset(0.86, -1.06) : ForestPose.namaste.handR,
      headDrop: 0.05,
      calm: true,
    ),
  );
  c.save();
  c.translate(0, 0.08);
  c.scale(1, 0.3);
  c.drawCircle(Offset.zero, 1.72, _fill(const Color(0xFF3E6B3A)));
  for (final (r, n, size, col) in const [
    (1.52, 30, 0.19, 0xFFF08A24),
    (1.24, 26, 0.18, 0xFFFFD94A),
    (0.96, 20, 0.18, 0xFFE2476A),
    (0.68, 14, 0.18, 0xFFFFFBF0),
    (0.4, 9, 0.17, 0xFF9250C8),
  ]) {
    c.drawCircle(
      Offset.zero,
      r + 0.1,
      _fill(Color.lerp(Color(col), _ink, 0.2)!),
    );
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n;
      c.drawCircle(
        Offset(math.cos(a), math.sin(a)) * r,
        size,
        _fill(
          i.isEven ? Color(col) : Color.lerp(Color(col), Colors.white, 0.18)!,
        ),
      );
    }
  }
  c.drawCircle(Offset.zero, 0.24, _fill(const Color(0xFFFFC02E)));
  c.restore();
});

/// A thali for Raksha Bandhan: the rakhi, a lamp and sweets.
void paintForestRakhiSweets(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  _holding(
    c,
    animal,
    Offset.zero,
    1,
    special: special,
    grip: const Offset(0.56, 0.08),
    (c, side) {
      _oval(c, const Offset(0, 0.08), 1.3, 0.42, const Color(0xFF9A6A1E));
      _oval(c, const Offset(0, 0.05), 1.24, 0.37, const Color(0xFFE9BE5A));
      _oval(c, const Offset(0, 0.06), 1.06, 0.28, const Color(0xFFF9DE94));
      for (final (x, y) in const [
        (-0.42, 0.02),
        (-0.2, 0.04),
        (-0.31, -0.13),
      ]) {
        c.drawCircle(Offset(x, y), 0.125, _fill(const Color(0xFFB5641E)));
        c.drawCircle(
          Offset(x - 0.01, y - 0.01),
          0.1,
          _fill(const Color(0xFFF2A541)),
        );
      }
      paintDiya(c, const Offset(0.38, 0.0), 0.5);
      c.drawPath(
        Path()
          ..moveTo(-0.16, 0.13)
          ..quadraticBezierTo(0.06, 0.02, 0.26, 0.15),
        _stroke(const Color(0xFFD9443C), 0.045),
      );
      _marigold(c, const Offset(0.06, 0.06), 0.13, true);
      c.drawCircle(
        const Offset(0.06, 0.06),
        0.05,
        _fill(const Color(0xFFD9443C)),
      );
    },
  );
});

/// Eight candles, and the one that lights them.
void paintForestHanukkah(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace;
  final x = side ? 1.02 : 1.36;
  paintForestFriend(
    c,
    animal,
    Offset(side ? -0.96 : -0.62, 0),
    1,
    special: special,
    pose: const ForestPose(
      face: 1,
      handL: Offset(-0.2, -0.7),
      handR: Offset(0.2, -0.7),
      headTilt: 0.07,
      tailLeft: true,
      mood: ForestMood.happy,
    ),
  );
  c.save();
  c.translate(x, 0);
  _oval(c, const Offset(0, 0.04), 1.4, 0.14, const Color(0x33000000));
  for (final s in [-1.0, 1.0]) {
    c.drawLine(
      Offset(s * 0.5, -0.5),
      Offset(s * 0.5, 0.02),
      _stroke(const Color(0xFF7E5226), 0.13),
    );
  }
  _shape(c, _box(-0.74, -0.62, 0.74, -0.46, 0.05), const Color(0xFFC08A4A));
  c.translate(0, -0.62);
  c.drawCircle(
    const Offset(0, -1.0),
    1.0,
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x77FFD76A), Color(0x00FFC04A)],
      ).createShader(Rect.fromCircle(center: const Offset(0, -1.0), radius: 1)),
  );
  final arms = Path()
    ..moveTo(0, -0.06)
    ..lineTo(0, -0.9);
  for (var i = 1; i <= 4; i++) {
    final w = i * 0.17;
    arms
      ..moveTo(-w, -0.74)
      ..cubicTo(-w, -0.74 + w * 1.0, w, -0.74 + w * 1.0, w, -0.74);
  }
  c.drawPath(arms, _stroke(const Color(0xFF9A6A1E), 0.085));
  c.drawPath(arms, _stroke(const Color(0xFFF0C552), 0.05));
  _shape(
    c,
    _box(-0.26, -0.1, 0.26, 0.0, 0.05),
    const Color(0xFFF0C552),
    edge: const Color(0xFF9A6A1E),
    line: 0.035,
  );
  for (var i = -4; i <= 4; i++) {
    final at = Offset(i * 0.17, i == 0 ? -0.9 : -0.74);
    c.drawLine(
      at,
      at - const Offset(0, 0.26),
      _stroke(Color(i.isEven ? 0xFF5FA8D8 : 0xFFFDFEFE), 0.075)
        ..strokeCap = StrokeCap.butt,
    );
    _flame(c, at - const Offset(0, 0.26), 0.42);
  }
  c.restore();
});

/// Eggs found, eggs painted.
void paintForestEaster(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  _holding(
    c,
    animal,
    Offset.zero,
    1,
    special: special,
    grip: const Offset(0.5, 0.06),
    (c, side) {
      for (final (x, y, a, col, band) in const [
        (-0.28, -0.14, -0.3, 0xFF8FC7E8, 0xFFFFF6E4),
        (0.28, -0.14, 0.3, 0xFFB79AE8, 0xFFFFE08A),
        (0.0, -0.2, 0.0, 0xFFF7A1B5, 0xFFFFF6E4),
      ]) {
        c.save();
        c.translate(x, y);
        c.rotate(a);
        final egg = Path()
          ..moveTo(0, -0.3)
          ..cubicTo(0.22, -0.3, 0.3, 0.22, 0, 0.22)
          ..cubicTo(-0.3, 0.22, -0.22, -0.3, 0, -0.3)
          ..close();
        _shape(c, egg, Color(col), line: 0.04);
        c.save();
        c.clipPath(egg);
        final zig = Path()..moveTo(-0.3, -0.1);
        for (var i = 1; i < 9; i++) {
          zig.lineTo(-0.3 + i * 0.075, i.isEven ? -0.1 : -0.02);
        }
        c.drawPath(zig, _stroke(Color(band), 0.04));
        c.restore();
        c.restore();
      }
      _basket(c);
      _oval(c, const Offset(-0.1, -0.06), 0.2, 0.13, const Color(0xFFE2574C));
      _oval(c, const Offset(0.1, -0.06), 0.2, 0.13, const Color(0xFFE2574C));
      c.drawCircle(
        const Offset(0, -0.06),
        0.055,
        _fill(const Color(0xFFB03A32)),
      );
    },
  );
  for (final (x, col) in const [(-1.36, 0xFFFFCF4A), (1.4, 0xFFF7A1B5)]) {
    paintFlower(c, Offset(x, -0.18), 0.6, color: Color(col));
  }
});

/// A pointed hat and a pumpkin with a candle in it.
void paintForestHalloween(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  paintForestDressed(
    ForestOutfit.witch,
    () => _holding(
      c,
      animal,
      Offset.zero,
      1,
      special: special,
      grip: const Offset(0.46, 0.04),
      (c, side) {
        const skin = Color(0xFFF08A24), dark = Color(0xFFA8520E);
        c.drawLine(
          const Offset(0, -0.32),
          const Offset(0.06, -0.5),
          _stroke(const Color(0xFF4C7A3A), 0.1),
        );
        for (final (x, w) in const [
          (-0.28, 0.44),
          (0.28, 0.44),
          (-0.12, 0.44),
          (0.12, 0.44),
          (0.0, 0.36),
        ]) {
          _oval(c, Offset(x, -0.04), w + 0.04, 0.68, dark);
          _oval(c, Offset(x, -0.04), w, 0.64, skin);
        }
        const glow = Color(0xFFFFE27A);
        for (final s in [-1.0, 1.0]) {
          c.drawPath(
            Path()
              ..moveTo(s * 0.26, -0.06)
              ..lineTo(s * 0.08, -0.06)
              ..lineTo(s * 0.17, -0.22)
              ..close(),
            _fill(glow),
          );
        }
        c.drawPath(
          Path()
            ..moveTo(-0.28, 0.04)
            ..quadraticBezierTo(0, 0.14, 0.28, 0.04)
            ..quadraticBezierTo(0.16, 0.26, 0, 0.24)
            ..quadraticBezierTo(-0.16, 0.26, -0.28, 0.04)
            ..close(),
          _fill(glow),
        );
        c.drawRect(const Rect.fromLTRB(-0.06, 0.06, 0.05, 0.13), _fill(skin));
      },
    ),
  );
});
