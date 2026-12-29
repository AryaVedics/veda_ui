// Grandparents, with spectacles, silver hair and a shawl, and the parents of
// the family with their little ones.
part of 'forest_bodies.dart';

enum ForestElder { gran, grandpa }

// set only while a grandparent is being painted
ForestElder? _elder;
bool _floating = false; // someone held in the arms casts no shadow

/// Anything painted inside is a grandparent; a baby among them stays a baby.
void paintForestElderly(ForestElder who, void Function() paint) {
  final before = _elder;
  _elder = who;
  try {
    paintForestParent(
      who == ForestElder.gran ? ForestParent.mum : ForestParent.dad,
      paint,
    );
  } finally {
    _elder = before;
  }
}

const _silver = Color(0xFFF4F1EC), _silverEdge = Color(0xFFB9B4AC);
const _rim = Color(0xFFD9A93B);

/// Spectacles, brows and hair, drawn in the frame of the head.
void _elderly(Canvas canvas, ForestAnimal animal, _Coat coat, bool special) {
  if (_elder == null || _small) return;
  final eye = special ? const Offset(0.5, 0.03) : coat.eye;
  final r = coat.lidSize > 0.3
      ? 0.34
      : coat.smallFace
      ? 0.145
      : 0.2;
  final sides = coat.sideFace ? [1.0] : [-1.0, 1.0];
  for (final s in sides) {
    final at = Offset(s * eye.dx, eye.dy);
    canvas.drawCircle(at, r, _fill(const Color(0x22CFE8FF)));
    canvas.drawCircle(at, r, _stroke(const Color(0xFF7A5A1E), 0.065));
    canvas.drawCircle(at, r, _stroke(_rim, 0.035));
    if (coat.sideFace) {
      canvas.drawLine(
        at - Offset(r, 0.02),
        at - Offset(r + 0.26, 0.08),
        _stroke(_rim, 0.04),
      );
    }
    final brow = Path()
      ..moveTo(at.dx - 0.14, at.dy - r - 0.04)
      ..quadraticBezierTo(
        at.dx,
        at.dy - r - 0.15,
        at.dx + 0.14,
        at.dy - r - 0.03,
      );
    canvas.drawPath(brow, _stroke(_silverEdge, 0.1));
    canvas.drawPath(brow, _stroke(_silver, 0.07));
  }
  if (!coat.sideFace && eye.dx > r) {
    canvas.drawPath(
      Path()
        ..moveTo(-eye.dx + r, eye.dy)
        ..quadraticBezierTo(0, eye.dy - 0.1, eye.dx - r, eye.dy),
      _stroke(_rim, 0.04),
    );
  }
  final (crown, size) = _crown(animal, special);
  canvas.save();
  canvas.translate(crown.dx, crown.dy);
  canvas.scale(size);
  void hair(Path shape) {
    canvas.drawPath(shape, _stroke(_silverEdge, 0.05));
    canvas.drawPath(shape, _fill(_silver));
  }

  final strand = _stroke(_silverEdge, 0.025);
  if (_elder == ForestElder.gran) {
    // combed back from the brow, into a bun with a pin through it
    const red = Color(0xFFC0392B);
    canvas.drawLine(
      const Offset(-0.38, -0.36),
      const Offset(0.38, -0.12),
      _stroke(red, 0.05),
    );
    hair(
      Path()
        ..moveTo(-0.42, 0.1)
        ..cubicTo(-0.36, -0.16, 0.36, -0.16, 0.42, 0.1)
        ..quadraticBezierTo(0.2, 0.0, 0, 0.07)
        ..quadraticBezierTo(-0.2, 0.0, -0.42, 0.1)
        ..close(),
    );
    hair(
      Path()..addOval(
        Rect.fromCenter(
          center: const Offset(0, -0.24),
          width: 0.5,
          height: 0.42,
        ),
      ),
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: const Offset(0, -0.22),
        width: 0.34,
        height: 0.26,
      ),
      0.5,
      4.2,
      false,
      strand,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: const Offset(0.02, -0.21),
        width: 0.15,
        height: 0.11,
      ),
      2.6,
      4.2,
      false,
      strand,
    );
    for (final at in const [Offset(-0.38, -0.36), Offset(0.38, -0.12)]) {
      canvas.drawCircle(at, 0.06, _fill(red));
    }
  } else {
    // a soft quiff, a little thin these days
    hair(
      Path()
        ..moveTo(-0.3, 0.08)
        ..cubicTo(-0.38, -0.18, -0.12, -0.38, 0.26, -0.3)
        ..cubicTo(0.16, -0.25, 0.14, -0.2, 0.2, -0.16)
        ..cubicTo(0.3, -0.16, 0.36, -0.12, 0.4, -0.06)
        ..cubicTo(0.3, -0.08, 0.26, -0.04, 0.28, 0.08)
        ..quadraticBezierTo(0, -0.02, -0.3, 0.08)
        ..close(),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-0.18, 0.0)
        ..cubicTo(-0.18, -0.14, -0.06, -0.24, 0.08, -0.25)
        ..moveTo(0.0, -0.02)
        ..quadraticBezierTo(0.02, -0.12, 0.14, -0.13),
      strand,
    );
  }
  canvas.restore();
}

