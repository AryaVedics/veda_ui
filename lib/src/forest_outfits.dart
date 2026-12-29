// Dressed for the day: woolly hats and scarves, marigolds for Diwali, party
// hats, and the colours of Holi. Anything painted inside [paintForestDressed]
// wears the outfit, so it goes with every pose, pair and baby.
part of 'forest_bodies.dart';

enum ForestOutfit {
  none,
  winter,
  diwali,
  birthday,
  santa,
  graduate,
  wedding,
  doctor,
  chef,
  farmer,
  postie,
  astronaut,
  hero,
  witch,
}

// set only while someone dressed is being painted
ForestOutfit _outfit = ForestOutfit.none;

void paintForestDressed(ForestOutfit outfit, void Function() paint) {
  final before = _outfit;
  _outfit = outfit;
  try {
    paint();
  } finally {
    _outfit = before;
  }
}

/// Two wool colours for each friend, so that a crowd is a cheerful mix.
(Color, Color) _wool(ForestAnimal animal) {
  const mixes = [
    (Color(0xFFD9544F), Color(0xFFFFF1DA)),
    (Color(0xFF3F7FB8), Color(0xFFF4D06A)),
    (Color(0xFF3FA08A), Color(0xFFFFE3D0)),
    (Color(0xFFE2A03A), Color(0xFF7A4A9E)),
    (Color(0xFF8A5FB5), Color(0xFFF7D7E6)),
  ];
  return mixes[(animal.index * 3 + animal.index ~/ 5) % mixes.length];
}

/// The top of the head, where a hat sits, and how big it should be.
(Offset, double) _crown(ForestAnimal animal, bool special) => switch (animal) {
  ForestAnimal.elephant => (const Offset(0, -0.64), 0.94),
  ForestAnimal.panda => (Offset(0, special ? -0.64 : -0.65), 1),
  ForestAnimal.lion => (const Offset(0, -0.86), 1.16),
  ForestAnimal.peacock => (const Offset(0, -0.26), 0.66),
  ForestAnimal.hippo => (const Offset(0, -0.68), 0.8),
  ForestAnimal.owl => (const Offset(0, -0.84), 0.9),
  ForestAnimal.fox => (const Offset(0, -0.72), 0.8),
  ForestAnimal.llama => (const Offset(0, -0.74), 0.72),
  ForestAnimal.crane when _front => (const Offset(0, -0.6), 0.58),
  ForestAnimal.stork when _front => (const Offset(0, -0.62), 0.6),
  ForestAnimal.dolphin when _front => (const Offset(0, -0.56), 0.92),
  ForestAnimal.crane => (const Offset(-0.44, -0.58), 0.56),
  ForestAnimal.stork => (const Offset(-0.32, -0.6), 0.58),
  ForestAnimal.monal when _front => (const Offset(0, -0.62), 0.66),
  ForestAnimal.monal => (const Offset(-0.2, -0.6), 0.62),
  ForestAnimal.dolphin => (const Offset(-0.32, -0.54), 0.92),
  ForestAnimal.koala => (const Offset(0, -0.62), 0.92),
  ForestAnimal.orangutan => (const Offset(0, -0.8), 1),
  ForestAnimal.horse => (const Offset(0, -0.8), 0.68),
  ForestAnimal.gorilla => (const Offset(0, -0.88), 0.92),
  ForestAnimal.kiwi => (const Offset(0, -0.72), 1),
  ForestAnimal.capybara => (const Offset(0, -0.62), 0.9),
  ForestAnimal.camel => (const Offset(0, -0.9), 0.82),
  ForestAnimal.penguin => (const Offset(0, -0.72), 1),
  ForestAnimal.falcon => (const Offset(0, -0.74), 1),
  ForestAnimal.onager => (const Offset(0, -0.74), 0.66),
  ForestAnimal.bison => (const Offset(0, -0.82), 0.96),
  ForestAnimal.wolf => (const Offset(0, -0.8), 0.7),
  _ => (const Offset(0, -0.64), 0.94),
};

