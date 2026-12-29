// Little troubles, small kindnesses, and missing someone who is far away.
part of 'forest_bodies.dart';

/// The back of the bus, going.
void paintForestMissedBus(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  c.save();
  c.translate(1.36, -0.06);
  _oval(c, const Offset(0, 0.06), 1.5, 0.18, const Color(0x33000000));
  for (final s in [-1.0, 1.0]) {
    _shape(
      c,
      _box(s * 0.44 - 0.12, -0.2, s * 0.44 + 0.12, 0.08, 0.05),
      const Color(0xFF3A3F48),
    );
  }
  _shape(c, _box(-0.68, -2.0, 0.68, -0.12, 0.16), const Color(0xFFE8A62E));
  _shape(c, _box(-0.5, -1.72, 0.5, -1.02, 0.1), const Color(0xFFBFE4F2));
  c.drawLine(
    const Offset(-0.3, -1.12),
    const Offset(0.02, -1.62),
    _stroke(const Color(0x99FFFFFF), 0.09),
  );
  _shape(c, _box(-0.3, -0.76, 0.3, -0.56, 0.03), const Color(0xFFFFF6E4));
  for (final s in [-1.0, 1.0]) {
    c.drawCircle(Offset(s * 0.5, -0.66), 0.1, _fill(const Color(0xFFD9362E)));
  }
  c.drawLine(
    const Offset(-0.6, -0.3),
    const Offset(0.6, -0.3),
    _stroke(const Color(0xFF9A6A1E), 0.09),
  );
  c.restore();
  for (final (x, y, r) in const [
    (0.62, -0.16, 0.15),
    (0.38, -0.2, 0.11),
    (0.2, -0.1, 0.08),
  ]) {
    c.drawCircle(Offset(x, y), r, _fill(const Color(0xCCD8DEE2)));
  }
  paintForestFriend(
    c,
    animal,
    const Offset(-0.86, 0),
    0.84,
    special: special,
    pose: const ForestPose(
      stepping: true,
      turn: 1,
      handL: Offset(0.74, -1.1),
      handR: Offset(0.96, -1.4),
      footL: Offset(-0.72, -0.4),
      footR: Offset(0.52, -0.2),
      lean: 0.12,
      hop: 0.14,
      mood: ForestMood.wide,
    ),
  );
});

/// The cone is still here. The ice cream is not.
void paintForestDroppedIceCream(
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
    mood: ForestMood.teary,
    grip: const Offset(0.17, 0.02),
    size: 1.25,
    (c, side) {
      final cone = Path()
        ..moveTo(-0.22, -0.22)
        ..lineTo(0.22, -0.22)
        ..lineTo(0, 0.42)
        ..close();
      _shape(c, cone, const Color(0xFFE6AE62));
      c.save();
      c.clipPath(cone);
      for (var i = -3; i < 4; i++) {
        for (final s in [-1.0, 1.0]) {
          c.drawLine(
            Offset(i * 0.12, -0.3),
            Offset(i * 0.12 + s * 0.4, 0.5),
            _stroke(const Color(0xFFB9803A), 0.022),
          );
        }
      }
      c.restore();
      _oval(c, const Offset(0, -0.22), 0.5, 0.13, const Color(0xFFB9803A));
      _oval(c, const Offset(0, -0.22), 0.42, 0.08, const Color(0xFF8A5A26));
    },
  );
  c.save();
  c.translate(1.42, -0.02);
  _oval(c, const Offset(0, 0.03), 1.0, 0.24, const Color(0xFFD97A94));
  _oval(c, const Offset(0, 0.0), 0.96, 0.2, const Color(0xFFF7B8CC));
  final scoop = Path()
    ..moveTo(-0.32, 0.0)
    ..cubicTo(-0.4, -0.5, 0.4, -0.5, 0.32, 0.0)
    ..close();
  _shape(c, scoop, const Color(0xFFF7B8CC));
  _oval(c, const Offset(-0.1, -0.24), 0.16, 0.1, const Color(0x88FFFFFF));
  c.drawCircle(const Offset(0.08, -0.4), 0.08, _fill(const Color(0xFFD9443C)));
  c.restore();
});

