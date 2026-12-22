// Everyday good habits, and looking after one another.
part of 'forest_bodies.dart';

/// A glass of water.
void paintForestWaterGlass(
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
  grip: const Offset(0.26, 0.02),
  size: 1.35,
  (c, side) {
    Path glass(double top) => Path()
      ..moveTo(-0.24 + (top + 0.34) * 0.06, top)
      ..lineTo(0.24 - (top + 0.34) * 0.06, top)
      ..lineTo(0.18, 0.24)
      ..lineTo(-0.18, 0.24)
      ..close();
    c.save();
    c.drawPath(glass(-0.34), _fill(const Color(0xAAE4F6FC)));
    c.drawPath(glass(-0.18), _fill(const Color(0xFF5BB8E0)));
    _oval(c, const Offset(0, -0.18), 0.42, 0.07, const Color(0xFF9BDCF4));
    c.drawPath(glass(-0.34), _stroke(const Color(0xFF8CB9CC), 0.06));
    c.drawPath(glass(-0.34), _stroke(const Color(0xFFF4FCFF), 0.035));
    c.drawLine(
      const Offset(-0.13, -0.08),
      const Offset(-0.1, 0.14),
      _stroke(const Color(0xAAFFFFFF), 0.04),
    );
    c.restore();
  },
);

/// A spoonful from the bottle.
void paintForestMedicine(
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
  grip: const Offset(0.5, 0.06),
  mood: ForestMood.plain,
  (c, side) {
    c.save();
    final bottle = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-0.42, -0.24, -0.02, 0.24),
      const Radius.circular(0.08),
    );
    c.drawRRect(bottle, _fill(const Color(0xFFB0662C)));
    c.drawRect(
      const Rect.fromLTRB(-0.34, -0.36, -0.1, -0.23),
      _fill(const Color(0xFFF4EFE6)),
    );
    c.drawRect(
      const Rect.fromLTRB(-0.42, -0.1, -0.02, 0.12),
      _fill(const Color(0xFFFFF6E4)),
    );
    for (final r in [
      const Rect.fromLTRB(-0.25, -0.07, -0.19, 0.09),
      const Rect.fromLTRB(-0.3, -0.02, -0.14, 0.04),
    ]) {
      c.drawRect(r, _fill(const Color(0xFF3FA08A)));
    }
    c.drawLine(
      const Offset(0.44, 0.2),
      const Offset(0.2, -0.16),
      _stroke(const Color(0xFF6F808C), 0.1),
    );
    c.drawLine(
      const Offset(0.44, 0.2),
      const Offset(0.2, -0.16),
      _stroke(const Color(0xFFD5DEE4), 0.06),
    );
    _oval(c, const Offset(0.16, -0.2), 0.28, 0.2, const Color(0xFF6F808C));
    _oval(c, const Offset(0.16, -0.2), 0.24, 0.16, const Color(0xFFD5DEE4));
    _oval(c, const Offset(0.16, -0.23), 0.17, 0.09, const Color(0xFFD9486A));
    c.restore();
  },
);

/// Reading the label closely through a glass, for what is inside.
void paintForestLabel(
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
  grip: const Offset(0.5, 0.06),
  mood: ForestMood.thinking,
  (c, side) {
    c.save();
    final jar = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-0.46, -0.3, 0.06, 0.26),
      const Radius.circular(0.1),
    );
    c.drawRRect(jar, _fill(const Color(0xFFF2C069)));
    c.drawRect(
      const Rect.fromLTRB(-0.42, -0.4, 0.02, -0.29),
      _fill(const Color(0xFFD9544F)),
    );
    c.drawRect(
      const Rect.fromLTRB(-0.42, -0.16, 0.02, 0.14),
      _fill(const Color(0xFFFFF8EA)),
    );
    for (final y in [-0.08, 0.0, 0.08]) {
      c.drawLine(
        Offset(-0.36, y),
        Offset(-0.06, y),
        _stroke(const Color(0xFF8A7A6A), 0.025),
      );
    }
    const lens = Offset(0.14, -0.06);
    c.drawLine(
      lens,
      lens + const Offset(0.3, 0.32),
      _stroke(const Color(0xFF6B431C), 0.09),
    );
    c.drawCircle(lens, 0.22, _fill(const Color(0x66CFEBFF)));
    c.drawCircle(lens, 0.22, _stroke(const Color(0xFF45505C), 0.06));
    c.restore();
  },
);

/// A long stretch to one side.
void paintForestStretch(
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
    ground,
    radius,
    special: special,
    pose: ForestPose(
      face: 1,
      handL: Offset(side ? -1.0 : -1.26, side ? -1.5 : -1.96),
      handR: Offset(side ? 1.06 : 1.3, side ? -1.3 : -1.3),
      footL: const Offset(-0.4, -0.1),
      footR: const Offset(0.4, -0.1),
      lean: 0.16,
      headTilt: 0.06,
      calm: true,
    ),
  );
}

