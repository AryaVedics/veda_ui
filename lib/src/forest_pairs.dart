// Two Vedafolk together, and a friend busy with something: a toothbrush, a
// watering can, a pot of soup or soap bubbles.
part of 'forest_bodies.dart';

typedef ForestPair = ({
  ForestAnimal left,
  bool leftSpecial,
  ForestAnimal right,
  bool rightSpecial,
});

ForestPair forestPair(
  ForestAnimal left,
  ForestAnimal right, {
  bool leftSpecial = false,
  bool rightSpecial = false,
}) => (
  left: left,
  leftSpecial: leftSpecial,
  right: right,
  rightSpecial: rightSpecial,
);

/// Draws both at once, [gap] head units apart with [ground] in the middle.
void _both(
  Canvas canvas,
  ForestPair pair,
  Offset ground,
  double radius,
  double gap,
  ForestPose left,
  ForestPose right, {
  bool leftOnTop = false,
  bool happy = false,
}) {
  final side = Offset(gap / 2 * radius, 0);
  void one(bool isLeft) => paintForestFriend(
    canvas,
    isLeft ? pair.left : pair.right,
    isLeft ? ground - side : ground + side,
    radius,
    special: isLeft ? pair.leftSpecial : pair.rightSpecial,
    pose: isLeft ? left : right,
    happy: happy,
  );
  one(!leftOnTop);
  one(leftOnTop);
}

/// A beak or a snout from the side needs more room when it points inwards.
double _room(ForestPair pair) {
  double beak(ForestAnimal animal) => switch (animal) {
    ForestAnimal.stork => 0.95,
    ForestAnimal.crane => 0.85,
    _ => _coats[animal]!.sideFace ? 0.5 : 0,
  };
  return beak(pair.left) + beak(pair.right);
}

/// Walking side by side, holding hands.
void paintForestHandInHand(
  Canvas canvas,
  ForestPair pair,
  Offset ground,
  double radius,
) {
  final gap = 1.96 + _room(pair) * 0.6;
  // a folded wing only opens when it is raised a little
  final open =
      _coats[pair.left]!.profile != null || _coats[pair.right]!.profile != null;
  final hold = open ? -1.0 : -0.62;
  _both(
    canvas,
    pair,
    ground,
    radius,
    gap,
    ForestPose(
      handR: Offset(gap / 2, hold),
      footL: const Offset(-0.34, -0.2),
      tailLeft: true,
      headTilt: 0.07,
      face: 1,
    ),
    ForestPose(
      handL: Offset(-gap / 2, hold),
      footL: const Offset(-0.34, -0.2),
      headTilt: -0.07,
      face: -1,
    ),
  );
}