/// It was only going to be one row.
void paintForestTangled(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final coat = _coats[animal]!, side = coat.sideFace;
  final (wool, trim) = _wool(animal);
  paintForestFriend(
    c,
    animal,
    Offset.zero,
    1,
    special: special,
    pose: ForestPose(
      face: 1,
      sitting: true,
      handL: Offset(-0.86, side ? -0.9 : -0.72),
      handR: Offset(0.86, side ? -0.9 : -0.72),
      headTilt: 0.08,
      mood: ForestMood.wide,
    ),
  );
  const ball = Offset(1.56, -0.26);
  final loops = Path();
  final x = coat.profile == null ? 0.0 : coat.profile!.body.dx * 0.4;
  final y = coat.profile == null ? -0.56 : -0.62;
  for (final (dx, dy, w, h) in const [
    (0.0, 0.0, 1.5, 0.5),
    (0.04, 0.2, 1.34, 0.46),
    (-0.04, -0.14, 1.2, 0.4),
  ]) {
    loops.addArc(
      Rect.fromCenter(
        center: Offset(x + dx, y + dy - 0.1),
        width: w,
        height: h,
      ),
      0,
      math.pi,
    );
  }
  loops
    ..moveTo(x + 0.66, y + 0.12)
    ..cubicTo(1.1, -0.1, 0.8, 0.14, ball.dx, 0.0)
    ..moveTo(x - 0.74, y - 0.1)
    ..cubicTo(-1.4, -0.5, -1.3, -0.1, -0.9, 0.02)
    ..cubicTo(-0.6, 0.1, -0.7, -0.12, -1.3, 0.04);
  c.drawPath(loops, _stroke(Color.lerp(wool, _ink, 0.4)!, 0.095));
  c.drawPath(loops, _stroke(wool, 0.06));
  // one end over the top of the head
  final head = _headAt(coat, const ForestPose(sitting: true, face: 1));
  final (crown, size) = _crown(animal, special);
  c.save();
  c.translate(
    head.dx + crown.dx * coat.headScale,
    head.dy + crown.dy * coat.headScale,
  );
  c.scale(size);
  final curl = Path()
    ..moveTo(-0.5, 0.24)
    ..cubicTo(-0.3, -0.16, 0.2, -0.12, 0.1, 0.02)
    ..cubicTo(0.0, 0.1, -0.06, -0.24, 0.3, -0.06)
    ..quadraticBezierTo(0.5, 0.06, 0.52, 0.3);
  c.drawPath(curl, _stroke(Color.lerp(wool, _ink, 0.4)!, 0.095));
  c.drawPath(curl, _stroke(wool, 0.06));
  c.restore();
  c.drawCircle(ball, 0.29, _fill(Color.lerp(wool, _ink, 0.35)!));
  c.drawCircle(ball, 0.26, _fill(wool));
  c.save();
  c.clipPath(Path()..addOval(Rect.fromCircle(center: ball, radius: 0.26)));
  for (final d in [0.14, 0.24, 0.34]) {
    c.drawCircle(
      ball + const Offset(-0.32, -0.2),
      0.12 + d,
      _stroke(Color.lerp(wool, trim, 0.7)!, 0.025),
    );
  }
  c.restore();
});

/// Only a minute too long.
void paintForestBurntToast(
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
    mood: ForestMood.sad,
    grip: const Offset(0.5, 0.14),
    (c, side) {
      for (final (x, y) in const [
        (-0.18, -0.46),
        (0.04, -0.54),
        (0.24, -0.46),
      ]) {
        c.drawPath(
          Path()
            ..moveTo(x, y)
            ..cubicTo(x - 0.16, y - 0.08, x + 0.16, y - 0.13, x, y - 0.22),
          _stroke(const Color(0xAA5A5F66), 0.06),
        );
      }
      final toast = Path()
        ..moveTo(-0.26, 0.1)
        ..lineTo(-0.26, -0.2)
        ..cubicTo(-0.44, -0.24, -0.38, -0.46, -0.16, -0.44)
        ..lineTo(0.16, -0.44)
        ..cubicTo(0.38, -0.46, 0.44, -0.24, 0.26, -0.2)
        ..lineTo(0.26, 0.1)
        ..close();
      _shape(c, toast, const Color(0xFF9A6A3E), edge: const Color(0xFFE2B878));
      c.save();
      c.scale(0.8);
      c.translate(0, -0.05);
      c.drawPath(toast, _fill(const Color(0xFF33261F)));
      c.restore();
      for (final (x, y) in const [(-0.1, -0.24), (0.1, -0.12), (0.06, -0.3)]) {
        c.drawCircle(Offset(x, y), 0.03, _fill(const Color(0xFF6B5142)));
      }
      _oval(c, const Offset(0, 0.15), 1.12, 0.26, const Color(0xFF8FA6B8));
      _oval(c, const Offset(0, 0.13), 1.06, 0.2, const Color(0xFFF6FAFC));
      _oval(c, const Offset(0, 0.13), 0.7, 0.1, const Color(0xFFDDE8EF));
    },
  );
});

