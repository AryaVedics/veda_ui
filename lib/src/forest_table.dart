// Food together, and yoga and breathing for a quieter moment.
part of 'forest_bodies.dart';

/// Standing at a table, the paws on whatever [top] draws there.
void _atTable(
  Canvas c,
  ForestAnimal animal,
  bool special,
  void Function(Canvas c) top, {
  List<Offset> paws = const [],
  ForestMood mood = ForestMood.happy,
}) {
  final side = _coats[animal]!.sideFace;
  final x = side ? -0.62 : 0.0;
  paintForestFriend(
    c,
    animal,
    Offset(x, -0.24),
    1,
    special: special,
    pose: ForestPose(
      face: 1,
      handL: side ? _flip(_pawsAtRest) : const Offset(-0.5, -0.6),
      handR: side ? const Offset(1.0, -0.92) : const Offset(0.5, -0.6),
      headTilt: 0.05,
      mood: mood,
    ),
  );
  for (final s in [-1.0, 1.0]) {
    c.drawLine(
      Offset(s * 1.26, -0.5),
      Offset(s * 1.26, 0.04),
      _stroke(const Color(0xFF7E5226), 0.2),
    );
    c.drawLine(
      Offset(s * 1.26, -0.5),
      Offset(s * 1.26, 0.04),
      _stroke(const Color(0xFFA9743C), 0.14),
    );
  }
  _shape(c, _box(-1.5, -0.68, 1.5, -0.42, 0.08), const Color(0xFFC08A4A));
  _shape(c, _box(-1.56, -0.84, 1.56, -0.62, 0.08), const Color(0xFFDDAA68));
  top(c);
  if (side) return;
  for (final at in paws) {
    _grip(c, _coats[animal]!, at);
  }
}

/// Round ones, or nearly.
void paintForestRollingRotis(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  _atTable(
    c,
    animal,
    special,
    paws: const [Offset(-0.56, -0.96), Offset(0.56, -0.96)],
    (c) {
      _oval(c, const Offset(0, -0.78), 1.2, 0.26, const Color(0xFF8A5A2C));
      _oval(c, const Offset(0, -0.81), 1.14, 0.22, const Color(0xFFB98048));
      _oval(c, const Offset(0, -0.83), 0.92, 0.17, const Color(0xFFD9BC8A));
      _oval(c, const Offset(0, -0.84), 0.87, 0.14, const Color(0xFFFBEFD2));
      final pin = _box(-0.42, -1.04, 0.42, -0.86, 0.08);
      c.drawLine(
        const Offset(-0.6, -0.95),
        const Offset(0.6, -0.95),
        _stroke(const Color(0xFF7E5226), 0.11),
      );
      c.drawLine(
        const Offset(-0.6, -0.95),
        const Offset(0.6, -0.95),
        _stroke(const Color(0xFFC08A4A), 0.07),
      );
      _shape(c, pin, const Color(0xFFE8C48A), edge: const Color(0xFF8A5A2C));
      for (var i = 0; i < 4; i++) {
        final at = Offset(1.12, -0.82 - i * 0.075);
        _oval(c, at, 0.72, 0.19, const Color(0xFFB98A50));
        _oval(
          c,
          at - const Offset(0, 0.015),
          0.68,
          0.15,
          const Color(0xFFF3D9A4),
        );
      }
      for (final (x, y) in const [(0.98, -1.06), (1.2, -1.04), (1.1, -1.08)]) {
        _oval(c, Offset(x, y), 0.1, 0.035, const Color(0xFFB07A3E));
      }
      c.drawCircle(
        const Offset(-1.16, -0.94),
        0.16,
        _fill(const Color(0xFFCDB07A)),
      );
      c.drawCircle(
        const Offset(-1.16, -0.95),
        0.14,
        _fill(const Color(0xFFFBEFD2)),
      );
      c.drawCircle(
        const Offset(-0.9, -0.88),
        0.11,
        _fill(const Color(0xFFCDB07A)),
      );
      c.drawCircle(
        const Offset(-0.9, -0.89),
        0.09,
        _fill(const Color(0xFFFBEFD2)),
      );
    },
  );
});