/// Drawn in the frame of the head, over it.
void _onHead(Canvas canvas, ForestAnimal animal, _Coat coat, bool special) {
  if (_outfit == ForestOutfit.none || _outfit == ForestOutfit.diwali) {
    return;
  }
  final (at, size) = _crown(animal, special);
  // a cub has no mane, nor a calf, to lift a hat
  final low = _small && (animal == ForestAnimal.lion) ? 0.2 : 0.0;
  canvas.save();
  final face = _small ? youngFaceHeight(animal) : 1.0;
  canvas.translate(at.dx, 0.9 * (1 - face) + at.dy * face + low);
  canvas.rotate(coat.sideFace ? -0.2 : 0);
  canvas.scale(size);
  if (_moreHats(canvas, animal)) return canvas.restore();
  final (wool, trim) = _wool(animal);
  if (_outfit == ForestOutfit.santa) {
    final hat = Path()
      ..moveTo(-0.5, 0.02)
      ..cubicTo(-0.4, -0.6, 0.16, -0.86, 0.66, -0.5)
      ..quadraticBezierTo(0.34, -0.46, 0.46, 0.02)
      ..quadraticBezierTo(0, -0.12, -0.5, 0.02)
      ..close();
    canvas.drawPath(hat, _fill(const Color(0xFFD9362E)));
    final brim = Path()
      ..moveTo(-0.52, 0.05)
      ..quadraticBezierTo(0, -0.11, 0.5, 0.05);
    canvas.drawPath(brim, _stroke(const Color(0xFFD3DCE4), 0.22));
    canvas.drawPath(brim, _stroke(Colors.white, 0.18));
    canvas.drawCircle(const Offset(0.68, -0.48), 0.13, _fill(Colors.white));
  } else if (_outfit == ForestOutfit.winter) {
    final dome = Path()
      ..moveTo(-0.52, 0.04)
      ..cubicTo(-0.54, -0.72, 0.54, -0.72, 0.52, 0.04)
      ..quadraticBezierTo(0, -0.12, -0.52, 0.04)
      ..close();
    canvas.drawPath(dome, _fill(wool));
    canvas.save();
    canvas.clipPath(dome);
    // a zigzag knitted into it
    final zig = Path()..moveTo(-0.6, -0.24);
    for (var i = 0; i < 9; i++) {
      zig.lineTo(-0.52 + 0.13 * i, i.isEven ? -0.34 : -0.22);
    }
    canvas.drawPath(zig, _stroke(trim, 0.05));
    canvas.restore();
    final band = Path()
      ..moveTo(-0.52, 0.05)
      ..quadraticBezierTo(0, -0.11, 0.52, 0.05);
    canvas.drawPath(band, _stroke(Color.lerp(trim, _ink, 0.16)!, 0.24));
    canvas.drawPath(band, _stroke(trim, 0.2));
    final m = band.computeMetrics().first;
    for (var i = 0; i < 10; i++) {
      _across(
        canvas,
        m,
        (i + 0.5) / 10,
        0.07,
        0.018,
        Color.lerp(trim, _ink, 0.2)!,
      );
    }
    for (var i = 0; i < 9; i++) {
      final a = i * 2 * math.pi / 9;
      canvas.drawCircle(
        Offset(math.cos(a) * 0.1, -0.6 + math.sin(a) * 0.1),
        0.08,
        _fill(i.isEven ? trim : Color.lerp(trim, _ink, 0.1)!),
      );
    }
    canvas.drawCircle(const Offset(0, -0.6), 0.1, _fill(trim));
  } else {
    canvas.rotate(0.12);
    final cone = Path()
      ..moveTo(-0.32, 0.06)
      ..quadraticBezierTo(0, 0.16, 0.32, 0.06)
      ..lineTo(0, -0.84)
      ..close();
    canvas.drawPath(cone, _fill(wool));
    canvas.save();
    canvas.clipPath(cone);
    for (final y in [-0.08, -0.36, -0.62]) {
      canvas.drawLine(
        Offset(-0.4, y + 0.1),
        Offset(0.4, y - 0.08),
        _stroke(trim, 0.08),
      );
    }
    canvas.restore();
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(
        const Offset(0, -0.84),
        const Offset(0, -0.84) + Offset(math.cos(a), math.sin(a)) * 0.13,
        _stroke(const Color(0xFFF6D36B), 0.045),
      );
    }
  }
  canvas.restore();
}