void _sock(Canvas c, Color wool, Color trim) {
  final foot = Path()
    ..moveTo(-0.17, 0)
    ..lineTo(0.17, 0)
    ..lineTo(0.17, 0.42)
    ..cubicTo(0.2, 0.54, 0.46, 0.52, 0.48, 0.7)
    ..cubicTo(0.48, 0.86, 0.1, 0.88, -0.06, 0.76)
    ..cubicTo(-0.2, 0.64, -0.17, 0.4, -0.17, 0)
    ..close();
  _shape(c, foot, wool);
  c.save();
  c.clipPath(foot);
  for (final y in [0.2, 0.38]) {
    c.drawLine(Offset(-0.3, y), Offset(0.3, y), _stroke(trim, 0.08));
  }
  c.drawCircle(const Offset(0.5, 0.74), 0.17, _fill(trim));
  c.drawCircle(const Offset(-0.14, 0.76), 0.14, _fill(trim));
  c.restore();
  _shape(c, _box(-0.2, -0.08, 0.2, 0.08, 0.05), trim);
}

/// There were two of these this morning.
void paintForestOneSock(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final (wool, trim) = _wool(animal);
  _raised(c, animal, Offset.zero, 1, special, mood: ForestMood.thinking, (
    c,
    hand,
  ) {
    c.save();
    c.translate(hand.dx + 0.04, hand.dy + 0.02);
    _sock(c, wool, trim);
    c.restore();
  });
  final ask = Path()
    ..moveTo(-1.52, -2.9)
    ..cubicTo(-1.5, -3.24, -1.02, -3.18, -1.1, -2.86)
    ..cubicTo(-1.14, -2.7, -1.32, -2.72, -1.3, -2.48);
  c.drawPath(ask, _stroke(const Color(0xFFF6D36B), 0.13));
  c.drawCircle(const Offset(-1.3, -2.22), 0.08, _fill(const Color(0xFFF6D36B)));
});

/// One per cent, and the charger is upstairs.
void paintForestOnePercent(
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
    mood: ForestMood.wide,
    grip: const Offset(0.34, 0.08),
    size: 1.25,
    (c, side) {
      _shape(c, _box(-0.29, -0.5, 0.29, 0.42, 0.09), const Color(0xFF39424E));
      c.drawPath(
        _box(-0.24, -0.43, 0.24, 0.35, 0.05),
        _fill(const Color(0xFFFDF6EC)),
      );
      const red = Color(0xFFD9362E);
      c.drawPath(_box(-0.17, -0.3, 0.13, -0.12, 0.04), _stroke(_ink, 0.035));
      c.drawRect(const Rect.fromLTRB(0.15, -0.25, 0.19, -0.17), _fill(_ink));
      c.drawRect(const Rect.fromLTRB(-0.14, -0.27, -0.08, -0.15), _fill(red));
      final p = _stroke(red, 0.05);
      c.drawPath(
        Path()
          ..moveTo(-0.17, 0.05)
          ..lineTo(-0.1, 0.0)
          ..lineTo(-0.1, 0.23),
        p,
      );
      c.drawLine(const Offset(0.16, 0.0), const Offset(0.02, 0.23), p);
      c.drawCircle(const Offset(0.03, 0.05), 0.035, _stroke(red, 0.03));
      c.drawCircle(const Offset(0.15, 0.18), 0.035, _stroke(red, 0.03));
    },
  );
});

// ---- small kindnesses

