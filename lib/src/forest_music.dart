// The Vedafolk's band: bamboo flute, dhol, harmonium, little cymbals, and
// someone to sing.
part of 'forest_bodies.dart';

/// Where a side-on friend's beak or snout ends, from the middle of the head.
Offset _beakAt(ForestAnimal animal) => switch (animal) {
  ForestAnimal.crane => const Offset(0.36, -0.3),
  ForestAnimal.stork => const Offset(0.46, -0.24),
  ForestAnimal.monal => const Offset(0.5, -0.16),
  _ => const Offset(0.62, 0.3),
};

/// Playing a bamboo flute, held out to the side.
void paintForestFlute(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  double sway = 0,
}) {
  final coat = _coats[animal]!, side = coat.sideFace;
  final head = _headAt(coat, const ForestPose(face: 1));
  final mouth = side
      ? head + _beakAt(animal) + const Offset(-0.04, 0.12)
      : head + Offset(0, _mouthAt(animal) * coat.headScale + 0.04);
  // from the side the flute points down and forward, as a recorder does
  final from = mouth - (side ? Offset.zero : const Offset(0.22, 0.02));
  final to =
      mouth + (side ? const Offset(0.52, 0.62) : const Offset(1.22, 0.16));
  Offset on(double t) => Offset.lerp(from, to, t)!;
  void flute(Canvas c) {
    c.drawLine(from, to, _stroke(const Color(0xFF9C6A34), 0.15));
    c.drawLine(from, to, _stroke(const Color(0xFFDDAE6A), 0.115));
    for (final t in [0.04, 0.96]) {
      final dir = (to - from) / (to - from).distance;
      final n = Offset(-dir.dy, dir.dx) * 0.05;
      for (final d in [-0.02, 0.02]) {
        c.drawLine(
          on(t + d) - n,
          on(t + d) + n,
          _stroke(const Color(0xFFC0392B), 0.03),
        );
      }
    }
    for (final t in [0.46, 0.54, 0.62, 0.7, 0.78]) {
      c.drawCircle(
        on(t) - const Offset(0.0, 0.02),
        0.02,
        _fill(const Color(0xFF6B431C)),
      );
    }
    // a tassel at the end
    c.drawLine(
      on(0.97),
      on(0.97) + const Offset(0.03, 0.26),
      _stroke(const Color(0xFFC0392B), 0.05),
    );
  }

  final hand = side ? on(0.62) : on(0.52), other = on(0.76);
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    pose: side
        ? ForestPose(
            face: 1,
            calm: true,
            headTilt: sway,
            handL: hand + const Offset(-0.04, 0.04),
          )
        : ForestPose(
            calm: true,
            lean: sway,
            handL: hand + const Offset(0, 0.08),
            handR: other + const Offset(0, 0.02),
            elbowL: Offset(-0.06, math.max(hand.dy + 0.62, -0.72)),
            elbowR: Offset(1.02, math.max(hand.dy + 0.66, -0.66)),
            armsInFront: true,
          ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  if (!side) canvas.rotate(sway);
  flute(canvas);
  // the fingers come over the top of it
  if (!side && coat.feet != _Feet.claws) {
    for (final at in [
      hand + const Offset(0, 0.07),
      other + const Offset(0, 0.05),
    ]) {
      canvas.drawCircle(at, coat.arm * 0.4, _fill(coat.edge));
      canvas.drawCircle(
        at,
        coat.arm * 0.4 - 0.022,
        _fill(coat.hoofed || coat.paw != coat.limb ? coat.paw : coat.limb),
      );
    }
  }
  canvas.restore();
  _notes(
    canvas,
    ground +
        (side ? to + const Offset(0.1, -1.0) : to + const Offset(0.06, -0.5)) *
            radius,
    radius,
  );
}

void _notes(Canvas canvas, Offset at, double radius) {
  paintNote(canvas, at, radius * 0.9);
  paintNote(canvas, at + Offset(0.36, -0.42) * radius, radius * 0.7, two: true);
}

/// A dhol across the front, a stick in each paw. [beat] from 0 to 1 is one
/// stroke left and one right.
void paintForestDhol(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  double beat = 0.25,
}) {
  final coat = _coats[animal]!, side = coat.sideFace;
  final hit = math.sin(2 * math.pi * beat);
  final at = side
      ? Offset(forestHeldAt(animal, ForestPose.stand).dx + 0.16, -0.56)
      : const Offset(0, -0.6);
  final size = side ? 0.74 : 1.0;
  final handL = Offset(-1.0, -0.86 - 0.24 * math.max(0, hit));
  final handR = Offset(1.0, -0.86 - 0.24 * math.max(0, -hit));
  void drum(Canvas c) {
    if (!side) {
      // the strap goes up over the shoulder
      c.drawPath(
        Path()
          ..moveTo(-0.44, -0.72)
          ..quadraticBezierTo(-0.1, -1.0, 0.36, -1.14),
        _stroke(const Color(0xFFC0392B), 0.08),
      );
    }
    paintDhol(c, at, size);
  }

  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    held: drum,
    pose: ForestPose(
      face: 1,
      handL: handL,
      handR: handR,
      mood: ForestMood.happy,
      headTilt: 0.07 * hit,
      footR: Offset(0.32, hit < 0 ? -0.18 : -0.1),
    ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  if (side) {
    final stick = at + Offset(-0.34, -0.72);
    canvas.drawLine(
      stick,
      at + const Offset(-0.1, -0.36),
      _stroke(const Color(0xFFE8C48A), 0.06),
    );
  } else {
    for (final (hand, s) in [(handL, -1.0), (handR, 1.0)]) {
      canvas.drawLine(
        hand + Offset(s * 0.1, -0.12),
        Offset(s * 0.62, -0.62 + (hand.dy + 0.86) * 0.7),
        _stroke(const Color(0xFFE8C48A), 0.065),
      );
      _grip(canvas, coat, hand);
    }
  }
  canvas.restore();
}

/// A two-headed drum lying on its side, laced with rope.
void paintDhol(Canvas canvas, Offset at, double size) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  final barrel = Path()
    ..moveTo(-0.5, -0.27)
    ..quadraticBezierTo(0, -0.44, 0.5, -0.27)
    ..lineTo(0.5, 0.27)
    ..quadraticBezierTo(0, 0.44, -0.5, 0.27)
    ..close();
  canvas.drawPath(barrel, _fill(const Color(0xFF9A4B2A)));
  canvas.save();
  canvas.clipPath(barrel);
  _oval(canvas, const Offset(0, -0.26), 1.1, 0.26, const Color(0x33FFFFFF));
  final rope = Path()..moveTo(-0.5, -0.3);
  for (var i = 1; i <= 8; i++) {
    rope.lineTo(-0.5 + i * 0.125, i.isOdd ? 0.34 : -0.34);
  }
  canvas.drawPath(rope, _stroke(const Color(0xFFF6E2BC), 0.035));
  canvas.restore();
  for (final s in [-1.0, 1.0]) {
    _oval(canvas, Offset(s * 0.5, 0), 0.24, 0.64, const Color(0xFFF2B63A));
    _oval(canvas, Offset(s * 0.53, 0), 0.17, 0.52, const Color(0xFFFFF3DC));
    _oval(canvas, Offset(s * 0.54, 0), 0.08, 0.24, const Color(0xFF5A3A2A));
  }
  canvas.restore();
}