/// Paws meet high in the middle.
void paintForestHighFive(
  Canvas canvas,
  ForestPair pair,
  Offset ground,
  double radius,
) {
  final gap = 2.3 + math.min(_room(pair), 0.6) * 0.7;
  _both(
    canvas,
    pair,
    ground,
    radius,
    gap,
    ForestPose(
      handL: const Offset(-0.72, -0.8),
      handR: Offset(gap / 2 - 0.05, -1.5),
      footL: const Offset(-0.42, -0.24),
      tailLeft: true,
      hop: 0.1,
      headTilt: -0.06,
      mood: ForestMood.laugh,
      face: 1,
    ),
    ForestPose(
      handR: const Offset(0.72, -0.8),
      handL: Offset(-gap / 2 + 0.05, -1.5),
      footR: const Offset(0.42, -0.24),
      hop: 0.1,
      headTilt: 0.06,
      mood: ForestMood.laugh,
      face: -1,
    ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy - 1.66 * radius);
  canvas.scale(radius);
  for (var i = -2; i <= 2; i++) {
    final a = i * 0.5 - math.pi / 2;
    final d = Offset(math.cos(a), math.sin(a));
    canvas.drawLine(d * 0.32, d * 0.52, _stroke(const Color(0xFFFFE08A), 0.07));
  }
  canvas.restore();
}

/// The one on the left has a secret; the other listens.
void paintForestWhisper(
  Canvas canvas,
  ForestPair pair,
  Offset ground,
  double radius,
) {
  final gap =
      2.04 +
      _room(pair) * 0.8 +
      // ears and a fan reach over to the listener too
      switch (pair.left) {
        ForestAnimal.peacock => 0.4,
        ForestAnimal.elephant => 0.3,
        ForestAnimal.koala => 0.15,
        _ => 0.0,
      };
  _both(
    canvas,
    pair,
    ground,
    radius,
    gap,
    const ForestPose(
      handR: Offset(0.7, -1.32),
      elbowR: Offset(0.96, -0.78),
      lean: 0.07,
      headTilt: 0.08,
      tailLeft: true,
      calm: true,
      face: 1,
    ),
    const ForestPose(
      handL: Offset(-0.14, -0.7),
      handR: Offset(0.14, -0.7),
      headTilt: -0.12,
      mood: ForestMood.wide,
      face: -1,
    ),
    leftOnTop: true,
  );
}

/// Sitting and leaning on each other, content, or after a tiff with
/// [ForestMood.sad]. For animation, [leftHead] and [rightHead] move the heads
/// and set each mood, and either friend can be left out.
void paintForestBackToBack(
  Canvas canvas,
  ForestPair pair,
  Offset ground,
  double radius, {
  ForestMood mood = ForestMood.happy,
  ForestPose? leftHead,
  ForestPose? rightHead,
  bool showLeft = true,
  bool showRight = true,
}) {
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  final sides = [
    if (showLeft) (pair.left, pair.leftSpecial, -1.0),
    if (showRight) (pair.right, pair.rightSpecial, 1.0),
  ];
  // the tails lie behind both
  for (final (animal, _, s) in sides) {
    final coat = _coats[animal]!;
    canvas.save();
    canvas.translate(s * 0.55, 0);
    _shadow(canvas);
    canvas.restore();
    if (coat.sideFace) continue;
    canvas.save();
    canvas.scale(s, 1);
    if (coat.back == _Back.fan || coat.back == _Back.wings) {
      final wings = coat.back == _Back.wings;
      canvas.save();
      canvas.translate(wings ? 0.4 : 0.75, wings ? -0.4 : 0);
      _onBack(canvas, coat, ForestPose.sit, side: wings);
      canvas.restore();
    }
    if (coat.tail == _Tail.none) {
      canvas.restore();
      continue;
    }
    _tailAlong(
      canvas,
      coat,
      Path()
        ..moveTo(0.3, -0.2)
        ..cubicTo(-0.1, -0.02, -0.3, -0.1, -0.5, -0.05),
    );
    canvas.restore();
  }
  for (final (animal, _, s) in sides) {
    final coat = _coats[animal]!;
    if (coat.sideFace) {
      canvas.save();
      canvas.translate(s * (coat.profile == null ? 0.95 : 0.8), 0);
      final pose = ForestPose(sitting: true, face: s, mood: mood);
      coat.profile == null
          ? _finned(canvas, animal, coat, pose, happy: false)
          : _longNecked(canvas, animal, coat, pose, happy: false);
      canvas.restore();
      continue;
    }
    canvas.save();
    canvas.scale(s, 1);
    void leg(double x) => coat.feet == _Feet.claws
        ? _claw(canvas, coat, Offset(x + 0.86, -0.1), ahead: 1)
        : _bentLeg(
            canvas,
            coat,
            Offset(x + 0.62, -0.28),
            Offset(x + 0.96, -0.98),
            Offset(x + 1.12, -0.12),
          );
    leg(0.12);
    canvas.save();
    canvas.translate(0.5, 0);
    _sideTorso(
      canvas,
      coat,
      ForestPose.sit,
      onBack: coat.back == _Back.shoulder,
    );
    canvas.restore();
    leg(-0.04);
    _limb(
      canvas,
      coat,
      const Offset(0.5, -0.82),
      const Offset(0.62, -0.44),
      const Offset(1.0, -0.56),
      joined: true,
    );
    canvas.restore();
  }
  for (final (animal, special, s) in sides) {
    if (_coats[animal]!.sideFace) continue;
    canvas.save();
    canvas.translate(s * 0.9, 0);
    _head(
      canvas,
      animal,
      (s < 0 ? leftHead : rightHead) ??
          ForestPose(sitting: true, headTilt: -s * 0.08, mood: mood),
      special: special,
      happy: false,
    );
    canvas.restore();
  }
  canvas.restore();
}

/// The right one rides up on the left one's head, or on a long-necked back.
void paintForestPiggyback(
  Canvas canvas,
  ForestPair pair,
  Offset ground,
  double radius,
) {
  final carrier = _coats[pair.left]!, rider = _coats[pair.right]!;
  const walk = ForestPose(
    handL: Offset(-0.7, -0.72),
    footL: Offset(-0.32, -0.18),
    face: 1,
  );
  final head = _headAt(carrier, walk), side = carrier.profile;
  // a bird's back has room for a smaller friend
  final small = side == null ? 0.56 : 0.46;
  // manes and crowns that stand up higher
  final tall = switch (pair.left) {
    ForestAnimal.camel || ForestAnimal.bison => 0.3,
    ForestAnimal.lion || ForestAnimal.horse || ForestAnimal.orangutan => 0.15,
    _ => 0.0,
  };
  final seat = side == null
      ? head + Offset(0, -0.6 * carrier.headScale - tall)
      : side.body + Offset(-0.45, -side.size.height * 0.2);
  void ride() => paintForestFriend(
    canvas,
    pair.right,
    ground + seat * radius,
    radius * small,
    special: pair.rightSpecial,
    pose: ForestPose(
      sitting: true,
      crossed: true,
      face: 1,
      mood: ForestMood.happy,
      handL: const Offset(-0.5, -0.2),
      handR: const Offset(0.5, -0.2),
    ),
  );
  // sitting behind the brow, so the head hides the legs
  if (side == null) ride();
  paintForestFriend(
    canvas,
    pair.left,
    ground,
    radius,
    special: pair.leftSpecial,
    pose: walk,
  );
  if (side != null) return ride();
  if (rider.sideFace) return;
  canvas.save();
  canvas.translate(ground.dx + head.dx * radius, ground.dy + head.dy * radius);
  canvas.scale(radius);
  for (final s in [-1.0, 1.0]) {
    canvas.save();
    canvas.translate(s * 0.3, -0.66 * carrier.headScale - tall);
    canvas.scale(small);
    _limb(
      canvas,
      rider,
      Offset(0, -0.2),
      Offset(s * 0.05, -0.05),
      Offset(-s * 0.02, 0.1),
    );
    canvas.restore();
  }
  canvas.restore();
}

/// Where the mouth is under the middle of the face, in head units.
double _mouthAt(ForestAnimal animal) => switch (animal) {
  ForestAnimal.lion => 0.3,
  ForestAnimal.tiger || ForestAnimal.bear || ForestAnimal.polarBear => 0.38,
  ForestAnimal.panda || ForestAnimal.jaguar || ForestAnimal.redPanda => 0.4,
  ForestAnimal.llama || ForestAnimal.orangutan => 0.47,
  ForestAnimal.capybara || ForestAnimal.penguin => 0.52,
  ForestAnimal.gorilla || ForestAnimal.koala || ForestAnimal.hippo => 0.57,
  ForestAnimal.fox => 0.62,
  ForestAnimal.wolf || ForestAnimal.bison => 0.79,
  ForestAnimal.camel => 0.84,
  ForestAnimal.horse || ForestAnimal.onager => 0.91,
  ForestAnimal.elephant => 0.62,
  ForestAnimal.peacock => 0.24,
  ForestAnimal.owl => 0.2,
  ForestAnimal.falcon => 0.32,
  ForestAnimal.kiwi => 0.62,
  _ => 0.4,
};

/// Brushing teeth, or a beak, with a good foam.
void paintForestBrushing(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  final coat = _coats[animal]!;
  final head = _headAt(coat, const ForestPose(face: 1));
  // along the beak or the snout from the side
  final mouth = coat.sideFace
      ? head +
            switch (animal) {
              ForestAnimal.crane => const Offset(0.36, -0.3),
              ForestAnimal.stork => const Offset(0.46, -0.24),
              ForestAnimal.monal => const Offset(0.5, -0.16),
              _ => const Offset(0.5, 0.24),
            }
      : head + Offset(0.04, _mouthAt(animal) * coat.headScale + 0.05);
  final hand = coat.sideFace
      ? Offset(mouth.dx + 0.2, math.min(mouth.dy + 0.62, -0.95))
      : mouth + const Offset(0.6, 0.14);
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    pose: coat.sideFace
        ? ForestPose(face: 1, handL: hand)
        : ForestPose(
            mood: ForestMood.happy,
            handR: hand,
            elbowR: Offset(1.0, (hand.dy - 1.0) / 2 + 0.3),
          ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  final along = (hand - mouth) / (hand - mouth).distance;
  canvas.drawLine(
    mouth,
    hand + along * 0.16,
    _stroke(const Color(0xFF3FA7A0), 0.075),
  );
  canvas.drawLine(
    mouth - along * 0.04,
    mouth + along * 0.18,
    _stroke(const Color(0xFFFFFFFF), 0.13),
  );
  if (coat.feet != _Feet.claws && coat.feet != _Feet.fins) {
    // the paw closes round the handle
    canvas.drawCircle(hand, coat.arm * 0.5, _fill(coat.edge));
    canvas.drawCircle(
      hand,
      coat.arm * 0.5 - 0.025,
      _fill(coat.hoofed || coat.paw != coat.limb ? coat.paw : coat.limb),
    );
  }
  paintSuds(canvas, mouth + const Offset(0, 0.03), 0.62);
  for (final (x, y, r) in const [(-0.34, 0.3, 0.05), (-0.2, 0.42, 0.035)]) {
    canvas.drawCircle(
      mouth + Offset(x, y),
      r,
      _stroke(const Color(0xCCFFFFFF), 0.02),
    );
  }
  canvas.restore();
}

/// Where a side-on friend, or a paw at the front, holds a thing out.
Offset _heldOut(ForestAnimal animal, ForestPose pose) =>
    _coats[animal]!.sideFace ? forestHeldAt(animal, pose) : pose.handR;

/// Holding out a flower.
void paintForestGiving(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  Color color = const Color(0xFFF2849E),
}) => paintForestFriend(
  canvas,
  animal,
  ground,
  radius,
  special: special,
  pose: ForestPose.give,
  held: (c) => paintFlower(
    c,
    _heldOut(animal, ForestPose.give) +
        // clear of a beak
        (_coats[animal]!.sideFace
            ? const Offset(0.16, 0.24)
            : const Offset(0.02, 0)),
    _coats[animal]!.sideFace ? 0.8 : 1,
    color: color,
  ),
);

/// Watering a seedling.
void paintForestWatering(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  final at = _heldOut(animal, ForestPose.water);
  paintSprout(canvas, ground + Offset(at.dx + 0.94, 0) * radius, radius * 0.56);
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    pose: ForestPose.water,
    held: (c) => paintWateringCan(c, at, 0.85),
  );
}