/// Sorry, with the heart mended.
void paintForestSorry(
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
    mood: ForestMood.sad,
    grip: const Offset(0.44, 0.06),
    (c, side) {
      _shape(
        c,
        _box(-0.46, -0.42, 0.46, 0.28, 0.05),
        const Color(0xFFFFFBF0),
        edge: const Color(0xFFC9B48C),
      );
      _heart(c, const Offset(0, -0.04), 0.6);
      c.drawPath(
        Path()
          ..moveTo(0.0, -0.2)
          ..lineTo(0.05, -0.1)
          ..lineTo(-0.05, -0.02)
          ..lineTo(0.03, 0.08)
          ..lineTo(0, 0.2),
        _stroke(const Color(0xFF9A2F48), 0.035),
      );
      for (final (y, a) in const [(-0.1, 0.4), (0.06, -0.3)]) {
        c.save();
        c.translate(0, y);
        c.rotate(a);
        _shape(
          c,
          _box(-0.15, -0.045, 0.15, 0.045, 0.04),
          const Color(0xFFF2C9A0),
          line: 0.025,
        );
        c.restore();
      }
    },
  );
});

void _envelope(Canvas c, Offset at, double size, {double turn = 0}) {
  c.save();
  c.translate(at.dx, at.dy);
  c.rotate(turn);
  c.scale(size);
  _shape(
    c,
    _box(-0.5, -0.32, 0.5, 0.32, 0.05),
    const Color(0xFFFFF8E8),
    edge: const Color(0xFFB99C6A),
  );
  c.drawPath(
    Path()
      ..moveTo(-0.48, 0.28)
      ..lineTo(-0.1, -0.02)
      ..moveTo(0.48, 0.28)
      ..lineTo(0.1, -0.02)
      ..moveTo(-0.48, -0.29)
      ..lineTo(0, 0.08)
      ..lineTo(0.48, -0.29),
    _stroke(const Color(0xFFD3BC8E), 0.035),
  );
  _heart(c, const Offset(0, 0.04), 0.24, color: const Color(0xFFD9443C));
  c.restore();
}

/// A note to say thank you.
void paintForestThankYou(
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
    grip: const Offset(0.46, 0.06),
    (c, side) => _envelope(c, const Offset(0, -0.06), 1),
  );
  for (final (x, y, size) in const [
    (-1.36, -1.5, 0.22),
    (1.36, -1.7, 0.26),
    (1.56, -1.24, 0.15),
  ]) {
    _heart(c, Offset(x, y), size, turn: x * 0.15);
  }
});

/// Room for two, if the bigger one gets a wet shoulder.
void paintForestOneUmbrella(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final coat = _coats[animal]!;
  const hand = Offset(0.92, -1.0);
  const me = Offset(-0.72, 0);
  final top = Offset(0.42, -3.5 - _ears(animal));
  paintRain(
    c,
    Rect.fromLTRB(-2.2, top.dy + 0.1, 2.3, -0.02),
    1,
    dry: Rect.fromLTRB(-1.2, top.dy, 2.0, 0.1),
  );
  paintUmbrella(
    c,
    top,
    me + hand + const Offset(0.02, 0.26),
    color: const Color(0xFF3F8FB8),
  );
  paintForestFriend(
    c,
    animal,
    me,
    0.92,
    special: special,
    pose: ForestPose(
      face: -1,
      handR: hand / 0.92,
      headTilt: 0.06,
      tailLeft: true,
      mood: ForestMood.happy,
    ),
  );
  _child(
    c,
    animal,
    special,
    const Offset(1.12, 0),
    size: 1.2,
    const ForestPose(
      face: 1,
      handL: Offset(-0.2, -0.7),
      handR: Offset(0.2, -0.7),
      headTilt: -0.08,
      mood: ForestMood.happy,
    ),
  );
  _grip(c, coat, me + hand);
});