/// A bowl of fresh fruit.
void paintForestFruit(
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
  grip: const Offset(0.44, 0.08),
  (c, side) {
    void round(double x, double y, double r, Color skin) {
      c.drawCircle(Offset(x, y), r + 0.02, _fill(Color.lerp(skin, _ink, 0.3)!));
      c.drawCircle(Offset(x, y), r, _fill(skin));
      c.drawCircle(
        Offset(x - r * 0.35, y - r * 0.35),
        r * 0.24,
        _fill(const Color(0x99FFFFFF)),
      );
    }

    // a banana along the back, an apple, an orange, a mango and grapes
    final banana = Path()
      ..moveTo(-0.42, -0.3)
      ..cubicTo(-0.34, -0.1, -0.1, -0.06, 0.06, -0.12)
      ..cubicTo(-0.1, -0.2, -0.28, -0.26, -0.36, -0.4)
      ..close();
    c.drawPath(banana, _stroke(const Color(0xFFB98A1E), 0.04));
    c.drawPath(banana, _fill(const Color(0xFFFFD94A)));
    for (final (x, y) in const [
      (0.3, -0.2), (0.4, -0.12), (0.22, -0.12), (0.32, -0.05), //
    ]) {
      round(x, y, 0.065, const Color(0xFF8A5BC0));
    }
    round(0.06, -0.26, 0.15, const Color(0xFFD9443C));
    c.drawLine(
      const Offset(0.06, -0.38),
      const Offset(0.09, -0.48),
      _stroke(const Color(0xFF6B431C), 0.035),
    );
    c.save();
    c.translate(0.16, -0.46);
    c.rotate(-0.4);
    _oval(c, Offset.zero, 0.17, 0.08, const Color(0xFF5BA463));
    c.restore();
    round(-0.14, -0.1, 0.14, const Color(0xFFF2903A));
    _bowl(c, const Color(0xFF3F9A8C), const Color(0xFFF4EFE6));
  },
);

/// A round bowl from the front, with a band round it.
void _bowl(Canvas c, Color glaze, Color band) {
  final bowl = Path()
    ..moveTo(-0.48, -0.08)
    ..cubicTo(-0.44, 0.16, -0.26, 0.26, 0, 0.26)
    ..cubicTo(0.26, 0.26, 0.44, 0.16, 0.48, -0.08)
    ..close();
  c.drawPath(bowl, _stroke(Color.lerp(glaze, _ink, 0.3)!, 0.045));
  c.drawPath(bowl, _fill(glaze));
  c.save();
  c.clipPath(bowl);
  c.drawPath(
    Path()
      ..moveTo(-0.5, 0.04)
      ..quadraticBezierTo(0, 0.12, 0.5, 0.04),
    _stroke(band, 0.045),
  );
  c.restore();
}

/// A list with everything ticked.
void paintForestChecklist(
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
  grip: const Offset(0.4, 0.06),
  size: 1.05,
  (c, side) {
    c.save();
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-0.36, -0.42, 0.36, 0.34),
        const Radius.circular(0.07),
      ),
      _fill(const Color(0xFF9C6A34)),
    );
    c.drawRect(
      const Rect.fromLTRB(-0.3, -0.34, 0.3, 0.29),
      _fill(const Color(0xFFFFFBF2)),
    );
    c.drawRect(
      const Rect.fromLTRB(-0.12, -0.47, 0.12, -0.37),
      _fill(const Color(0xFFB9BCC4)),
    );
    for (final y in [-0.2, -0.02, 0.16]) {
      c.drawPath(
        Path()
          ..moveTo(-0.24, y)
          ..lineTo(-0.18, y + 0.06)
          ..lineTo(-0.08, y - 0.07),
        _stroke(const Color(0xFF35A362), 0.045),
      );
      c.drawLine(
        Offset(0.01, y),
        Offset(0.23, y),
        _stroke(const Color(0xFF8A7A6A), 0.035),
      );
    }
    c.restore();
  },
);