/// Stirring a pot of soup that stands in front.
void paintForestStirring(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  final side = _coats[animal]!.sideFace;
  final at = _heldOut(animal, ForestPose.stir);
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    pose: side ? ForestPose(face: 1, handL: at) : ForestPose.stir,
  );
  paintSoupPot(
    canvas,
    ground + Offset(side ? at.dx + 0.3 : 0, 0.1) * radius,
    ground + at * radius,
    radius * 0.86,
  );
}

/// Washing the face in a cloud of bubbles.
void paintForestWashing(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  final coat = _coats[animal]!, side = coat.sideFace;
  final pose = side
      ? const ForestPose(face: 1, calm: true, handL: Offset(0.42, -1.2))
      : ForestPose.wash;
  final head = _headAt(coat, pose);
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    pose: pose,
  );
  // on the paws, or on the crown of a friend seen from the side
  final crown = switch (animal) {
    ForestAnimal.crane => const Offset(-0.5, -0.68),
    ForestAnimal.stork => const Offset(-0.36, -0.7),
    ForestAnimal.monal => const Offset(-0.44, -0.78),
    _ => const Offset(-0.3, -0.68),
  };
  for (final at
      in side
          ? [ground + (head + crown) * radius]
          : [ground + pose.handL * radius, ground + pose.handR * radius]) {
    paintSuds(canvas, at, radius);
  }
  paintBubbles(canvas, ground + head * radius, radius * 0.9);
}