/// A shawl for gran, a waistcoat's collar of wool for grandpa.
void _shawl(Canvas canvas, double half) {
  final gran = _elder == ForestElder.gran;
  final wool = Color(gran ? 0xFFA0526B : 0xFF5E7A53);
  final trim = Color(gran ? 0xFFF3D38A : 0xFFE8D9B0);
  final cloth = Path()
    ..moveTo(-half - 0.14, -0.12)
    ..quadraticBezierTo(0, 0.12, half + 0.14, -0.12)
    ..quadraticBezierTo(half * 0.7, 0.34, 0, 0.56)
    ..quadraticBezierTo(-half * 0.7, 0.34, -half - 0.14, -0.12)
    ..close();
  canvas.drawPath(cloth, _fill(wool));
  canvas.drawPath(cloth, _stroke(Color.lerp(wool, _ink, 0.3)!, 0.035));
  canvas.drawPath(
    Path()
      ..moveTo(-half, -0.02)
      ..quadraticBezierTo(-half * 0.6, 0.28, 0, 0.45)
      ..quadraticBezierTo(half * 0.6, 0.28, half, -0.02),
    _stroke(trim, 0.04),
  );
  canvas.drawCircle(const Offset(0, 0.3), 0.06, _fill(trim));
}

/// Where the middle of a thing held out in front is.
Offset _heldSpot(ForestAnimal animal, {bool sitting = false}) {
  final coat = _coats[animal]!;
  if (coat.profile != null) return Offset(1.02, sitting ? -1.3 : -1.24);
  if (coat.sideFace) return Offset(1.1, sitting ? -1.0 : -1.04);
  return Offset(0, sitting ? -0.52 : -0.62);
}