/// There, there.
void paintForestWipingATear(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace;
  final me = Offset(side ? -1.06 : -0.86, 0);
  final little = Offset(side ? 1.2 : 1.04, 0);
  const pose = ForestPose(
    face: -1,
    sitting: true,
    handL: Offset(-0.3, -0.5),
    handR: Offset(0.3, -0.5),
    headTilt: 0.05,
    mood: ForestMood.teary,
  );
  const size = 1.3;
  final cheek = _asBaby(() {
    final coat = _coatOf(animal);
    return _headAt(coat, pose) + Offset(-0.74 * coat.headScale, 0.62);
  });
  final to =
      little + (side ? const Offset(-1.18, -0.94) : cheek * size * _babySize);
  paintForestFriend(
    c,
    animal,
    me,
    0.95,
    special: special,
    pose: ForestPose(
      face: 1,
      sitting: true,
      handL: const Offset(-0.34, -0.48),
      headTilt: 0.12,
      tailLeft: true,
      mood: side ? ForestMood.happy : ForestMood.plain,
      handR: (to - me) / 0.95,
      calm: !side,
    ),
  );
  _child(c, animal, special, little, size: size, pose);
  paintHanky(c, to, 0.72);
  _grip(c, _coats[animal]!, to);
});

/// There is no hurry at all.
void paintForestWaitForMe(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  paintForestFriend(
    c,
    animal,
    const Offset(-0.62, 0),
    1,
    special: special,
    pose: const ForestPose(
      face: 1,
      sitting: true,
      handL: Offset(-0.3, -0.5),
      handR: Offset(0.3, -0.5),
      headTilt: 0.12,
      tailLeft: true,
      mood: ForestMood.happy,
    ),
  );
  c.save();
  c.translate(1.36, -0.02);
  _oval(c, const Offset(0.02, 0.05), 1.2, 0.14, const Color(0x33000000));
  final body = Path()
    ..moveTo(0.66, 0.03)
    ..cubicTo(0.3, -0.12, -0.1, -0.12, -0.3, -0.14)
    ..cubicTo(-0.34, -0.3, -0.36, -0.54, -0.52, -0.54)
    ..cubicTo(-0.76, -0.52, -0.72, -0.1, -0.5, 0.03)
    ..close();
  for (final x in [-0.62, -0.42]) {
    c.drawLine(
      Offset(x + 0.04, -0.46),
      Offset(x - 0.02, -0.78),
      _stroke(const Color(0xFFB98A52), 0.05),
    );
    c.drawCircle(Offset(x - 0.02, -0.8), 0.055, _fill(_ink));
  }
  _shape(c, body, const Color(0xFFE8C48A));
  c.drawArc(
    Rect.fromCenter(
      center: const Offset(-0.6, -0.3),
      width: 0.16,
      height: 0.12,
    ),
    0.3,
    2.2,
    false,
    _stroke(_ink, 0.03),
  );
  const shell = Offset(0.14, -0.4);
  c.drawCircle(shell, 0.39, _fill(const Color(0xFF8A4A2A)));
  c.drawCircle(shell, 0.36, _fill(const Color(0xFFD9824E)));
  final curl = Path()..moveTo(shell.dx + 0.3, shell.dy);
  for (var i = 1; i < 40; i++) {
    final a = i * 0.3, r = 0.3 * (1 - i / 42);
    curl.lineTo(shell.dx + math.cos(a) * r, shell.dy + math.sin(a) * r);
  }
  c.drawPath(curl, _stroke(const Color(0xFFF7D9A0), 0.05));
  c.restore();
  for (final (x, y) in const [(2.12, 0.06), (2.26, 0.03), (2.38, 0.06)]) {
    _oval(c, Offset(x, y), 0.09, 0.04, const Color(0x88FFFFFF));
  }
});

// ---- missing someone

/// A face from home on the screen.
void paintForestVideoCall(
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
    grip: const Offset(0.54, 0.04),
    size: 1.25,
    (c, side) {
      _shape(c, _box(-0.54, -0.44, 0.54, 0.3, 0.08), const Color(0xFF39424E));
      final screen = _box(-0.47, -0.37, 0.47, 0.23, 0.04);
      c.drawPath(screen, _fill(const Color(0xFFBFE4F2)));
      c.save();
      c.clipPath(screen);
      final sideOn = _coats[animal]!.sideFace;
      if (sideOn) {
        c.translate(-0.06, 0);
        c.scale(-1, 1);
      }
      paintAnimalHead(
        c,
        animal,
        Offset(0, animal == ForestAnimal.peacock ? 0.02 : 0.0),
        0.25,
        special: animal == ForestAnimal.panda ? !special : special,
        holding: false,
        parent: animal == ForestAnimal.panda ? null : ForestParent.mum,
      );
      c.restore();
      _heart(c, const Offset(0.36, -0.26), 0.13);
      c.drawCircle(
        const Offset(-0.38, -0.29),
        0.035,
        _fill(const Color(0xFF35A362)),
      );
    },
  );
});