/// Chai, and something to dip in it.
void paintForestChaiAndBiscuits(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  _holding(
    c,
    animal,
    Offset(-0.24, 0),
    1,
    special: special,
    sitting: true,
    calm: true,
    mood: ForestMood.happy,
    grip: const Offset(0.28, 0.02),
    size: 1.15,
    (c, side) =>
        paintCup(c, const Offset(0, -0.02), 1, color: const Color(0xFFC8743A)),
  );
  c.save();
  c.translate(1.42, 0);
  _oval(c, const Offset(0, 0.02), 1.0, 0.24, const Color(0xFF8FA6B8));
  _oval(c, const Offset(0, -0.01), 0.96, 0.2, const Color(0xFFF6FAFC));
  for (final (x, y) in const [(-0.2, -0.08), (0.2, -0.08), (0.0, -0.17)]) {
    _shape(
      c,
      Path()..addOval(
        Rect.fromCenter(center: Offset(x, y), width: 0.42, height: 0.2),
      ),
      const Color(0xFFE2AC62),
      line: 0.04,
    );
    for (final d in const [
      Offset(-0.09, 0),
      Offset(0.02, -0.035),
      Offset(0.09, 0.025),
    ]) {
      c.drawCircle(Offset(x, y) + d, 0.022, _fill(const Color(0xFF8A5426)));
    }
  }
  c.restore();
});

/// The first mango of the summer, all over the face.
void paintForestMango(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final coat = _coats[animal]!;
  _holding(
    c,
    animal,
    Offset.zero,
    1,
    special: special,
    mood: ForestMood.laugh,
    grip: const Offset(0.36, 0.08),
    size: 1.2,
    (c, side) {
      c.save();
      c.rotate(-0.2);
      final mango = Path()
        ..moveTo(-0.06, -0.42)
        ..cubicTo(0.34, -0.5, 0.52, -0.1, 0.36, 0.14)
        ..cubicTo(0.18, 0.4, -0.3, 0.36, -0.42, 0.1)
        ..cubicTo(-0.52, -0.16, -0.32, -0.38, -0.06, -0.42)
        ..close();
      c.drawPath(mango, _stroke(const Color(0xFFA85A1E), 0.05));
      c.drawPath(
        mango,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFFE8604A), Color(0xFFF9A93A), Color(0xFFFFCF4A)],
          ).createShader(const Rect.fromLTRB(-0.5, -0.5, 0.5, 0.4)),
      );
      // a bite out of it, bright inside
      c.save();
      c.clipPath(mango);
      for (final (x, y) in const [
        (-0.3, -0.34),
        (-0.12, -0.42),
        (-0.4, -0.16),
      ]) {
        c.drawCircle(Offset(x, y), 0.17, _fill(const Color(0xFFFFE27A)));
      }
      c.restore();
      c.drawLine(
        const Offset(0.02, -0.42),
        const Offset(0.08, -0.54),
        _stroke(const Color(0xFF6B431C), 0.05),
      );
      paintLeaf(c, const Offset(0.08, -0.52), const Offset(0.42, -0.6));
      c.restore();
    },
  );
  // juice on the cheeks
  final head = _headAt(coat, const ForestPose(face: 1));
  final spots = coat.sideFace
      ? [
          _beakAt(animal) + const Offset(-0.06, 0.12),
          _beakAt(animal) + const Offset(-0.2, 0.2),
        ]
      : [
          for (final (x, y) in const [(-0.3, 0.06), (0.32, 0.02), (0.22, 0.14)])
            Offset(x, (_mouthAt(animal) + y) * coat.headScale),
        ];
  for (final at in spots) {
    c.drawCircle(head + at, 0.06, _fill(const Color(0xFFFFB93A)));
  }
});