/// What hangs round the neck, drawn before the head so the chin is over it.
void _aroundNeck(Canvas canvas, ForestAnimal animal, _Coat coat, Offset head) {
  final old = _elder != null && !_small;
  if (!old && !_collared) return;
  // from the head to the shoulders, however long the chin
  final chin =
      head.dy + (_small ? 0.7 * coat.headScale : 0.72 + coat.lift * 0.9);
  canvas.save();
  canvas.translate(head.dx, chin);
  if (coat.feet == _Feet.fins) {
    canvas.translate(0.02, -0.02);
    canvas.scale(1.2);
  }
  if (old) {
    _shawl(canvas, coat.width * 0.4);
  } else if (_outfit == ForestOutfit.winter) {
    _scarf(canvas, animal, coat.width * 0.42);
  } else if (!_moreNeckwear(canvas, coat.width * 0.36, 0.62)) {
    _garland(canvas, coat.width * 0.36, 0.62);
  }
  canvas.restore();
}

void _aroundLongNeck(Canvas canvas, ForestAnimal animal) {
  final old = _elder != null && !_small;
  if (!old && !_collared) return;
  final (at, w) = switch (animal) {
    ForestAnimal.crane when _front => (const Offset(0, 0.42), 0.2),
    ForestAnimal.stork when _front => (const Offset(0, 0.4), 0.21),
    ForestAnimal.crane => (const Offset(-0.33, 0.36), 0.25),
    ForestAnimal.stork => (const Offset(-0.33, 0.3), 0.27),
    // his neck is painted along with his face
    ForestAnimal.peacock => (const Offset(0, 0.74), 0.32),
    ForestAnimal.monal when _front => (const Offset(0, 0.3), 0.4),
    _ => (const Offset(-0.2, 0.36), 0.34),
  };
  canvas.save();
  canvas.translate(at.dx, at.dy);
  if (old) {
    _shawl(canvas, w);
  } else if (_outfit == ForestOutfit.winter) {
    _scarf(canvas, animal, w);
  } else if (!_moreNeckwear(canvas, w, 0.42)) {
    _garland(canvas, w, 0.42);
  }
  canvas.restore();
}

void _scarf(Canvas canvas, ForestAnimal animal, double half) {
  final (wool, trim) = _wool(animal);
  final dark = Color.lerp(wool, _ink, 0.25)!;
  // the end hangs down in front, with a fringe
  final end = Path()
    ..moveTo(half * 0.4, 0.04)
    ..quadraticBezierTo(half * 0.62, 0.26, half * 0.56, 0.5);
  for (final dx in [-0.08, -0.03, 0.03, 0.08]) {
    canvas.drawLine(
      Offset(half * 0.56 + dx, 0.5),
      Offset(half * 0.56 + dx * 1.2, 0.64),
      _stroke(trim, 0.035),
    );
  }
  canvas.drawPath(end, _stroke(dark, 0.27)..strokeCap = StrokeCap.butt);
  canvas.drawPath(end, _stroke(wool, 0.23)..strokeCap = StrokeCap.butt);
  final m = end.computeMetrics().first;
  for (final t in [0.62, 0.84]) {
    _across(canvas, m, t, 0.085, 0.05, trim);
  }
  final wrap = Path()
    ..moveTo(-half, -0.06)
    ..quadraticBezierTo(0, 0.2, half, -0.06);
  canvas.drawPath(wrap, _stroke(dark, 0.29));
  canvas.drawPath(wrap, _stroke(wool, 0.25));
  final w = wrap.computeMetrics().first;
  for (final t in [0.12, 0.32, 0.52, 0.72, 0.92]) {
    _across(canvas, w, t, 0.09, 0.05, trim);
  }
}

/// A string of marigolds, orange and gold by turns.
void _garland(Canvas canvas, double half, double drop) {
  final m =
      (Path()
            ..moveTo(-half, -0.1)
            ..cubicTo(-half, drop * 0.9, -half * 0.5, drop, 0, drop)
            ..cubicTo(half * 0.5, drop, half, drop * 0.9, half, -0.1))
          .computeMetrics()
          .first;
  final n = math.max(9, (m.length / 0.13).round());
  for (var i = 0; i <= n; i++) {
    final at = m.getTangentForOffset(m.length * i / n)!.position;
    _marigold(canvas, at, 0.088, i.isEven);
  }
}