/// Into the box, and on its way.
void paintForestPostingALetter(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace;
  final me = Offset(side ? -0.86 : -0.66, 0);
  final hand = Offset(side ? 1.12 : 1.06, -1.12);
  c.save();
  c.translate(side ? 1.36 : 1.3, 0);
  const red = Color(0xFFD0342C);
  _oval(c, const Offset(0, 0.04), 1.1, 0.16, const Color(0x33000000));
  _shape(c, _box(-0.46, -0.16, 0.46, 0.04, 0.05), const Color(0xFF4A2A2A));
  _shape(c, _box(-0.4, -1.72, 0.4, -0.12, 0.1), red);
  _shape(
    c,
    Path()
      ..moveTo(-0.48, -1.62)
      ..cubicTo(-0.44, -2.06, 0.44, -2.06, 0.48, -1.62)
      ..close(),
    const Color(0xFFDD4A40),
  );
  _shape(
    c,
    _box(-0.28, -1.36, 0.28, -1.22, 0.04),
    const Color(0xFF3A1A1A),
    line: 0.03,
  );
  _shape(
    c,
    _box(-0.2, -1.0, 0.2, -0.66, 0.03),
    const Color(0xFFFFF6E4),
    line: 0.03,
  );
  for (final y in [-0.9, -0.82, -0.74]) {
    c.drawLine(
      Offset(-0.13, y),
      Offset(0.13, y),
      _stroke(const Color(0xFF9A8A7A), 0.022),
    );
  }
  c.restore();
  paintForestFriend(
    c,
    animal,
    me,
    1,
    special: special,
    pose: ForestPose(
      face: 1,
      handR: hand,
      headTilt: 0.07,
      tailLeft: true,
      mood: ForestMood.happy,
    ),
  );
  _envelope(c, me + hand + const Offset(0.3, -0.14), 0.62, turn: -0.1);
  _grip(c, _coats[animal]!, me + hand);
});

/// A friend looking out of a window; the frame is drawn by [front].
void _looksOut(
  Canvas c,
  ForestAnimal animal,
  bool special,
  Path hole, {
  required Color room,
  required double floor,
  double size = 0.8,
  double x = 0,
  ForestMood mood = ForestMood.gazing,
}) {
  final coat = _coats[animal]!, side = coat.sideFace;
  c.drawPath(hole, _fill(room));
  final at = Offset(x + (side ? -0.34 : 0), floor);
  c.save();
  c.clipPath(hole);
  _floating = true;
  paintForestFriend(
    c,
    animal,
    at,
    size,
    special: special,
    pose: ForestPose(
      face: 1,
      headTilt: 0.07,
      handL: const Offset(-0.5, -0.7),
      handR: const Offset(0.5, -0.7),
      mood: mood,
    ),
  );
  _floating = false;
  c.restore();
}

/// At the window again.
void paintForestAtTheWindow(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final tall = -2.92 - _ears(animal) * 0.8;
  _shape(
    c,
    _box(-1.5, tall - 0.2, 1.5, -0.5, 0.08),
    const Color(0xFFFFF6E4),
    edge: const Color(0xFF9C7A4A),
  );
  final hole = _box(-1.28, tall, 1.28, -0.72, 0.05);
  _looksOut(
    c,
    animal,
    special,
    hole,
    room: const Color(0xFFF6C08E),
    floor: 0.06,
  );
  for (final s in [-1.0, 1.0]) {
    c.save();
    c.scale(s, 1);
    _shape(
      c,
      Path()
        ..moveTo(1.28, tall)
        ..lineTo(0.72, tall)
        ..quadraticBezierTo(0.86, tall + 0.66, 1.2, tall + 1.0)
        ..quadraticBezierTo(1.08, -1.2, 1.12, -0.74)
        ..lineTo(1.28, -0.74)
        ..close(),
      const Color(0xFFE2747C),
    );
    c.restore();
  }
  _shape(
    c,
    _box(-1.62, -0.74, 1.62, -0.52, 0.05),
    const Color(0xFFFFFBF0),
    edge: const Color(0xFF9C7A4A),
  );
  _shape(c, _box(-1.2, -0.5, 1.2, -0.12, 0.06), const Color(0xFFB4562E));
  for (var i = 0; i < 7; i++) {
    final x = -1.0 + i / 3;
    paintLeaf(c, Offset(x, -0.42), Offset(x + 0.14, -0.62));
    _marigold(c, Offset(x, -0.5), 0.13, i.isEven);
  }
  if (!_coats[animal]!.sideFace) {
    for (final s in [-1.0, 1.0]) {
      _grip(c, _coats[animal]!, Offset(s * 0.5, -0.74));
    }
  }
});

