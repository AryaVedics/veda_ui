// Out for the day: bobbing about in a ring, on a swing, flying a kite, and up
// a tree.
part of 'forest_bodies.dart';

/// Afloat in a swimming ring; the water comes up to [water] and [t] rocks it.
void paintForestFloating(
  Canvas canvas,
  ForestAnimal animal,
  Offset water,
  double radius, {
  bool special = false,
  double t = 0,
  Color? color,
}) {
  final coat = _coats[animal]!;
  final ring = color ?? _wool(animal).$1, side = coat.profile;
  canvas.save();
  canvas.translate(
    water.dx,
    water.dy + 0.04 * radius * math.sin(2 * math.pi * t),
  );
  canvas.scale(radius);
  canvas.rotate(0.04 * math.sin(2 * math.pi * t + 0.8));
  _oval(canvas, const Offset(0, 0.3), 2.9, 0.62, const Color(0x558FD3EE));
  // the back of the ring, the friend in it, then the front
  _oval(
    canvas,
    const Offset(0, -0.1),
    2.06,
    0.72,
    Color.lerp(ring, _ink, 0.25)!,
  );
  _oval(canvas, const Offset(0, -0.12), 1.36, 0.36, const Color(0xFF4FA3C7));
  canvas.save();
  canvas.clipPath(
    Path()
      ..addRect(const Rect.fromLTRB(-4, -6, 4, -0.1))
      ..addOval(
        Rect.fromCenter(center: const Offset(0, -0.1), width: 1.4, height: 0.4),
      ),
  );
  canvas.translate(
    side == null ? 0 : -side.body.dx,
    side == null ? 0.36 : 0.62,
  );
  final pose = ForestPose(
    face: 1,
    handL: side == null
        ? const Offset(-0.88, -0.56)
        : const Offset(-0.62, -0.4),
    handR: const Offset(0.88, -0.56),
    footL: const Offset(-0.2, -0.1),
    footR: const Offset(0.2, -0.1),
    mood: ForestMood.happy,
    headTilt: 0.06,
  );
  // no shadow on the water
  if (coat.feet == _Feet.fins) {
    _finned(canvas, animal, coat, pose, happy: false);
  } else if (side != null) {
    _longNecked(canvas, animal, coat, pose, happy: false);
  } else {
    _onBack(canvas, coat, pose);
    _torso(canvas, coat, pose.torsoY);
    _head(canvas, animal, pose, special: special, happy: false);
  }
  canvas.restore();
  final front = Path()
    ..moveTo(-1.03, -0.1)
    ..cubicTo(-1.03, 0.52, 1.03, 0.52, 1.03, -0.1)
    ..cubicTo(1.0, 0.0, 0.8, -0.1, 0.68, -0.12)
    ..cubicTo(0.6, 0.12, -0.6, 0.12, -0.68, -0.12)
    ..cubicTo(-0.8, -0.1, -1.0, 0.0, -1.03, -0.1)
    ..close();
  canvas.drawPath(front, _fill(ring));
  canvas.save();
  canvas.clipPath(front);
  for (final x in [-0.84, -0.3, 0.3, 0.84]) {
    canvas.drawLine(
      Offset(x * 0.86, -0.2),
      Offset(x * 1.06, 0.6),
      _stroke(const Color(0xFFFFF8EC), 0.19)..strokeCap = StrokeCap.butt,
    );
  }
  canvas.restore();
  if (side == null && coat.feet != _Feet.fins) {
    // arms over the side
    for (final s in [-1.0, 1.0]) {
      _limb(
        canvas,
        coat,
        Offset(s * 0.42, -0.62),
        Offset(s * 0.86, -0.56),
        Offset(s * 0.84, -0.06),
        joined: true,
      );
    }
    // and the head over the arms again
    canvas.save();
    canvas.translate(0, 0.36);
    _head(canvas, animal, pose, special: special, happy: false);
    canvas.restore();
  }
  // ripples
  for (final (x, y, w) in const [
    (-1.28, 0.3, 0.4),
    (1.24, 0.36, 0.44),
    (-0.5, 0.52, 0.5),
    (0.5, 0.56, 0.4),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x - w / 2, y)
        ..quadraticBezierTo(x - w / 4, y - 0.07, x, y)
        ..quadraticBezierTo(x + w / 4, y + 0.07, x + w / 2, y),
      _stroke(const Color(0xCCEAF7FC), 0.05),
    );
  }
  canvas.restore();
}