/// A cloth on the grass, and everything out of the basket.
void paintForestPicnic(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final gap = _apart(animal) + 0.1;
  final cloth = Path()
    ..moveTo(-1.86, -0.34)
    ..lineTo(1.86, -0.34)
    ..lineTo(2.3, 0.34)
    ..lineTo(-2.3, 0.34)
    ..close();
  _shape(c, cloth, const Color(0xFFFFF6EC), edge: const Color(0xFFB8A48E));
  c.save();
  c.clipPath(cloth);
  for (var row = 0; row < 3; row++) {
    for (var i = -8; i < 8; i++) {
      if ((i + row).isOdd) continue;
      final y = -0.34 + row * 0.23,
          k = 1 + row * 0.08,
          l = 1 + (row + 1) * 0.08;
      c.drawPath(
        Path()..addPolygon([
          Offset(i * 0.29 * k, y),
          Offset((i + 1) * 0.29 * k, y),
          Offset((i + 1) * 0.29 * l, y + 0.23),
          Offset(i * 0.29 * l, y + 0.23),
        ], true),
        _fill(const Color(0xFFE2747C)),
      );
    }
  }
  c.restore();
  _floating = true;
  _couple(
    c,
    animal,
    special,
    gap: gap,
    y: -0.06,
    size: 0.88,
    (who, s) => ForestPose(
      face: -s,
      sitting: true,
      headTilt: -s * 0.07,
      handL: const Offset(-0.3, -0.5),
      handR: const Offset(0.3, -0.5),
      tailLeft: s < 0,
      mood: who == ForestParent.mum ? ForestMood.happy : ForestMood.laugh,
    ),
  );
  _floating = false;
  c.save();
  c.translate(0, -0.12);
  c.drawArc(
    const Rect.fromLTRB(-0.32, -0.7, 0.32, 0.3),
    math.pi,
    math.pi,
    false,
    _stroke(const Color(0xFF7E5226), 0.1),
  );
  c.drawArc(
    const Rect.fromLTRB(-0.32, -0.7, 0.32, 0.3),
    math.pi,
    math.pi,
    false,
    _stroke(const Color(0xFFD9A866), 0.055),
  );
  _oval(c, const Offset(-0.12, -0.14), 0.36, 0.26, const Color(0xFFE2AC62));
  c.drawCircle(const Offset(0.18, -0.14), 0.13, _fill(const Color(0xFFD9443C)));
  c.scale(0.86);
  _basket(c);
  c.restore();
  // a slice of melon
  c.save();
  c.translate(0.62, 0.2);
  c.rotate(-0.12);
  Path slice(double r) => Path()
    ..moveTo(-r, -0.02)
    ..arcToPoint(Offset(r, -0.02), radius: Radius.circular(r), clockwise: false)
    ..close();
  c.translate(0, -0.2);
  _shape(c, slice(0.3), const Color(0xFF4C9156));
  c.drawPath(slice(0.25), _fill(const Color(0xFFF4F1DA)));
  c.drawPath(slice(0.21), _fill(const Color(0xFFEE5A64)));
  for (final x in [-0.1, 0.0, 0.1]) {
    c.drawCircle(Offset(x, 0.06), 0.018, _fill(_ink));
  }
  c.restore();
});