void _marigold(Canvas canvas, Offset at, double r, bool deep) {
  final c = Color(deep ? 0xFFF08A24 : 0xFFF9BE3B);
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    canvas.drawCircle(
      at + Offset(math.cos(a), math.sin(a)) * r * 0.62,
      r * 0.46,
      _fill(Color.lerp(c, _ink, 0.14)!),
    );
  }
  canvas.drawCircle(at, r * 0.76, _fill(c));
  canvas.drawCircle(at, r * 0.36, _fill(Color.lerp(c, Colors.white, 0.3)!));
}

/// Marigolds on, and a clay lamp in both paws.
void paintForestLamp(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  bool baby = false,
}) {
  final side = _coats[animal]!.sideFace;
  const pose = ForestPose(
    handL: Offset(-0.36, -0.44),
    handR: Offset(0.36, -0.44),
    face: 1,
    calm: true,
  );
  paintForestDressed(
    ForestOutfit.diwali,
    () => paintForestFriend(
      canvas,
      animal,
      ground,
      radius,
      special: special,
      baby: baby,
      pose: pose,
      held: (c) => paintDiya(
        c,
        (side ? forestHeldAt(animal, pose) : const Offset(0, -0.46)) +
            const Offset(0, -0.06),
        1,
      ),
    ),
  );
}

/// A little clay lamp, lit; [at] is the middle of the bowl.
void paintDiya(Canvas canvas, Offset at, double size) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  canvas.drawCircle(
    const Offset(0, -0.26),
    0.7,
    Paint()
      ..shader =
          const RadialGradient(
            colors: [Color(0x99FFD76A), Color(0x33FFC04A), Color(0x00FFC04A)],
            stops: [0, 0.45, 1],
          ).createShader(
            Rect.fromCircle(center: const Offset(0, -0.26), radius: 0.7),
          ),
  );
  canvas.drawPath(
    Path()
      ..moveTo(-0.32, -0.08)
      ..quadraticBezierTo(0, 0.02, 0.32, -0.08)
      ..quadraticBezierTo(0.26, 0.2, 0, 0.2)
      ..quadraticBezierTo(-0.26, 0.2, -0.32, -0.08)
      ..close(),
    _fill(const Color(0xFFB4562E)),
  );
  _oval(canvas, const Offset(0, -0.08), 0.62, 0.13, const Color(0xFFD9824E));
  _oval(canvas, const Offset(0, -0.075), 0.5, 0.08, const Color(0xFF8A3B1C));
  for (final x in [-0.17, 0.0, 0.17]) {
    canvas.drawCircle(
      Offset(x, 0.08 - x.abs() * 0.12),
      0.026,
      _fill(const Color(0xFFF9D98A)),
    );
  }
  for (final (s, c) in const [
    (1.0, Color(0xFFF59A2E)),
    (0.66, Color(0xFFFFD75E)),
    (0.34, Color(0xFFFFF7DC)),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(0, -0.08 - 0.38 * s)
        ..cubicTo(0.17 * s, -0.08 - 0.16 * s, 0.11 * s, -0.08, 0, -0.08)
        ..cubicTo(
          -0.11 * s,
          -0.08,
          -0.17 * s,
          -0.08 - 0.16 * s,
          0,
          -0.08 - 0.38 * s,
        )
        ..close(),
      _fill(c),
    );
  }
  canvas.restore();
}