/// Poorly, tucked up with a thermometer.
void paintForestInBed(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  final coat = _coats[animal]!, long = coat.profile != null;
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  _shadow(canvas);
  RRect block(double l, double t, double r, double b, double round) =>
      RRect.fromRectAndRadius(
        Rect.fromLTRB(l, t, r, b),
        Radius.circular(round),
      );
  // the headboard, the pillow and the patient
  canvas.drawRRect(
    block(-1.5, -2.16, 1.5, -0.1, 0.34),
    _fill(const Color(0xFF7E5226)),
  );
  canvas.drawRRect(
    block(-1.4, -2.06, 1.4, -0.1, 0.26),
    _fill(const Color(0xFFA8743A)),
  );
  canvas.drawRRect(
    block(-1.22, -1.88, 1.22, -0.1, 0.18),
    _stroke(const Color(0xFF8C5E2C), 0.04),
  );
  final pillow = Path()
    ..moveTo(-1.16, -1.5)
    ..quadraticBezierTo(0, -1.74, 1.16, -1.5)
    ..quadraticBezierTo(1.3, -1.0, 1.18, -0.5)
    ..lineTo(-1.18, -0.5)
    ..quadraticBezierTo(-1.3, -1.0, -1.16, -1.5)
    ..close();
  canvas.drawPath(pillow, _stroke(const Color(0xFF9DB2C8), 0.05));
  canvas.drawPath(pillow, _fill(const Color(0xFFDCE8F4)));
  final pose = ForestPose(
    face: 1,
    headTilt: long ? 0.16 : -0.1,
    headShift: long ? -0.5 : 0,
    headDrop: long ? 0.3 : 0.94 + coat.lift - _mouthAt(animal) * coat.headScale,
    calm: true,
  );
  canvas.save();
  canvas.clipRect(const Rect.fromLTRB(-3, -5, 3, -0.6));
  _head(canvas, animal, pose, special: special, happy: false);
  canvas.restore();
  // in the frame of the head: the thermometer, and a cool cloth on the brow
  final head = _headAt(coat, pose);
  canvas.save();
  canvas.translate(head.dx, head.dy + 0.6);
  canvas.rotate(pose.headTilt);
  canvas.translate(0, -0.6);
  final (crown, size) = _crown(animal, special);
  canvas.save();
  canvas.translate(
    crown.dx * coat.headScale,
    (crown.dy + 0.12) * coat.headScale,
  );
  canvas.rotate(coat.sideFace ? -0.24 : 0);
  canvas.scale(size);
  final cloth = Path()
    ..moveTo(-0.44, 0.0)
    ..quadraticBezierTo(0, -0.18, 0.44, 0.0)
    ..lineTo(0.42, 0.22)
    ..quadraticBezierTo(0, 0.06, -0.42, 0.22)
    ..close();
  canvas.drawPath(cloth, _stroke(const Color(0xFF6E9DB8), 0.05));
  canvas.drawPath(cloth, _fill(const Color(0xFFBFE4F2)));
  canvas.drawPath(
    Path()
      ..moveTo(-0.42, 0.14)
      ..quadraticBezierTo(0, -0.02, 0.42, 0.14),
    _stroke(const Color(0xFF6FB4D0), 0.035),
  );
  canvas.restore();
  final from = coat.sideFace
      ? _beakAt(animal) +
            switch (animal) {
              ForestAnimal.stork => const Offset(0.2, 0.12),
              ForestAnimal.crane => const Offset(0.14, 0.07),
              ForestAnimal.monal => const Offset(0.04, 0.05),
              _ => const Offset(0.02, 0.08),
            }
      : Offset(0.05, _mouthAt(animal) * coat.headScale + 0.05);
  final to = from + const Offset(0.5, 0.06);
  canvas.drawLine(from, to, _stroke(const Color(0xFF7C8D99), 0.11));
  canvas.drawLine(from, to, _stroke(Colors.white, 0.07));
  canvas.drawLine(
    from,
    Offset.lerp(from, to, 0.6)!,
    _stroke(const Color(0xFFD9544F), 0.03),
  );
  canvas.restore();
  final quilt = block(-1.44, -0.66, 1.44, 0.04, 0.2);
  canvas.drawRRect(quilt, _fill(const Color(0xFF4F80AA)));
  canvas.save();
  canvas.clipRRect(quilt);
  // patchwork
  const patches = [0xFF6E9FC8, 0xFFF2B8A0, 0xFF8FC7A8, 0xFFF4D68A];
  for (var row = 0; row < 2; row++) {
    for (var i = 0; i < 8; i++) {
      final patch = Rect.fromLTWH(
        -1.44 + i * 0.36,
        -0.68 + row * 0.36,
        0.36,
        0.36,
      );
      canvas.drawRect(
        patch.deflate(0.012),
        _fill(Color(patches[(i + row * 2) % 4])),
      );
      canvas.drawCircle(patch.center, 0.035, _fill(const Color(0x99FFFFFF)));
    }
  }
  canvas.restore();
  canvas.drawRRect(
    block(-1.48, -0.8, 1.48, -0.56, 0.12),
    _fill(const Color(0xFF9DB2C8)),
  );
  canvas.drawRRect(
    block(-1.46, -0.78, 1.46, -0.58, 0.1),
    _fill(const Color(0xFFFFFAF0)),
  );
  for (final s in [-1.0, 1.0]) {
    _grip(canvas, coat, Offset(s * 0.86, -0.72));
  }
  canvas.restore();
}