/// On a swing hung from 4 head units up; [angle] swings it, in radians.
void paintForestSwing(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  double angle = 0.14,
}) {
  final coat = _coats[animal]!, side = coat.sideFace;
  const top = Offset(0, -4.1), seat = Offset(0, -0.46);
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  canvas.save();
  canvas.translate(-math.sin(angle) * 3.6, 0);
  _shadow(canvas);
  canvas.restore();
  canvas.translate(top.dx, top.dy);
  canvas.rotate(angle);
  canvas.translate(-top.dx, -top.dy);
  // clear of the widest ears
  const half = 0.98;
  void rope(double s) {
    canvas.drawLine(
      Offset(s * half, top.dy),
      Offset(s * half, seat.dy),
      _stroke(const Color(0xFF9C7A4C), 0.085),
    );
    canvas.drawLine(
      Offset(s * half, top.dy),
      Offset(s * half, seat.dy),
      _stroke(const Color(0xFFD9BC85), 0.05),
    );
    for (var i = 0; i < 9; i++) {
      final y = seat.dy - 0.2 - i * 0.4;
      _oval(
        canvas,
        Offset(s * half + 0.07 * (i.isEven ? 1 : -1), y),
        0.17,
        0.1,
        const Color(0xFF7DB07E),
      );
    }
  }

  // behind the friend, so that they never cross a face
  rope(-1);
  rope(1);
  final plank = RRect.fromRectAndRadius(
    Rect.fromCenter(center: seat, width: half * 2 + 0.24, height: 0.13),
    const Radius.circular(0.05),
  );
  canvas.drawRRect(plank, _fill(const Color(0xFF9A6A3A)));
  canvas.drawRRect(plank.deflate(0.025), _fill(const Color(0xFFC08A52)));
  canvas.translate(0, seat.dy + 0.04);
  final pose = ForestPose(
    sitting: true,
    face: 1,
    handL: side ? const Offset(-0.62, -0.4) : const Offset(-half + 0.02, -0.98),
    handR: side ? const Offset(0.66, -0.66) : const Offset(half - 0.02, -0.98),
    mood: ForestMood.happy,
    headTilt: -angle * 0.5,
  );
  if (coat.feet == _Feet.fins) {
    _finned(canvas, animal, coat, pose, happy: false);
  } else if (coat.profile != null) {
    _longNecked(canvas, animal, coat, pose, happy: false);
  } else {
    _tail(canvas, coat, pose);
    _onBack(canvas, coat, pose);
    _torso(canvas, coat, pose.torsoY);
    _sole(canvas, coat, -1);
    _sole(canvas, coat, 1);
    _arm(canvas, coat, -1, pose.handL, pose);
    _arm(canvas, coat, 1, pose.handR, pose);
    _head(canvas, animal, pose, special: special, happy: false);
  }
  canvas.translate(0, -seat.dy - 0.04);
  canvas.restore();
}