/// A friend with something held in front of the chest, in full view, the paws
/// round its edges at [grip]. Seen from the side it rests on a wing held out.
/// The [prop] is drawn about its middle, and stands 0.26 below it.
void _holding(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius,
  void Function(Canvas c, bool side) prop, {
  bool special = false,
  bool sitting = false,
  ForestMood mood = ForestMood.happy,
  bool calm = false,
  double headTilt = 0,
  Offset grip = const Offset(0.42, 0.1),
  double size = 1.2,
}) {
  final coat = _coatOf(animal), side = coat.sideFace;
  final at = _heldSpot(animal, sitting: sitting);
  final left = at + Offset(-grip.dx, grip.dy) * size;
  final right = at + grip * size;
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    pose: ForestPose(
      face: 1,
      sitting: sitting,
      handL: side ? const Offset(-0.66, -0.66) : left,
      handR: side ? at + const Offset(0.02, 0.3) : right,
      mood: mood,
      calm: calm,
      headTilt: headTilt,
    ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(side ? size * 0.9 : size);
  prop(canvas, side);
  canvas.restore();
  if (!side) {
    _grip(canvas, coat, left);
    _grip(canvas, coat, right);
  }
  canvas.restore();
}

/// How far each of two stands from the middle, so that beaks only just meet.
double _apart(ForestAnimal animal) => switch (animal) {
  ForestAnimal.stork => 1.44,
  ForestAnimal.crane => 1.14,
  ForestAnimal.dolphin => 1.08,
  ForestAnimal.monal => 0.98,
  ForestAnimal.elephant || ForestAnimal.fox => 1.1,
  _ => 1.02,
};

/// Grandpa or gran out for a stroll with a stick.
void paintForestStroll(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  ForestElder who = ForestElder.grandpa,
}) {
  final coat = _coats[animal]!, side = coat.sideFace;
  final hand = side ? const Offset(0.98, -0.96) : const Offset(0.92, -0.72);
  paintForestElderly(
    who,
    () => paintForestFriend(
      canvas,
      animal,
      ground,
      radius,
      special: _parentSpecial(
        animal,
        who == ForestElder.gran ? ForestParent.mum : ForestParent.dad,
        special,
      ),
      pose: ForestPose(
        face: 1,
        handR: hand,
        lean: 0.05,
        headTilt: 0.05,
        mood: ForestMood.happy,
      ),
    ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  final stick = Path()
    ..moveTo(hand.dx + 0.14, 0)
    ..lineTo(hand.dx + 0.02, hand.dy - 0.02)
    ..quadraticBezierTo(
      hand.dx - 0.02,
      hand.dy - 0.24,
      hand.dx - 0.18,
      hand.dy - 0.1,
    );
  canvas.drawPath(stick, _stroke(const Color(0xFF5A3A1E), 0.13));
  canvas.drawPath(stick, _stroke(const Color(0xFF9C6A34), 0.085));
  _grip(canvas, coat, hand);
  canvas.restore();
}

/// Gran knitting, the wool in a ball beside her.
void paintForestKnitting(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  final (wool, trim) = _wool(animal);
  final from = _heldSpot(animal, sitting: true) + const Offset(0.3, 0.24);
  const ball = Offset(1.5, -0.24);
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  final yarn = Path()
    ..moveTo(from.dx, from.dy)
    ..cubicTo(from.dx + 0.3, 0.14, 1.1, 0.16, ball.dx, -0.04);
  _oval(canvas, const Offset(1.5, 0), 0.6, 0.12, const Color(0x33000000));
  canvas.restore();
  paintForestElderly(
    ForestElder.gran,
    () => _holding(
      canvas,
      animal,
      ground,
      radius,
      special: _parentSpecial(animal, ForestParent.mum, special),
      sitting: true,
      calm: true,
      headTilt: 0.06,
      grip: const Offset(0.4, -0.06),
      (c, side) {
        // a scarf coming along nicely, on two needles
        final piece = Path()
          ..moveTo(-0.32, -0.12)
          ..lineTo(0.32, -0.12)
          ..lineTo(0.3, 0.28)
          ..quadraticBezierTo(0, 0.34, -0.3, 0.28)
          ..close();
        c.drawPath(piece, _stroke(Color.lerp(wool, _ink, 0.3)!, 0.05));
        c.drawPath(piece, _fill(wool));
        c.save();
        c.clipPath(piece);
        c.drawRect(const Rect.fromLTRB(-0.4, 0.04, 0.4, 0.13), _fill(trim));
        for (var row = 0; row < 5; row++) {
          for (var i = -4; i <= 4; i++) {
            final at = Offset(i * 0.08, -0.08 + row * 0.085);
            c.drawPath(
              Path()
                ..moveTo(at.dx - 0.03, at.dy - 0.02)
                ..lineTo(at.dx, at.dy + 0.02)
                ..lineTo(at.dx + 0.03, at.dy - 0.02),
              _stroke(Color.lerp(wool, _ink, 0.22)!, 0.014),
            );
          }
        }
        c.restore();
        for (final s in [-1.0, 1.0]) {
          final tip = Offset(s * 0.46, -0.4), end = Offset(-s * 0.26, -0.08);
          c.drawLine(tip, end, _stroke(const Color(0xFF8A93A0), 0.065));
          c.drawLine(tip, end, _stroke(const Color(0xFFDDE2E8), 0.035));
          c.drawCircle(tip, 0.06, _fill(const Color(0xFFD9544F)));
        }
      },
    ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  canvas.drawPath(yarn, _stroke(wool, 0.04));
  canvas.translate(ball.dx, ball.dy);
  canvas.drawCircle(Offset.zero, 0.285, _fill(Color.lerp(wool, _ink, 0.3)!));
  canvas.drawCircle(Offset.zero, 0.26, _fill(wool));
  canvas.clipPath(
    Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 0.26)),
  );
  final wind = _stroke(Color.lerp(wool, trim, 0.7)!, 0.025);
  for (final d in [0.1, 0.2, 0.3]) {
    canvas.drawCircle(Offset(-0.34, -0.2), 0.16 + d, wind);
    canvas.drawCircle(Offset(0.36, 0.26), 0.04 + d, wind);
  }
  canvas.restore();
}

/// A grandparent reading aloud, and a little one listening.
void paintForestStorytime(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  ForestElder who = ForestElder.grandpa,
}) {
  final side = _coats[animal]!.sideFace;
  paintForestElderly(
    who,
    () => _holding(
      canvas,
      animal,
      ground - Offset((side ? 0.96 : 0.8) * radius, 0),
      radius,
      special: _parentSpecial(
        animal,
        who == ForestElder.gran ? ForestParent.mum : ForestParent.dad,
        special,
      ),
      sitting: true,
      headTilt: 0.08,
      grip: const Offset(0.46, 0.04),
      size: 1,
      (c, side) => paintBook(c, const Offset(0, -0.04), 1.05),
    ),
  );
  paintForestFriend(
    canvas,
    animal,
    ground + Offset(1.08 * radius, 0),
    radius,
    special: special,
    baby: true,
    pose: const ForestPose(
      sitting: true,
      face: -1,
      headTilt: -0.14,
      handL: Offset(-0.3, -0.5),
      handR: Offset(0.3, -0.5),
      mood: ForestMood.gazing,
    ),
  );
}

/// Gran and grandpa side by side.
void paintForestOldFriends(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  // hand in hand, after all these years
  final side = _coats[animal]!.sideFace;
  final gap = _apart(animal);
  const hand = -0.56;
  for (final (who, sex, s) in const [
    (ForestElder.gran, ForestParent.mum, -1.0),
    (ForestElder.grandpa, ForestParent.dad, 1.0),
  ]) {
    final size = 0.97 * _parentSize(animal, sex);
    final reach = Offset(-s * gap / size, hand / size);
    paintForestElderly(
      who,
      () => paintForestFriend(
        canvas,
        animal,
        ground + Offset(s * gap * radius, 0),
        radius * size,
        special: _parentSpecial(animal, sex, special),
        pose: ForestPose(
          face: -s,
          headTilt: -s * 0.08,
          handL: s > 0 && !side ? reach : const Offset(-0.66, -0.66),
          handR: s < 0 && !side ? reach : const Offset(0.66, -0.66),
          mood: ForestMood.happy,
          tailLeft: s < 0,
        ),
      ),
    );
  }
  if (side) return;
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  for (final (who, x) in const [
    (ForestParent.dad, 0.05),
    (ForestParent.mum, -0.05),
  ]) {
    paintForestParent(
      who,
      () => _grip(canvas, _coatOf(animal), Offset(x, hand)),
    );
  }
  canvas.restore();
}

/// A parent with the baby snug in the arms. [rock] tilts them both.
void paintForestCarrying(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  double rock = 0,
  ForestParent who = ForestParent.mum,
}) => paintForestParent(
  who,
  () => _carrying(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    grown: _parentSpecial(animal, who, special),
    rock: rock,
  ),
);