/// One washes, one dries.
void paintForestWashingUp(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final coat = _coats[animal]!, side = coat.sideFace;
  final gap = _apart(animal);
  _couple(
    c,
    animal,
    special,
    gap: gap,
    y: -0.3,
    size: 0.92,
    (who, s) => ForestPose(
      face: -s,
      headTilt: -s * 0.08,
      handL: Offset(s > 0 && side ? -0.8 : -0.42, side ? -0.9 : -0.62),
      handR: Offset(s < 0 && side ? 0.8 : 0.42, side ? -0.9 : -0.62),
      tailLeft: s < 0,
      mood: ForestMood.happy,
    ),
  );
  _oval(c, const Offset(0, 0.06), 4.0, 0.16, const Color(0x33000000));
  _shape(c, _box(-1.96, -0.66, 1.96, 0.04, 0.05), const Color(0xFF7FA8B8));
  for (final x in [-1.3, 0.0, 1.3]) {
    c.drawPath(
      _box(x - 0.56, -0.5, x + 0.56, -0.08, 0.04),
      _stroke(const Color(0xFF5E8798), 0.045),
    );
    c.drawCircle(Offset(x + 0.42, -0.3), 0.05, _fill(const Color(0xFFF6D36B)));
  }
  _shape(
    c,
    _box(-2.06, -0.82, 2.06, -0.62, 0.06),
    const Color(0xFFF4EFE6),
    edge: const Color(0xFF9AA4A8),
  );
  // a basin of suds, and the pile that is done
  final from = -gap;
  _shape(
    c,
    _box(from - 0.66, -0.98, from + 0.66, -0.76, 0.08),
    const Color(0xFFD9E3E8),
    edge: const Color(0xFF8194A0),
  );
  for (final (x, y, r) in const [
    (-0.48, -1.02, 0.14), (-0.26, -1.08, 0.17), (0.0, -1.06, 0.18), //
    (0.26, -1.08, 0.16), (0.48, -1.02, 0.13),
  ]) {
    c.drawCircle(Offset(from + x, y), r, _fill(const Color(0xFFBCD6E4)));
    c.drawCircle(Offset(from + x, y - 0.012), r - 0.022, _fill(Colors.white));
  }
  for (final (x, y, r) in const [
    (-0.6, -1.5, 0.08),
    (0.62, -1.36, 0.1),
    (0.8, -1.66, 0.06),
  ]) {
    c.drawCircle(Offset(from + x, y), r, _fill(const Color(0x55CFEFFF)));
    c.drawCircle(
      Offset(from + x, y),
      r,
      _stroke(const Color(0xCCFFFFFF), 0.025),
    );
  }
  for (var i = 0; i < 4; i++) {
    _oval(
      c,
      Offset(0.02, -0.86 - i * 0.07),
      0.7,
      0.16,
      const Color(0xFF8194A0),
    );
    _oval(
      c,
      Offset(0.02, -0.87 - i * 0.07),
      0.66,
      0.12,
      const Color(0xFFFDFEFE),
    );
  }
  final plate = Offset(gap - (side ? 0.72 : 0), side ? -1.16 : -0.98);
  c.drawCircle(plate, 0.33, _fill(const Color(0xFF8194A0)));
  c.drawCircle(plate, 0.3, _fill(const Color(0xFFFDFEFE)));
  c.drawCircle(plate, 0.2, _stroke(const Color(0xFF6E9FC8), 0.04));
  paintHanky(
    c,
    plate + const Offset(0.06, 0.02),
    0.72,
    color: const Color(0xFFF7D38A),
  );
  if (!side) {
    paintForestParent(ForestParent.dad, () {
      for (final s in [-1.0, 1.0]) {
        _grip(c, _coatOf(animal), plate + Offset(s * 0.32, 0.06));
      }
    });
  }
});

// ---- yoga