/// A dollop of foam at [at].
void paintSuds(Canvas canvas, Offset at, double size) {
  for (final (x, y, r) in const [
    (-0.14, 0.0, 0.11), (0.02, -0.08, 0.13), (0.16, 0.0, 0.1), //
    (0.02, 0.05, 0.12),
  ]) {
    final to = at + Offset(x, y) * size;
    canvas.drawCircle(
      to,
      r * size + size * 0.02,
      _fill(const Color(0xFFCFE3EC)),
    );
  }
  for (final (x, y, r) in const [
    (-0.14, 0.0, 0.11), (0.02, -0.08, 0.13), (0.16, 0.0, 0.1), //
    (0.02, 0.05, 0.12),
  ]) {
    canvas.drawCircle(at + Offset(x, y) * size, r * size, _fill(Colors.white));
  }
}

/// Soap bubbles floating round a head at [at].
void paintBubbles(Canvas canvas, Offset at, double size) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  for (final (x, y, r) in const [
    (-1.1, -0.5, 0.1), (-0.96, -0.86, 0.06), (1.12, -0.62, 0.12), //
    (0.92, -1.0, 0.06), (1.24, -0.24, 0.05), (-1.24, -0.12, 0.06),
  ]) {
    canvas.drawCircle(Offset(x, y), r, _fill(const Color(0x33CFEFFF)));
    canvas.drawCircle(Offset(x, y), r, _stroke(const Color(0xCCFFFFFF), 0.025));
    canvas.drawCircle(
      Offset(x - r * 0.35, y - r * 0.35),
      r * 0.2,
      _fill(Colors.white),
    );
  }
  canvas.restore();
}