/// Marigolds on, waving a sparkler. [t] makes the sparks dance, 0 to 1.
void paintForestSparkler(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  double t = 0,
}) {
  final side = _coats[animal]!.sideFace;
  // a long beak needs the wing well out of its way
  final hand = side ? const Offset(-1.02, -1.3) : const Offset(1.08, -1.36);
  paintForestDressed(
    ForestOutfit.diwali,
    () => paintForestFriend(
      canvas,
      animal,
      ground,
      radius,
      special: special,
      pose: ForestPose(
        face: 1,
        handL: side ? hand : const Offset(-0.76, -0.8),
        handR: side ? const Offset(0.66, -0.66) : hand,
        lean: 0.03,
        headTilt: side ? 0 : -0.07,
        mood: ForestMood.happy,
      ),
    ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  final out = side ? const Offset(-0.24, -0.52) : const Offset(0.22, -0.54);
  final tip = hand + out;
  canvas.drawLine(hand, tip, _stroke(const Color(0xFFB9BCC4), 0.045));
  paintSparks(canvas, tip, 0.62, t: t);
  if (!side) _grip(canvas, _coats[animal]!, hand);
  canvas.restore();
}

/// A burst of gold sparks.
void paintSparks(Canvas canvas, Offset at, double size, {double t = 0}) {
  canvas.drawCircle(
    at,
    size,
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xAAFFE9A8), Color(0x33FFD15C), Color(0x00FFD15C)],
      ).createShader(Rect.fromCircle(center: at, radius: size)),
  );
  for (var i = 0; i < 18; i++) {
    final a = i * 2 * math.pi / 18 + t * 1.7;
    final reach =
        size * (0.44 + 0.4 * ((i * 7 + (t * 18).floor() * 5) % 9) / 9);
    final way = Offset(math.cos(a), math.sin(a));
    canvas.drawLine(
      at + way * size * 0.12,
      at + way * reach,
      _stroke(Color(i.isEven ? 0xFFFFE08A : 0xFFFFF6D8), size * 0.035),
    );
    if (i % 3 == 0) {
      canvas.drawCircle(
        at + way * (reach + size * 0.12),
        size * 0.04,
        _fill(const Color(0xFFFFE9A8)),
      );
    }
  }
  canvas.drawCircle(at, size * 0.13, _fill(Colors.white));
}

const _powders = [
  Color(0xFFE8408A),
  Color(0xFFFFC02E),
  Color(0xFF35B36B),
  Color(0xFF2F8FE0),
  Color(0xFF9250C8),
  Color(0xFFFF7A33),
];

/// A cloud of powder, soft at the edge.
void paintPowder(Canvas canvas, Offset at, double size, Color color) {
  for (final (dx, dy, r, o) in const [
    (0.0, 0.0, 0.6, 0.5), (-0.4, 0.12, 0.42, 0.42), (0.42, 0.06, 0.44, 0.42), //
    (0.12, -0.36, 0.4, 0.38), (-0.26, -0.28, 0.34, 0.34),
  ]) {
    canvas.drawCircle(
      at + Offset(dx, dy) * size,
      r * size,
      Paint()
        ..color = color.withValues(alpha: o)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, size * 0.12),
    );
  }
  for (var i = 0; i < 9; i++) {
    final a = i * 2.4;
    canvas.drawCircle(
      at + Offset(math.cos(a), math.sin(a)) * size * (0.8 + 0.06 * i),
      size * (0.035 + 0.012 * (i % 3)),
      _fill(color),
    );
  }
}

/// Out in the colours at Holi: splashed all over and throwing more.
void paintForestHoli(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  bool baby = false,
}) {
  final coat = _coats[animal]!, side = coat.sideFace, first = animal.index;
  Color powder(int i) => _powders[(first + i) % _powders.length];
  paintPowder(
    canvas,
    ground + Offset(-1.0, -2.3) * radius,
    0.62 * radius,
    powder(0),
  );
  paintPowder(
    canvas,
    ground + Offset(1.02, -2.5) * radius,
    0.56 * radius,
    powder(2),
  );
  const pose = ForestPose(
    handL: Offset(-1.08, -1.4),
    handR: Offset(1.1, -1.56),
    footR: Offset(0.42, -0.24),
    lean: 0.04,
    face: 1,
    mood: ForestMood.laugh,
  );
  final area = Rect.fromCircle(
    center: ground - Offset(0, 1.6 * radius),
    radius: 3.2 * radius,
  );
  canvas.saveLayer(area, Paint());
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    baby: baby,
    pose: pose,
  );
  // splashes that stay on the friend and miss the eyes
  final k = baby ? _babySize * 1.15 : 1.0;
  for (final (i, (x, y, r)) in const [
    (-0.62, -2.06, 0.26), (0.5, -2.36, 0.24), (0.64, -1.52, 0.22), //
    (-0.3, -0.86, 0.3),
    (0.34, -0.6, 0.26),
    (-0.86, -1.2, 0.2),
    (0.86, -1.2, 0.2),
    (0.02, -0.3, 0.16), (-0.44, -1.4, 0.17),
  ].indexed) {
    final at =
        ground + Offset(x, y - (side ? 0 : coat.lift * 0.6)) * radius * k;
    final paint = Paint()
      ..color = powder(i).withValues(alpha: 0.72)
      ..blendMode = BlendMode.srcATop
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.03 * radius * k);
    canvas.drawCircle(at, r * radius * k, paint);
    for (var j = 0; j < 6; j++) {
      final a = j * 1.05 + i;
      canvas.drawCircle(
        at +
            Offset(math.cos(a), math.sin(a)) *
                radius *
                k *
                (r + 0.05 * (j % 3)),
        radius * k * r * (0.18 + 0.1 * (j % 2)),
        paint,
      );
    }
  }
  canvas.restore();
  paintPowder(
    canvas,
    ground + Offset(-1.2, -0.5) * radius,
    0.34 * radius,
    powder(3),
  );
  paintPowder(
    canvas,
    ground + Offset(1.26, -0.72) * radius,
    0.38 * radius,
    powder(4),
  );
}