/// A warm bowl of soup to take to someone.
void paintForestSoup(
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
  grip: const Offset(0.46, 0.06),
  (c, side) {
    c.save();
    for (final x in [-0.18, 0.04, 0.24]) {
      c.drawPath(
        Path()
          ..moveTo(x, -0.18)
          ..cubicTo(x - 0.1, -0.3, x + 0.1, -0.38, x, -0.52),
        _stroke(const Color(0xAAFFFFFF), 0.045),
      );
    }
    _bowl(c, const Color(0xFFD9694F), const Color(0xFFF4EFE6));
    _oval(c, const Offset(0, -0.09), 1.0, 0.22, const Color(0xFF9A4634));
    _oval(c, const Offset(0, -0.09), 0.95, 0.18, const Color(0xFFF4EFE6));
    _oval(c, const Offset(0, -0.08), 0.8, 0.12, const Color(0xFFF2B441));
    for (final (x, col) in const [
      (-0.2, 0xFFE8743A),
      (0.02, 0xFF5BA463),
      (0.2, 0xFFE8743A),
    ]) {
      _oval(c, Offset(x, -0.08), 0.1, 0.05, Color(col));
    }
    c.restore();
  },
);

/// A small hurt, bandaged and held up to be seen.
void paintForestBandage(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  final side = _coats[animal]!.sideFace;
  final hand = side ? const Offset(1.06, -1.16) : const Offset(1.04, -1.14);
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    pose: ForestPose(
      face: 1,
      sitting: true,
      handL: Offset(-0.62, side ? -0.66 : -0.4),
      handR: hand,
      mood: ForestMood.teary,
      headTilt: -0.08,
    ),
  );
  canvas.save();
  canvas.translate(ground.dx + hand.dx * radius, ground.dy + hand.dy * radius);
  canvas.scale(radius);
  canvas.rotate(-0.6);
  final strip = RRect.fromRectAndRadius(
    Rect.fromCenter(center: Offset.zero, width: 0.46, height: 0.19),
    const Radius.circular(0.09),
  );
  canvas.drawRRect(strip, _fill(const Color(0xFFF2C9A0)));
  canvas.drawRRect(strip, _stroke(const Color(0xFFC99A6E), 0.025));
  canvas.drawRect(
    Rect.fromCenter(center: Offset.zero, width: 0.18, height: 0.15),
    _fill(const Color(0xFFFFE9D2)),
  );
  canvas.restore();
}

/// A flower to make someone feel better.
void paintForestGetWell(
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
  grip: const Offset(0.2, 0.18),
  size: 1.1,
  (c, side) {
    c.save();
    for (final (x, y, col) in const [
      (-0.24, -0.34, Color(0xFFF2849E)),
      (0.24, -0.3, Color(0xFF9B7BD0)),
      (0.0, -0.46, Color(0xFFFFC94A)),
    ]) {
      c.drawLine(
        Offset(x * 0.2, 0.22),
        Offset(x, y),
        _stroke(const Color(0xFF4C9A55), 0.055),
      );
      for (var i = 0; i < 5; i++) {
        final a = i * 2 * math.pi / 5;
        c.drawCircle(
          Offset(x + math.cos(a) * 0.1, y + math.sin(a) * 0.1),
          0.085,
          _fill(col),
        );
      }
      c.drawCircle(Offset(x, y), 0.065, _fill(const Color(0xFFFFF2B8)));
    }
    for (final s in [-1.0, 1.0]) {
      c.save();
      c.translate(s * 0.18, -0.12);
      c.rotate(s * 0.7);
      _oval(c, Offset.zero, 0.12, 0.26, const Color(0xFF5BA463));
      c.restore();
    }
    final paper = Path()
      ..moveTo(-0.26, -0.08)
      ..lineTo(-0.1, -0.02)
      ..lineTo(0, -0.1)
      ..lineTo(0.1, -0.02)
      ..lineTo(0.26, -0.08)
      ..lineTo(0.08, 0.28)
      ..lineTo(-0.08, 0.28)
      ..close();
    c.drawPath(paper, _stroke(const Color(0xFFB08A50), 0.04));
    c.drawPath(paper, _fill(const Color(0xFFF0DDB6)));
    c.drawLine(
      const Offset(-0.14, 0.12),
      const Offset(0.14, 0.12),
      _stroke(const Color(0xFFE2607C), 0.06),
    );
    c.restore();
  },
);