void _carrying(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  required bool special,
  required bool grown,
  required double rock,
}) {
  final side = _coats[animal]!.sideFace;
  if (_coats[animal]!.profile != null) {
    // a chick rides on the back, down among the feathers
    _floating = true;
    paintForestFriend(
      canvas,
      animal,
      ground +
          Offset(animal == ForestAnimal.monal ? -0.74 : -0.52, -1.08) * radius,
      radius,
      special: special,
      baby: true,
      pose: const ForestPose(sitting: true, face: 1, calm: true),
    );
    _floating = false;
    paintForestFriend(
      canvas,
      animal,
      ground,
      radius,
      special: grown,
      pose: ForestPose(face: 1, headTilt: rock, mood: ForestMood.happy),
    );
    return;
  }
  // the baby sits in the crook of the arm, against the chest
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: grown,
    pose: ForestPose(
      face: 1,
      handL: side ? const Offset(-0.66, -0.66) : const Offset(0.16, -0.46),
      handR: side ? const Offset(1.16, -0.56) : const Offset(0.96, -0.5),
      headShift: -0.3,
      headTilt: 0.12 + rock,
      mood: ForestMood.happy,
    ),
  );
  final at = side ? const Offset(0.94, -0.26) : const Offset(0.6, -0.24);
  _floating = true;
  paintForestFriend(
    canvas,
    animal,
    ground + at * radius,
    radius * 0.74,
    special: special,
    baby: true,
    pose: const ForestPose(
      face: -1,
      headTilt: -0.22,
      calm: true,
      footL: Offset(-0.34, -0.2),
    ),
  );
  _floating = false;
  if (side) return;
  // the paws come round underneath
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  _grip(canvas, _coatOf(animal), const Offset(0.34, -0.36));
  _grip(canvas, _coatOf(animal), const Offset(0.94, -0.42));
  canvas.restore();
}