/// A flower to give, its stem in the paws at [at].
void paintFlower(
  Canvas canvas,
  Offset at,
  double size, {
  Color color = const Color(0xFFF2849E),
}) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  const top = Offset(0.14, -0.62);
  canvas.drawPath(
    Path()
      ..moveTo(-0.02, 0.22)
      ..quadraticBezierTo(-0.02, -0.2, top.dx, top.dy),
    _stroke(const Color(0xFF5E9A4E), 0.06),
  );
  paintLeaf(canvas, const Offset(0, -0.12), const Offset(0.34, -0.22));
  for (var i = 0; i < 6; i++) {
    final a = i * math.pi / 3;
    canvas.drawCircle(
      top + Offset(math.cos(a), math.sin(a)) * 0.16,
      0.125,
      _fill(i.isEven ? color : Color.lerp(color, Colors.white, 0.16)!),
    );
  }
  canvas.drawCircle(top, 0.11, _fill(const Color(0xFFF7D26A)));
  canvas.restore();
}

/// A watering can tipping to the right, its handle at [at], with drops.
void paintWateringCan(
  Canvas canvas,
  Offset at,
  double size, {
  Color color = const Color(0xFF4F9FB0),
}) {
  final dark = Color.lerp(color, _ink, 0.3)!;
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  for (final (x, y) in const [
    (1.0, 0.28), (1.08, 0.46), (0.94, 0.52), (1.02, 0.7), (1.12, 0.74), //
  ]) {
    canvas.drawLine(
      Offset(x, y),
      Offset(x + 0.015, y + 0.07),
      _stroke(const Color(0xFF8FD3F2), 0.05),
    );
  }
  canvas.rotate(0.28);
  canvas.drawArc(
    Rect.fromCenter(center: const Offset(0.16, 0.06), width: 0.5, height: 0.5),
    math.pi * 0.8,
    math.pi * 1.05,
    false,
    _stroke(dark, 0.07),
  );
  canvas.drawLine(
    const Offset(0.46, 0.3),
    const Offset(0.92, -0.08),
    _stroke(dark, 0.11),
  );
  canvas.drawLine(
    const Offset(0.86, -0.18),
    const Offset(1.0, 0.0),
    _stroke(color, 0.09),
  );
  final body = RRect.fromRectAndRadius(
    const Rect.fromLTRB(-0.06, 0.02, 0.52, 0.5),
    const Radius.circular(0.08),
  );
  canvas.drawRRect(body, _fill(color));
  canvas.drawLine(
    const Offset(0.0, 0.12),
    const Offset(0.46, 0.12),
    _stroke(Color.lerp(color, Colors.white, 0.35)!, 0.04),
  );
  canvas.restore();
}