/// Sitting at a harmonium, one paw on the keys and one on the bellows.
void paintForestHarmonium(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  double pump = 0.5,
}) {
  final side = _coats[animal]!.sideFace;
  final at = Offset(side ? 0.98 : 0, 0.1);
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    pose: ForestPose(
      sitting: true,
      crossed: true,
      face: 1,
      calm: true,
      headTilt: 0.07,
      handL: side ? Offset(at.dx - 0.26, -0.62) : const Offset(-0.34, -0.62),
      handR: side ? const Offset(0.66, -0.66) : const Offset(0.66, -0.62),
      armsInFront: false,
    ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  paintHarmonium(canvas, at, side ? 0.72 : 1, pump: pump);
  if (!side) {
    final coat = _coats[animal]!;
    if (coat.feet != _Feet.claws) {
      for (final p in [
        const Offset(-0.3, -0.56),
        Offset(0.62, -0.68 - 0.06 * pump),
      ]) {
        _grip(canvas, coat, p);
      }
    }
  }
  canvas.restore();
  _notes(canvas, ground + Offset(side ? 1.5 : 1.12, -1.1) * radius, radius);
}

/// Seen from the front, its bottom edge at [at].
void paintHarmonium(
  Canvas canvas,
  Offset at,
  double size, {
  double pump = 0.5,
}) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  const wood = Color(0xFF9A5A30),
      dark = Color(0xFF6E3C1E),
      gold = Color(0xFFE8C36A);
  RRect box(double l, double t, double r, double b) =>
      RRect.fromLTRBR(l, t, r, b, const Radius.circular(0.05));
  // the bellows stand up behind
  for (var i = 0; i < 4; i++) {
    final y = -0.56 - (0.035 + 0.02 * pump) * i;
    canvas.drawRRect(
      box(-0.6, y - 0.04, 0.7, y + 0.03),
      _fill(i.isEven ? const Color(0xFFC0392B) : const Color(0xFF93281D)),
    );
  }
  final lid = -0.56 - (0.035 + 0.02 * pump) * 4;
  canvas.drawRRect(box(-0.63, lid - 0.05, 0.73, lid + 0.03), _fill(wood));
  canvas.drawRRect(box(-0.84, -0.56, 0.84, 0), _fill(dark));
  canvas.drawRRect(box(-0.8, -0.38, 0.8, -0.04), _fill(wood));
  // the keys, facing the player, show as a row along the top
  canvas.drawRect(
    const Rect.fromLTRB(-0.74, -0.55, 0.74, -0.41),
    _fill(const Color(0xFFFFF8E8)),
  );
  for (var i = 1; i < 14; i++) {
    final x = -0.74 + i * 1.48 / 14;
    canvas.drawLine(
      Offset(x, -0.54),
      Offset(x, -0.42),
      _stroke(const Color(0xFFB8A98C), 0.012),
    );
    if (!const [3, 7, 10].contains(i)) {
      canvas.drawRect(
        Rect.fromLTRB(x - 0.028, -0.55, x + 0.028, -0.47),
        _fill(_ink),
      );
    }
  }
  // brass flowers on the front
  for (final x in [-0.46, 0.0, 0.46]) {
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      canvas.drawCircle(
        Offset(x + math.cos(a) * 0.07, -0.21 + math.sin(a) * 0.07),
        0.038,
        _fill(gold),
      );
    }
    canvas.drawCircle(Offset(x, -0.21), 0.035, _fill(dark));
  }
  canvas.restore();
}