/// The head, in the frame of a friend down on a mat.
void _matHead(
  Canvas c,
  ForestAnimal animal,
  Offset at,
  double tilt,
  bool special, {
  Offset? shoulder,
}) {
  final coat = _coatOf(animal);
  final under = switch (animal) {
    ForestAnimal.elephant => 0.14,
    ForestAnimal.koala || ForestAnimal.lion => 0.1,
    _ => 0.0,
  };
  final pose = ForestPose(
    face: -1,
    headShift: coat.profile == null ? 0 : coat.profile!.neck,
    headTilt: tilt,
    headDrop: -ForestPose.stand.headY + coat.lift,
    calm: true,
  );
  final root = Offset(at.dx, at.dy - coat.lift * 0.8 - under);
  // what is drawn below the chin belongs to a bird standing up
  final keep = shoulder == null
      ? null
      : switch (animal) {
          ForestAnimal.crane || ForestAnimal.stork => (
            -0.2,
            const Offset(-0.3, -0.2),
            const Size(0.86, 0.62),
          ),
          ForestAnimal.monal => (
            -0.1,
            const Offset(-0.18, -0.26),
            const Size(0.9, 0.9),
          ),
          ForestAnimal.peacock => (
            0.2,
            const Offset(0, 0.18),
            const Size(1.02, 1.06),
          ),
          ForestAnimal.dolphin => (
            0.42,
            const Offset(-0.29, 0.08),
            const Size(1.6, 1.42),
          ),
          _ => null,
        };
  c.save();
  if (keep != null) {
    final (cut, middle, size) = keep;
    final head = root + _headAt(coat, pose);
    final k = coat.headScale, way = coat.sideFace ? -1.0 : 1.0;
    Offset placed(Offset p) {
      final q = Offset(p.dx * k * way, p.dy * k - 0.6);
      return head +
          const Offset(0, 0.6) +
          Offset(
            q.dx * math.cos(tilt) - q.dy * math.sin(tilt),
            q.dx * math.sin(tilt) + q.dy * math.cos(tilt),
          );
    }

    if (coat.profile != null) {
      final from = placed(middle);
      final neck = Path()
        ..moveTo(from.dx, from.dy)
        ..quadraticBezierTo(
          from.dx + 0.2,
          shoulder!.dy + 0.1,
          shoulder.dx,
          shoulder.dy,
        );
      if (animal == ForestAnimal.monal) {
        c.drawPath(
          neck,
          _stroke(Colors.white, 0.6)
            ..shader = const LinearGradient(
              colors: [Color(0xFFC92F2F), Color(0xFFEE7A2B), Color(0xFFF4C542)],
              stops: [0.3, 0.65, 1],
            ).createShader(Rect.fromPoints(from, shoulder)),
        );
      } else {
        c.drawPath(neck, _stroke(coat.torso, 0.46));
        if (animal == ForestAnimal.crane) {
          c.drawPath(neck, _stroke(const Color(0xFF3A393F), 0.2));
        }
      }
    }
    final chin = Path()
      ..addPolygon([
        placed(Offset(-3, cut)),
        placed(const Offset(-3, -4)),
        placed(const Offset(3, -4)),
        placed(Offset(3, cut)),
      ], true);
    final round = Path()
      ..addPolygon([
        for (var i = 0; i < 48; i++)
          placed(
            middle +
                Offset(
                  math.cos(i * math.pi / 24) * size.width / 2,
                  math.sin(i * math.pi / 24) * size.height / 2,
                ),
          ),
      ], true);
    var kept = Path.combine(PathOperation.union, chin, round);
    if (coat.profile != null) {
      // and the whole of the beak
      final beak = Path()
        ..addPolygon([
          placed(const Offset(0, -0.6)),
          placed(const Offset(3, -0.6)),
          placed(const Offset(3, 0.4)),
          placed(const Offset(0, 0.2)),
        ], true);
      kept = Path.combine(PathOperation.union, kept, beak);
    }
    c.clipPath(kept);
  }
  c.translate(root.dx, root.dy);
  _head(c, animal, pose, special: special, happy: false);
  c.restore();
}

void _mat(Canvas c, ForestAnimal animal, [double half = 1.8]) {
  final (wool, _) = _wool(animal);
  _shape(
    c,
    Path()
      ..moveTo(-half, -0.12)
      ..lineTo(half, -0.12)
      ..lineTo(half + 0.12, 0.12)
      ..lineTo(-half - 0.12, 0.12)
      ..close(),
    Color.lerp(wool, Colors.white, 0.25)!,
  );
}

/// A dolphin has no legs to fold, so the tail does the work.
void _tailFin(Canvas c, _Coat coat, Path path, double turn) {
  final m = path.computeMetrics().first;
  final end = m.getTangentForOffset(m.length)!.position;
  c.save();
  c.translate(end.dx, end.dy);
  c.rotate(turn);
  for (final s in [-1.0, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(-0.08, 0)
        ..cubicTo(0.06, s * 0.16, 0.2, s * 0.4, 0.42, s * 0.42)
        ..cubicTo(0.4, s * 0.2, 0.32, s * 0.06, 0.2, 0)
        ..close(),
      _fill(coat.limb),
    );
  }
  c.restore();
  for (var i = 0; i <= 40; i++) {
    c.drawCircle(
      m.getTangentForOffset(m.length * i / 40)!.position,
      0.34 - 0.24 * i / 40,
      _fill(coat.torso),
    );
  }
}