/// Off for a while: the case is packed.
void paintForestLeaving(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace;
  _shape(
    c,
    _box(-1.72, -3.0, -0.12, 0.02, 0.06),
    const Color(0xFFFFF1DA),
    edge: const Color(0xFF9C7A4A),
  );
  _shape(c, _box(-1.56, -2.84, -0.28, 0.0, 0.04), const Color(0xFF3F8A8A));
  for (final (t, b) in const [(-2.62, -1.62), (-1.36, -0.26)]) {
    c.drawPath(
      _box(-1.36, t, -0.48, b, 0.04),
      _stroke(const Color(0xFF2F6A6A), 0.06),
    );
  }
  c.drawCircle(
    const Offset(-1.38, -1.48),
    0.08,
    _fill(const Color(0xFFF4C542)),
  );
  paintForestFriend(
    c,
    animal,
    const Offset(0.16, 0),
    0.96,
    special: special,
    pose: ForestPose(
      face: 1,
      handL: Offset(-1.08, side ? -1.36 : -1.46),
      handR: Offset(side ? 0.66 : 0.92, -0.66),
      headTilt: -0.07,
      mood: ForestMood.teary,
    ),
  );
  c.save();
  c.translate(1.34, 0);
  _oval(c, const Offset(0, 0.04), 1.1, 0.14, const Color(0x33000000));
  c.drawPath(
    _box(-0.18, -0.86, 0.18, -0.6, 0.07),
    _stroke(const Color(0xFF6B3A1C), 0.08),
  );
  _shape(c, _box(-0.52, -0.72, 0.52, 0.02, 0.1), const Color(0xFFC77B3A));
  for (final x in [-0.3, 0.3]) {
    c.drawLine(
      Offset(x, -0.7),
      Offset(x, 0.0),
      _stroke(const Color(0xFF8A4A1E), 0.08)..strokeCap = StrokeCap.butt,
    );
  }
  _heart(c, const Offset(0.02, -0.34), 0.24);
  c.restore();
});

/// At last.
void paintForestReunion(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final gap = _apart(animal) + 0.36;
  _couple(
    c,
    animal,
    special,
    gap: gap,
    size: 0.92,
    (who, s) => ForestPose(
      face: -s,
      handL: const Offset(-1.0, -1.36),
      handR: const Offset(1.0, -1.36),
      footL: Offset(-0.34, s < 0 ? -0.3 : -0.12),
      footR: Offset(0.34, s > 0 ? -0.3 : -0.12),
      lean: -s * 0.1,
      hop: 0.16,
      headTilt: -s * 0.04,
      tailLeft: s < 0,
      mood: ForestMood.laugh,
    ),
  );
  for (final (x, y, size) in const [
    (0.0, -2.6, 0.36),
    (-0.34, -2.96, 0.2),
    (0.34, -3.0, 0.22),
  ]) {
    _heart(c, Offset(x, y), size, turn: x * 0.6);
  }
  for (final s in [-1.0, 1.0]) {
    for (final (y, long) in const [(-0.7, 0.3), (-0.42, 0.22)]) {
      c.drawLine(
        Offset(s * (gap + 0.92), y),
        Offset(s * (gap + 0.92 + long), y),
        _stroke(const Color(0x88FFFFFF), 0.04),
      );
    }
  }
});