/// Spoon by spoon.
void paintForestFeeding(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  ForestParent who = ForestParent.dad,
}) => paintForestParent(
  who,
  () => _feeding(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    grown: _parentSpecial(animal, who, special),
  ),
);

void _feeding(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  required bool special,
  required bool grown,
}) {
  final side = _coats[animal]!.sideFace;
  final parent = ground - Offset((side ? 0.9 : 0.8) * radius, 0);
  final baby = ground + Offset((side ? 0.86 : 1.12) * radius, 0);
  final babyPose = ForestPose(
    sitting: true,
    face: -1,
    headTilt: side ? 0.3 : -0.06,
    handL: const Offset(-0.3, -0.5),
    handR: const Offset(0.3, -0.5),
    mood: ForestMood.wide,
  );
  // the baby's mouth, seen from its parent
  var mouth = Offset.zero;
  _asBaby(() {
    final coat = _coatOf(animal);
    mouth =
        _headAt(coat, babyPose) +
        Offset(
          0,
          _mouthAt(animal) * coat.headScale * youngFaceHeight(animal) + 0.1,
        );
  });
  final tip = (baby - parent) / radius + mouth * _babySize;
  final spoonAt = tip + const Offset(-0.7, 0.14);
  paintForestFriend(
    canvas,
    animal,
    parent,
    radius,
    special: grown,
    pose: ForestPose(
      face: 1,
      headTilt: side ? 0.3 : 0.1,
      handR: side ? const Offset(0.66, -0.66) : spoonAt,
      mood: ForestMood.happy,
      tailLeft: true,
    ),
  );
  paintForestFriend(
    canvas,
    animal,
    baby,
    radius,
    special: special,
    baby: true,
    pose: babyPose,
  );
  canvas.save();
  canvas.translate(parent.dx, parent.dy);
  canvas.scale(radius);
  if (side) {
    // from beak to beak, a berry
    final berry = switch (animal) {
      ForestAnimal.stork => const Offset(1.6, -1.98),
      ForestAnimal.crane => const Offset(1.31, -2.16),
      ForestAnimal.monal => const Offset(1.1, -1.8),
      _ => const Offset(1.16, -1.3),
    };
    canvas.drawCircle(berry, 0.13, _fill(const Color(0xFFA82A3E)));
    canvas.drawCircle(berry, 0.11, _fill(const Color(0xFFE0465E)));
    canvas.drawCircle(
      berry - const Offset(0.035, 0.04),
      0.03,
      _fill(Colors.white),
    );
    canvas.drawLine(
      berry - const Offset(0, 0.1),
      berry - const Offset(-0.05, 0.19),
      _stroke(const Color(0xFF4C9A55), 0.035),
    );
  } else {
    canvas.drawLine(spoonAt, tip, _stroke(const Color(0xFF7C8D99), 0.085));
    canvas.drawLine(spoonAt, tip, _stroke(const Color(0xFFC4D0D8), 0.05));
    _oval(canvas, tip, 0.27, 0.18, const Color(0xFF7C8D99));
    _oval(canvas, tip, 0.23, 0.14, const Color(0xFFC4D0D8));
    _oval(
      canvas,
      tip - const Offset(0, 0.04),
      0.18,
      0.11,
      const Color(0xFFF2A541),
    );
    _grip(canvas, _coatOf(animal), spoonAt);
  }
  canvas.restore();
}

/// Two parents and their baby between them.
void paintForestFamily(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  for (final (who, s) in const [
    (ForestParent.mum, -1.0),
    (ForestParent.dad, 1.0),
  ]) {
    paintForestParent(
      who,
      () => paintForestFriend(
        canvas,
        animal,
        ground + Offset(s * _apart(animal) * radius, -0.16 * radius),
        radius * 0.95 * _parentSize(animal, who),
        special: _parentSpecial(animal, who, special),
        pose: ForestPose(
          face: -s,
          headTilt: -s * 0.08,
          headShift: s * 0.12,
          mood: ForestMood.happy,
          tailLeft: s < 0,
        ),
      ),
    );
  }
  paintForestFriend(
    canvas,
    animal,
    ground + Offset(0, 0.14 * radius),
    radius,
    special: special,
    baby: true,
    pose: const ForestPose(
      sitting: true,
      face: 1,
      handL: Offset(-0.9, -0.8),
      handR: Offset(0.9, -0.8),
      mood: ForestMood.happy,
    ),
  );
}