/// Cobra: the chest comes up, the legs stay long.
void paintForestCobra(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final coat = _coatOf(animal);
  final fins = coat.feet == _Feet.fins;
  _mat(c, animal);
  _tailAlong(
    c,
    coat,
    Path()
      ..moveTo(0.7, -0.42)
      ..cubicTo(1.0, -0.7, 1.3, -0.6, 1.46, -0.84),
  );
  void leg(double dy) => _bentLeg(
    c,
    coat,
    Offset(0.46, -0.26 + dy),
    Offset(0.9, -0.2 + dy),
    Offset(1.5, -0.16 + dy),
    turn: math.pi / 2 + 0.3,
  );
  if (fins) {
    _tailFin(
      c,
      coat,
      Path()
        ..moveTo(0.5, -0.4)
        ..cubicTo(0.9, -0.2, 1.2, -0.2, 1.5, -0.5),
      -0.9,
    );
  } else {
    leg(-0.05);
  }
  _limb(
    c,
    coat,
    const Offset(-0.1, -0.86),
    const Offset(-0.5, -0.5),
    const Offset(-0.56, -0.1),
  );
  _lyingTorso(c, coat, const Offset(0.22, -0.56), 0.72);
  if (!fins) leg(0.05);
  _limb(
    c,
    coat,
    const Offset(0.0, -0.84),
    const Offset(-0.06, -0.4),
    const Offset(-0.32, -0.06),
    joined: true,
  );
  _matHead(
    c,
    animal,
    const Offset(-0.44, -1.62),
    0.12,
    special,
    shoulder: fins ? const Offset(0, -0.8) : null,
  );
});

/// Warrior: feet wide, arms long, eyes over the front paw.
void paintForestWarrior(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace;
  _mat(c, animal, 1.3);
  paintForestFriend(
    c,
    animal,
    Offset.zero,
    1,
    special: special,
    pose: ForestPose(
      face: 1,
      handL: Offset(-1.34, side ? -1.2 : -1.0),
      handR: Offset(1.34, side ? -1.2 : -1.0),
      elbowL: side ? null : const Offset(-0.9, -1.02),
      elbowR: side ? null : const Offset(0.9, -1.02),
      footL: const Offset(-0.78, -0.08),
      footR: const Offset(0.78, -0.08),
      headTilt: 0.05,
      headShift: 0.08,
      mood: ForestMood.plain,
    ),
  );
});

/// Downward dog, for dogs and everyone else.
void paintForestDownwardDog(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final coat = _coatOf(animal);
  final fins = coat.feet == _Feet.fins;
  _mat(c, animal);
  c.save();
  c.translate(0.14, 0);
  _tailAlong(
    c,
    coat,
    Path()
      ..moveTo(0.56, -1.5)
      ..cubicTo(0.86, -1.9, 1.16, -1.8, 1.2, -2.1),
  );
  void leg(double x) => _bentLeg(
    c,
    coat,
    Offset(0.4 + x * 0.4, -1.28),
    Offset(0.86 + x * 0.6, -0.8),
    Offset(1.02 + x, -0.1),
  );
  if (!fins) leg(0.2);
  _limb(
    c,
    coat,
    const Offset(-0.5, -0.78),
    const Offset(-1.0, -0.6),
    const Offset(-1.44, -0.14),
  );
  _lyingTorso(
    c,
    coat,
    const Offset(-0.04, -1.06),
    -0.66,
    // a fan this low would sweep the floor, so it stays folded
    onBack: animal != ForestAnimal.peacock,
  );
  if (fins) {
    _tailFin(
      c,
      coat,
      Path()
        ..moveTo(0.3, -1.26)
        ..cubicTo(0.8, -1.3, 1.0, -0.8, 1.06, -0.24),
      1.0,
    );
  } else {
    leg(0);
    _haunch(c, coat, const Offset(0.4, -1.32), 0.64);
  }
  _limb(
    c,
    coat,
    const Offset(-0.42, -0.82),
    const Offset(-0.9, -0.44),
    const Offset(-1.3, -0.06),
    joined: true,
  );
  _matHead(
    c,
    animal,
    Offset(-0.52, -0.62 - (coat.sideFace ? 0.1 : 0)),
    -0.34,
    special,
    shoulder: const Offset(-0.2, -0.98),
  );
  c.restore();
});