/// Wrapped up warm, with a snowball ready.
void paintForestWinter(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  bool baby = false,
}) {
  final side = _coats[animal]!.sideFace;
  const pose = ForestPose(
    face: 1,
    handL: Offset(-0.36, -0.44),
    handR: Offset(0.36, -0.44),
    mood: ForestMood.happy,
  );
  paintForestDressed(
    ForestOutfit.winter,
    () => paintForestFriend(
      canvas,
      animal,
      ground,
      radius,
      special: special,
      baby: baby,
      pose: pose,
      held: (c) {
        final at = side ? forestHeldAt(animal, pose) : const Offset(0, -0.5);
        c.drawCircle(at, 0.25, _fill(const Color(0xFFCBDCEB)));
        c.drawCircle(at - const Offset(0.02, 0.03), 0.22, _fill(Colors.white));
      },
    ),
  );
}

/// A party hat, and a cupcake with one candle.
void paintForestBirthday(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  bool baby = false,
}) {
  final side = _coats[animal]!.sideFace;
  const pose = ForestPose(
    face: 1,
    handL: Offset(-0.36, -0.44),
    handR: Offset(0.36, -0.44),
    mood: ForestMood.happy,
  );
  paintForestDressed(
    ForestOutfit.birthday,
    () => paintForestFriend(
      canvas,
      animal,
      ground,
      radius,
      special: special,
      baby: baby,
      pose: pose,
      held: (c) => paintCupcake(
        c,
        side ? forestHeldAt(animal, pose) : const Offset(0, -0.5),
        0.95,
      ),
    ),
  );
}

void paintCupcake(Canvas canvas, Offset at, double size) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  canvas.drawPath(
    Path()
      ..moveTo(-0.24, -0.06)
      ..lineTo(0.24, -0.06)
      ..lineTo(0.17, 0.24)
      ..lineTo(-0.17, 0.24)
      ..close(),
    _fill(const Color(0xFF5FA8D8)),
  );
  for (final x in [-0.12, 0.0, 0.12]) {
    canvas.drawLine(
      Offset(x, -0.04),
      Offset(x * 0.76, 0.22),
      _stroke(const Color(0xFF3F86B8), 0.03),
    );
  }
  canvas.drawRect(
    const Rect.fromLTRB(-0.035, -0.6, 0.035, -0.3),
    _fill(const Color(0xFFF6D36B)),
  );
  _oval(canvas, const Offset(0, -0.68), 0.09, 0.17, const Color(0xFFF59A2E));
  _oval(canvas, const Offset(0, -0.66), 0.045, 0.09, const Color(0xFFFFF2B8));
  for (final (y, w) in [(-0.1, 0.58), (-0.22, 0.42), (-0.32, 0.24)]) {
    _oval(canvas, Offset(0, y), w, 0.2, const Color(0xFFF7B8CC));
    _oval(
      canvas,
      Offset(-w * 0.14, y - 0.03),
      w * 0.5,
      0.07,
      const Color(0x77FFFFFF),
    );
  }
  for (final (i, (x, y)) in const [
    (-0.18, -0.09),
    (0.02, -0.12),
    (0.19, -0.08),
    (-0.08, -0.23),
    (0.11, -0.24), //
  ].indexed) {
    canvas.drawCircle(Offset(x, y), 0.025, _fill(_powders[i]));
  }
  canvas.restore();
}