/// Flying a kite, which is at [kite] from the ground point, in head units.
void paintForestKite(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  Offset kite = const Offset(1.7, -4.0),
}) {
  final coat = _coats[animal]!, side = coat.sideFace;
  // from the side the string is held in the wing behind, clear of the beak
  final way = side ? -1.0 : 1.0;
  final hand = side ? const Offset(-1.0, -1.24) : const Offset(1.04, -1.3);
  final at = side ? Offset(-kite.dx, kite.dy) : kite;
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    pose: ForestPose(
      face: 1,
      handL: side ? hand : const Offset(-0.78, -0.86),
      handR: side ? const Offset(0.66, -0.66) : hand,
      footL: const Offset(-0.38, -0.1),
      footR: const Offset(0.4, -0.22),
      lean: side ? 0 : -0.05,
      headTilt: 0.05,
      mood: ForestMood.happy,
    ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  canvas.drawPath(
    Path()
      ..moveTo(hand.dx, hand.dy)
      ..quadraticBezierTo(
        at.dx + way * 0.1,
        (hand.dy + at.dy) / 2 + 0.3,
        at.dx,
        at.dy,
      ),
    _stroke(const Color(0xDDFFFFFF), 0.025),
  );
  if (!side) _grip(canvas, coat, hand);
  final (c, trim) = _wool(animal);
  paintKite(canvas, at, 0.8, color: c, trim: trim, turn: way * 0.4);
  canvas.restore();
}

/// A paper kite with a tail of bows.
void paintKite(
  Canvas canvas,
  Offset at,
  double size, {
  Color color = const Color(0xFFD9544F),
  Color trim = const Color(0xFFFFF1DA),
  double turn = 0.4,
}) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.rotate(turn);
  canvas.scale(size);
  const top = Offset(0, -0.72),
      left = Offset(-0.56, -0.1),
      right = Offset(0.56, -0.1),
      foot = Offset(0, 0.72);
  final tail = Path()
    ..moveTo(foot.dx, foot.dy)
    ..cubicTo(0.36, 1.0, -0.36, 1.3, 0.04, 1.7);
  canvas.drawPath(tail, _stroke(trim, 0.04));
  final m = tail.computeMetrics().first;
  for (final (i, t) in [0.3, 0.62, 0.95].indexed) {
    final p = m.getTangentForOffset(m.length * t)!.position;
    for (final s in [-1.0, 1.0]) {
      canvas.drawPath(
        Path()..addPolygon([
          p,
          p + Offset(s * 0.16, -0.08),
          p + Offset(s * 0.16, 0.08),
        ], true),
        _fill(i.isOdd ? trim : color),
      );
    }
  }
  final dark = Color.lerp(color, _ink, 0.18)!;
  canvas.drawPath(
    Path()..addPolygon(const [top, left, Offset(0, -0.1)], true),
    _fill(color),
  );
  canvas.drawPath(
    Path()..addPolygon(const [top, right, Offset(0, -0.1)], true),
    _fill(trim),
  );
  canvas.drawPath(
    Path()..addPolygon(const [left, foot, Offset(0, -0.1)], true),
    _fill(trim),
  );
  canvas.drawPath(
    Path()..addPolygon(const [right, foot, Offset(0, -0.1)], true),
    _fill(dark),
  );
  canvas.drawLine(top, foot, _stroke(const Color(0x66493020), 0.025));
  canvas.drawLine(left, right, _stroke(const Color(0x66493020), 0.025));
  canvas.restore();
}