/// Bridge: lying down, hips up.
void paintForestBridge(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final coat = _coatOf(animal);
  final fins = coat.feet == _Feet.fins;
  _mat(c, animal);
  void leg(double x) => _bentLeg(
    c,
    coat,
    Offset(0.62 + x * 0.6, -0.9),
    Offset(1.3 + x, -1.34),
    Offset(1.22 + x, -0.12),
  );
  if (!fins) leg(0.16);
  _lyingTorso(c, coat, const Offset(0.16, -0.7), -0.42, bellyUp: true);
  if (fins) {
    _tailFin(
      c,
      coat,
      Path()
        ..moveTo(0.44, -0.86)
        ..cubicTo(0.9, -1.16, 1.2, -0.8, 1.24, -0.24),
      1.2,
    );
  } else {
    leg(0);
  }
  _limb(
    c,
    coat,
    const Offset(-0.26, -0.5),
    const Offset(0.1, -0.24),
    const Offset(0.62, -0.12),
    joined: true,
  );
  _matHead(
    c,
    animal,
    const Offset(-0.86, -0.78),
    -0.2,
    special,
    shoulder: const Offset(-0.1, -0.6),
  );
});

/// A paw on the heart.
void paintForestHandOnHeart(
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
    Offset.zero,
    1,
    special: special,
    pose: ForestPose(
      face: 1,
      handL: side ? const Offset(0.34, -0.96) : const Offset(-0.62, -0.5),
      handR: side ? _pawsAtRest : const Offset(0.0, -0.82),
      elbowR: side ? null : const Offset(0.7, -0.62),
      headDrop: 0.04,
      headTilt: 0.06,
      calm: true,
    ),
  );
  final at = side ? const Offset(0.42, -0.9) : const Offset(0.0, -0.84);
  c.drawCircle(
    at,
    0.5,
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x88FFD0D8), Color(0x00FFD0D8)],
      ).createShader(Rect.fromCircle(center: at, radius: 0.5)),
  );
  _heart(c, at, 0.24);
});

/// In, slowly; and out, slower still.
void paintForestBreathing(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace;
  for (final (r, o) in const [(2.0, 0.1), (1.66, 0.14), (1.34, 0.18)]) {
    c.drawCircle(
      const Offset(0, -1.36),
      r,
      _fill(Color.fromRGBO(207, 235, 255, o)),
    );
  }
  _mat(c, animal, 1.1);
  paintForestFriend(
    c,
    animal,
    Offset.zero,
    1,
    special: special,
    pose: ForestPose(
      face: 1,
      sitting: true,
      crossed: true,
      calm: true,
      handL: Offset(-0.98, side ? -1.0 : -1.08),
      handR: Offset(0.98, side ? -1.0 : -1.08),
    ),
  );
  for (final s in [-1.0, 1.0]) {
    c.save();
    c.scale(s, 1);
    c.drawPath(
      Path()
        ..moveTo(1.24, -0.86)
        ..cubicTo(1.66, -1.3, 1.62, -1.9, 1.34, -2.24)
        ..moveTo(1.5, -2.24)
        ..lineTo(1.32, -2.27)
        ..lineTo(1.32, -2.08),
      _stroke(const Color(0xCCF4FCFF), 0.055),
    );
    c.restore();
  }
});