/// A pair of little brass cymbals, [apart] from 0 (together) to 1.
void paintForestCymbals(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  double apart = 0.5,
}) {
  final coat = _coats[animal]!, side = coat.sideFace;
  final gap = 0.14 + 0.3 * apart;
  final middle = side
      ? forestHeldAt(animal, ForestPose.stand) + const Offset(0.16, -0.02)
      : const Offset(0, -0.74);
  void cymbal(Canvas c, double s) {
    c.save();
    c.translate(middle.dx + s * (side ? gap * 0.5 : gap), middle.dy);
    c.rotate(s * -0.24);
    if (!side) c.scale(1.2);
    _oval(c, Offset.zero, 0.2, 0.5, const Color(0xFFB9862B));
    _oval(c, Offset(-s * 0.025, 0), 0.15, 0.45, const Color(0xFFF2CB62));
    _oval(c, Offset(s * 0.07, 0), 0.12, 0.17, const Color(0xFFD9A63F));
    c.restore();
  }

  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    held: side
        ? (c) {
            cymbal(c, -1);
            cymbal(c, 1);
          }
        : (_) {},
    pose: ForestPose(
      face: 1,
      handL: middle + Offset(-gap - 0.2, 0.02),
      handR: middle + Offset(gap + 0.2, 0.02),
      headTilt: 0.06,
      footL: const Offset(-0.36, -0.2),
      mood: ForestMood.happy,
    ),
  );
  if (!side) {
    // each on the inside of a paw
    canvas.save();
    canvas.translate(ground.dx, ground.dy);
    canvas.scale(radius);
    cymbal(canvas, -1);
    cymbal(canvas, 1);
    canvas.restore();
  }
  if (apart < 0.8) {
    canvas.save();
    canvas.translate(ground.dx, ground.dy);
    canvas.scale(radius);
    for (final a in [-0.5, 0.0, 0.5]) {
      final way = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(
        middle + way * 0.36,
        middle + way * 0.5,
        _stroke(const Color(0xFFFFE3A6), 0.045),
      );
    }
    canvas.restore();
  }
}

/// Singing out, one paw to the sky.
void paintForestSinging(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  final side = _coats[animal]!.sideFace;
  final pose = ForestPose(
    face: 1,
    handL: side ? const Offset(-1.02, -1.3) : const Offset(-0.08, -0.72),
    handR: side ? const Offset(0.66, -0.66) : const Offset(1.12, -1.28),
    headTilt: side ? -0.16 : 0.08,
    mood: ForestMood.laugh,
  );
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    pose: pose,
  );
  _notes(
    canvas,
    ground + Offset(side ? 1.3 : 1.2, side ? -2.5 : -2.0) * radius,
    radius,
  );
}