/// Up a tree: climbing the trunk, seen from behind, or for birds, perched on
/// the branch. Thalassa waves from a pool at the foot of it.
void paintForestClimbing(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  final coat = _coats[animal]!;
  final bird = coat.feet == _Feet.claws, fins = coat.feet == _Feet.fins;
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  const bark = Color(0xFF7A5638), line = Color(0xFF5F4029);
  if (fins) canvas.translate(0.0, 0);
  final x = bird
      ? -1.0
      : fins
      ? -1.2
      : 0.0;
  // stout enough for a climber to put both arms round
  final w = bird || fins ? 0.4 : 0.76;
  final trunk = Path()
    ..moveTo(x - w - 0.46, 0.06)
    ..quadraticBezierTo(x - w - 0.08, -0.1, x - w - 0.06, -0.6)
    ..lineTo(x - w, -4.3)
    ..lineTo(x + w, -4.3)
    ..lineTo(x + w + 0.06, -0.6)
    ..quadraticBezierTo(x + w + 0.08, -0.1, x + w + 0.46, 0.06)
    ..quadraticBezierTo(x, 0.2, x - w - 0.46, 0.06)
    ..close();
  if (bird || !fins) {
    // a branch, high up on the right for climbers and lower for perching
    final y = bird ? -1.36 : -3.7;
    canvas.drawPath(
      Path()
        ..moveTo(x + 0.2, y + 0.24)
        ..quadraticBezierTo(
          x + 1.0,
          y + 0.02,
          x + (bird ? 2.5 : 1.3),
          y - 0.02,
        ),
      _stroke(bark, 0.24),
    );
  }
  canvas.drawPath(trunk, _fill(bark));
  for (final (dx, y, l) in const [
    (-0.2, -4.0, 0.5),
    (0.18, -3.5, 0.5),
    (-0.24, -2.8, 0.4),
    (0.22, -2.3, 0.5), //
    (-0.16, -1.6, 0.5), (0.2, -1.0, 0.4), (-0.22, -0.6, 0.3),
  ]) {
    final at = x + dx * w / 0.4;
    canvas.drawLine(
      Offset(at, y),
      Offset(at + 0.02, y + l),
      _stroke(line, 0.05),
    );
  }
  for (final (dx, y, r) in const [
    (-0.62, -4.3, 0.62),
    (0.0, -4.56, 0.74),
    (0.66, -4.34, 0.64),
    (0.3, -4.08, 0.42),
    (-0.32, -4.06, 0.4), //
  ]) {
    final k = bird || fins ? 1.0 : 1.3;
    canvas.drawCircle(
      Offset(x + dx * k * 1.1, y),
      r * k,
      _fill(dx.abs() < 0.4 ? const Color(0xFF6FA765) : const Color(0xFF5C9457)),
    );
  }
  canvas.restore();
  if (fins) {
    return paintForestFloating(
      canvas,
      animal,
      ground + Offset(0.7, -0.1) * radius,
      radius * 0.86,
    );
  }
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  if (bird) {
    canvas.translate(0.5, -1.32);
    canvas.scale(0.86);
    const pose = ForestPose(face: 1, mood: ForestMood.happy, headTilt: 0.05);
    if (coat.profile != null) {
      _longNecked(canvas, animal, coat, pose, happy: false);
    } else {
      _tail(canvas, coat, pose);
      _onBack(canvas, coat, pose);
      _leg(canvas, coat, -1, pose.footL);
      _leg(canvas, coat, 1, pose.footR);
      _torso(canvas, coat, pose.torsoY);
      _arm(canvas, coat, -1, pose.handL, pose);
      _arm(canvas, coat, 1, pose.handR, pose);
      _head(canvas, animal, pose, special: special, happy: false);
    }
    canvas.restore();
    return;
  }
  // arms and legs go round the trunk, one of each reaching higher
  canvas.translate(0, -0.74);
  const pose = ForestPose(
    headTilt: 0.1,
    handL: Offset(0, -0.4),
    handR: Offset(0, -0.4),
  );
  for (final (s, y) in [(-1.0, -0.36), (1.0, -0.6)]) {
    final path = Path()
      ..moveTo(s * 0.26, -0.5)
      ..quadraticBezierTo(s * 0.84, y - 0.16, s * 0.8, y + 0.2);
    canvas.drawPath(path, _stroke(coat.edge, coat.leg + 0.03));
    canvas.drawPath(path, _stroke(coat.limb, coat.leg - 0.02));
    _oval(
      canvas,
      Offset(s * 0.8, y + 0.24),
      coat.leg + 0.05,
      coat.leg - 0.04,
      coat.edge,
    );
    _oval(
      canvas,
      Offset(s * 0.8, y + 0.24),
      coat.leg,
      coat.leg - 0.09,
      coat.paw,
    );
  }
  for (final (s, y) in [(-1.0, -1.42), (1.0, -1.0)]) {
    _limb(
      canvas,
      coat,
      Offset(s * 0.36, -1.0),
      Offset(s * 0.74, (y - 1.0) / 2 + 0.06),
      Offset(s * 1.02, y),
    );
  }
  _behindBody(canvas, animal, coat, pose, limbs: false);
  _behindHead(canvas, animal, coat, pose, special: special);
  canvas.restore();
}