/// A seedling in a clay pot standing at [ground].
void paintSprout(Canvas canvas, Offset ground, double size) {
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(size);
  canvas.drawLine(
    const Offset(0, -0.4),
    const Offset(0.02, -0.82),
    _stroke(const Color(0xFF5E9A4E), 0.06),
  );
  paintLeaf(canvas, const Offset(0.01, -0.62), const Offset(0.36, -0.86));
  paintLeaf(canvas, const Offset(0.01, -0.54), const Offset(-0.34, -0.74));
  paintLeaf(canvas, const Offset(0.02, -0.8), const Offset(0.08, -1.08));
  canvas.drawPath(
    Path()
      ..moveTo(-0.28, -0.4)
      ..lineTo(0.28, -0.4)
      ..lineTo(0.19, 0.04)
      ..lineTo(-0.19, 0.04)
      ..close(),
    _fill(const Color(0xFFC26B42)),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTRB(-0.33, -0.48, 0.33, -0.34),
      const Radius.circular(0.04),
    ),
    _fill(const Color(0xFFD9814F)),
  );
  canvas.restore();
}

/// A pot of soup standing at [ground], the spoon reaching up to [spoon].
void paintSoupPot(
  Canvas canvas,
  Offset ground,
  Offset spoon,
  double size, {
  Color color = const Color(0xFF7A4B8C),
}) {
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(size);
  final dark = Color.lerp(color, _ink, 0.35)!;
  for (final x in [-0.22, 0.04]) {
    canvas.drawPath(
      Path()
        ..moveTo(x, -0.62)
        ..cubicTo(x - 0.1, -0.74, x + 0.1, -0.82, x, -0.96),
      _stroke(const Color(0x80FFFFFF), 0.05),
    );
  }
  for (final s in [-1.0, 1.0]) {
    canvas.drawCircle(Offset(s * 0.56, -0.38), 0.08, _stroke(dark, 0.06));
  }
  canvas.drawPath(
    Path()
      ..moveTo(-0.54, -0.5)
      ..lineTo(0.54, -0.5)
      ..cubicTo(0.6, -0.1, 0.42, 0.06, 0.26, 0.06)
      ..lineTo(-0.26, 0.06)
      ..cubicTo(-0.42, 0.06, -0.6, -0.1, -0.54, -0.5)
      ..close(),
    _fill(color),
  );
  _oval(canvas, const Offset(0, -0.5), 1.14, 0.24, dark);
  _oval(canvas, const Offset(0, -0.49), 0.98, 0.17, const Color(0xFFE8A04A));
  for (final (x, c) in const [
    (-0.28, Color(0xFF8FBF5A)), (-0.05, Color(0xFFF7E0A0)), //
    (0.32, Color(0xFFD9583F)),
  ]) {
    _oval(canvas, Offset(x, -0.49), 0.1, 0.05, c);
  }
  final top = (spoon - ground) / size;
  canvas.drawLine(
    const Offset(0.14, -0.48),
    top + (top - const Offset(0.14, -0.48)) * 0.18,
    _stroke(const Color(0xFFB98350), 0.075),
  );
  canvas.restore();
}
