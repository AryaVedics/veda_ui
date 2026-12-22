// The Vedafolk seen from behind: looking out at a sunset or the stars, or
// waving to someone further off, alone or two together.
part of 'forest_bodies.dart';

/// Draws a friend from behind. Hands held in front are hidden by the body, as
/// they would be; lowered and raised ones show at the sides.
void paintForestFromBehind(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  ForestPose pose = ForestPose.stand,
}) {
  final coat = _coatOf(animal);
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  _shadow(canvas);
  canvas.rotate(pose.lean);
  _behindBody(canvas, animal, coat, pose);
  _behindHead(canvas, animal, coat, pose, special: special);
  canvas.restore();
}

/// Two friends sitting close and looking out together, an arm round each other.
void paintForestWatching(
  Canvas canvas,
  ForestPair pair,
  Offset ground,
  double radius,
) {
  const gap = 0.88;
  ForestPose pose(double s) => ForestPose(
    sitting: true,
    tailLeft: s < 0,
    headTilt: -s * 0.1,
    headShift: s * 0.12,
    handL: Offset(s < 0 ? -0.62 : 0, -0.4),
    handR: Offset(s > 0 ? 0.62 : 0, -0.4),
  );
  final both = [
    (pair.left, pair.leftSpecial, -1.0),
    (pair.right, pair.rightSpecial, 1.0),
  ];
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  void each(
    void Function(ForestAnimal a, _Coat coat, bool special, double s) f,
  ) {
    for (final (animal, special, s) in both) {
      canvas.save();
      canvas.translate(s * gap, 0);
      f(animal, _coatOf(animal), special, s);
      canvas.restore();
    }
  }

  each((_, _, _, _) => _shadow(canvas));
  each((a, coat, _, s) => _behindBody(canvas, a, coat, pose(s)));
  // each has an arm across the other's back
  for (final (animal, _, s) in both) {
    final coat = _coatOf(animal), side = coat.sideFace;
    final from = Offset(s * (gap - 0.34), side ? -0.78 : -0.84);
    final to = Offset(-s * (gap - 0.42), s < 0 ? -0.5 : -0.74);
    _limb(
      canvas,
      coat,
      from,
      Offset.lerp(from, to, 0.5)! + const Offset(0, 0.06),
      to,
      joined: true,
    );
  }
  each((a, coat, sp, s) => _behindHead(canvas, a, coat, pose(s), special: sp));
  canvas.restore();
}

void _behindHead(
  Canvas canvas,
  ForestAnimal animal,
  _Coat coat,
  ForestPose pose, {
  required bool special,
}) {
  if (coat.feet == _Feet.fins) return; // she is all one with her body
  final side = coat.profile;
  final y = _headAt(coat, pose).dy;
  canvas.save();
  canvas.translate(pose.headShift, y + 0.6);
  canvas.rotate(pose.headTilt);
  canvas.translate(0, -0.6);
  if (side == null) {
    canvas.scale(coat.headScale);
    paintAnimalHeadBack(canvas, animal, Offset.zero, 1, special: special);
    canvas.restore();
    return;
  }
  // the long neck, up from between the shoulders
  final base = side.body.dy + (pose.sitting ? side.drop : 0) - y - 0.2;
  final neck = Path()
    ..moveTo(0, base)
    ..lineTo(0, -0.2);
  switch (animal) {
    case ForestAnimal.monal:
      canvas.drawPath(
        neck,
        _stroke(Colors.black, 0.66)
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFC92F2F), Color(0xFFEE7A2B), Color(0xFFF4C542)],
          ).createShader(Rect.fromLTRB(-0.4, -0.1, 0.4, base + 0.2)),
      );
      _oval(canvas, Offset(0, base + 0.16), 1.0, 0.3, const Color(0xFF9CC9B8));
      for (final a in [-0.5, -0.17, 0.17, 0.5]) {
        final dir = Offset(math.sin(a), -math.cos(a));
        final root = const Offset(0, -0.3) + dir * 0.4;
        final tip = const Offset(0, -0.3) + dir * 0.96;
        canvas.drawLine(root, tip, _stroke(const Color(0xFF1F8C64), 0.045));
        canvas.save();
        canvas.translate(tip.dx, tip.dy);
        canvas.rotate(a);
        _oval(canvas, Offset.zero, 0.13, 0.24, const Color(0xFF39C486));
        canvas.restore();
      }
      const middle = Offset(0, -0.3);
      canvas.drawCircle(
        middle,
        0.52,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.25, -0.5),
            radius: 1,
            colors: [Color(0xFF6FE7A0), Color(0xFF1F9C6E), Color(0xFF137066)],
            stops: [0, 0.55, 1],
          ).createShader(Rect.fromCircle(center: middle, radius: 0.52)),
      );
    case ForestAnimal.crane:
      canvas.drawPath(neck, _stroke(coat.torso, 0.42));
      for (final s in [-1.0, 1.0]) {
        canvas.drawLine(
          Offset(s * 0.17, 0.05),
          Offset(s * 0.17, base - 0.1),
          _stroke(const Color(0xFF2E2D33), 0.09),
        );
      }
      canvas.drawCircle(const Offset(0, -0.32), 0.41, _fill(coat.torso));
      _oval(
        canvas,
        const Offset(0, -0.62),
        0.42,
        0.22,
        const Color(0xFFD83A3A),
      );
    default:
      canvas.drawPath(neck, _stroke(coat.torso, 0.46));
      canvas.drawCircle(const Offset(0, -0.3), 0.42, _fill(coat.torso));
      // a line of shade, so white on white still reads
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(0, -0.3), radius: 0.36),
        0.5,
        2.1,
        false,
        _stroke(coat.edge, 0.035),
      );
  }
  canvas.restore();
}

void _behindBody(
  Canvas canvas,
  ForestAnimal animal,
  _Coat coat,
  ForestPose pose, {
  bool limbs = true,
}) {
  if (coat.feet == _Feet.fins) return _behindDolphin(canvas, coat, pose);
  final side = coat.profile;
  final y = side == null
      ? pose.torsoY
      : side.body.dy + (pose.sitting ? side.drop : 0);
  final width = side == null ? coat.width : side.size.height * 1.12;
  final height = side == null ? 1.18 : side.size.height * 1.2;
  final top = y - height / 2, bottom = y + height / 2;
  final bird = coat.feet == _Feet.claws;

  // the legs
  if (!limbs) {
    // a climber's are round the tree
  } else if (!pose.sitting) {
    for (final (s, foot) in [(-1.0, pose.footL), (1.0, pose.footR)]) {
      if (side != null) {
        final hip = Offset(s * 0.2, bottom - 0.1), at = Offset(s * 0.2, -0.1);
        if (coat.shines) {
          _shank(
            canvas,
            Path()
              ..moveTo(hip.dx, hip.dy)
              ..lineTo(at.dx, at.dy),
            side.leg,
          );
          _thigh(canvas, hip, Offset.lerp(hip, at, 0.7)!);
        } else {
          canvas.drawLine(hip, at, _stroke(coat.pad, side.leg));
        }
        _claw(canvas, coat, at);
      } else {
        _leg(canvas, coat, s, foot);
      }
    }
  } else if (!bird) {
    // sitting, the haunches show at each side
    for (final s in [-1.0, 1.0]) {
      final at = Offset(s * coat.width * 0.4, -0.2);
      _oval(canvas, at, 0.56, 0.42, coat.edge);
      _oval(canvas, at, 0.51, 0.37, coat.limb);
    }
  }

  // hands in front of the body are hidden by it
  void arm(double s, Offset hand) {
    if (side != null) {
      if (hand.dy > -1.0) return;
      final from = Offset(s * width * 0.36, top + 0.3);
      return _wing(
        canvas,
        coat,
        from,
        Offset.lerp(from, hand, 0.5)! + Offset(s * 0.1, 0.1),
        hand,
      );
    }
    _arm(canvas, coat, s, hand, pose);
  }

  if (limbs) {
    arm(-1, pose.handL);
    arm(1, pose.handR);
  }

  final box = Rect.fromCenter(
    center: Offset(0, y),
    width: width,
    height: height,
  );
  _fluff(canvas, coat, box);
  final shape = Path()..addOval(box);
  if (coat.shines) {
    canvas.drawPath(
      shape,
      _sheen(box, const [
        Color(0xFF8E7BF0),
        _violet,
        Color(0xFF453A9E),
      ], down: true),
    );
  } else {
    canvas.drawPath(shape, _fill(coat.torso));
  }
  canvas.save();
  canvas.clipPath(shape);
  switch (coat.marks) {
    case _Marks.band:
      _oval(canvas, Offset(0, y - 0.42), width * 1.5, 0.62, coat.limb);
    case _Marks.stripes:
      for (final (dy, w) in [(-0.2, 0.3), (0.04, 0.36), (0.28, 0.32)]) {
        for (final s in [-1.0, 1.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(s * 0.07, y + dy)
              ..quadraticBezierTo(s * w * 0.6, y + dy, s * w, y + dy + 0.07),
            _stroke(_ink, 0.065),
          );
        }
      }
    case _Marks.rosettes:
      for (final (dx, dy) in const [
        (0.0, -0.1), (-0.27, -0.02), (0.27, -0.02), (-0.13, 0.17), //
        (0.13, 0.17), (-0.36, 0.26), (0.36, 0.26), (0.0, 0.4),
      ]) {
        _rosette(canvas, Offset(dx, y + dy), 0.07, coat.tip);
      }
    case _Marks.dorsal:
      canvas.drawLine(
        Offset(0, top),
        Offset(0, bottom - 0.2),
        _stroke(coat.tip, 0.1),
      );
    default:
      break;
  }
  if (animal == ForestAnimal.gorilla) {
    // the silver that gives a silverback his name
    _oval(
      canvas,
      Offset(0, y + 0.06),
      width * 0.74,
      0.62,
      const Color(0x88A6ACBB),
    );
  }
  canvas.restore();

  switch (coat.back) {
    case _Back.none:
      break;
    case _Back.humps:
      for (final dy in [-0.26, 0.2]) {
        _oval(canvas, Offset(0, y + dy), 0.68, 0.54, coat.edge);
        _oval(canvas, Offset(0, y + dy), 0.59, 0.45, coat.belly);
      }
    case _Back.shoulder:
      _oval(canvas, Offset(0, y - 0.3), width * 0.92, 0.66, coat.limb);
    case _Back.wings:
      for (final s in [-1.0, 1.0]) {
        for (var k = 3; k >= 0; k--) {
          canvas.save();
          canvas.translate(s * 0.14, y - 0.24 + 0.05 * k);
          canvas.rotate(s * (0.85 + 0.32 * k));
          final reach = 1.08 - 0.13 * k;
          final feather = Rect.fromLTWH(-0.15, -reach, 0.3, reach);
          canvas.drawOval(
            feather.inflate(0.02),
            _fill(const Color(0xFFC9DCE8)),
          );
          canvas.drawOval(
            feather,
            _fill(k.isOdd ? const Color(0xFFFFFFFF) : const Color(0xFFEAF3F8)),
          );
          canvas.restore();
        }
      }
    case _Back.fan:
      // from behind, his train lies folded down his back and along the ground
      for (final (a, reach) in const [
        (0.42, 1.16), (-0.42, 1.16), (0.22, 1.3), (-0.22, 1.3), (0.0, 1.38), //
      ]) {
        canvas.save();
        canvas.translate(0, y - 0.3);
        canvas.rotate(a);
        final feather = Rect.fromLTWH(
          -0.2,
          0,
          0.4,
          math.min(reach, 0.3 - y + 0.12),
        );
        canvas.drawOval(feather, _fill(const Color(0xFF3FB59A)));
        canvas.drawOval(feather.deflate(0.035), _fill(const Color(0xFF1F7A6B)));
        for (final (d, c) in const [
          (0.24, Color(0xFFE8B84A)),
          (0.16, Color(0xFF2A6FB0)),
          (0.08, Color(0xFF14283A)),
        ]) {
          _oval(canvas, Offset(0, feather.bottom - 0.19), d, d, c);
        }
        canvas.restore();
      }
  }
  if (side != null) {
    // the wings lie folded over the back, their tips crossing on the tail
    for (final a in [0.3, -0.3, 0.0]) {
      canvas.save();
      canvas.translate(0, bottom - 0.3);
      canvas.rotate(a);
      if (coat.shines) {
        canvas.rotate(math.pi / 2);
        _plume(canvas, 0.52, 0.24, const [
          Color(0xFF9A5A28),
          Color(0xFFE59A56),
        ]);
      } else {
        _oval(canvas, const Offset(0, 0.22), 0.26, 0.56, coat.edge);
        _oval(canvas, const Offset(0, 0.22), 0.21, 0.51, coat.tip);
      }
      canvas.restore();
    }
    for (final s in [-1.0, 1.0]) {
      if (((s < 0) ? pose.handL : pose.handR).dy <= -1.0) continue;
      final from = Offset(s * width * 0.34, top + 0.26);
      final to = Offset(s * 0.1, math.min(bottom - 0.06, -0.44));
      _wing(canvas, coat, from, Offset(s * width * 0.52, y + 0.1), to);
    }
    return;
  }
  // tails are at the front of everything from here
  if (coat.tail == _Tail.feathers) {
    for (final a in [0.36, -0.36, 0.0]) {
      canvas.save();
      canvas.translate(0, math.min(bottom - 0.24, -0.42));
      canvas.rotate(a);
      _oval(canvas, const Offset(0, 0.2), 0.24, 0.52, coat.edge);
      _oval(canvas, const Offset(0, 0.2), 0.19, 0.47, coat.tip);
      canvas.restore();
    }
  } else if (coat.tail == _Tail.puff) {
    for (final grow in [0.025, 0.0]) {
      for (final (dx, dy) in [(-0.1, 0.0), (0.1, 0.0), (0.0, -0.1)]) {
        canvas.drawCircle(
          Offset(dx, bottom - 0.3 + dy),
          0.15 + grow,
          _fill(grow > 0 ? coat.edge : const Color(0xFFF7EEDC)),
        );
      }
    }
  } else if (coat.tail != _Tail.none) {
    final s = pose.tailLeft ? -1.0 : 1.0, root = bottom - 0.3;
    _tailAlong(
      canvas,
      coat,
      Path()
        ..moveTo(0, root)
        ..cubicTo(
          s * 0.3,
          root + 0.34,
          s * 0.95,
          root + 0.3,
          s * 1.06,
          root - 0.24,
        ),
    );
  }
}

/// Thalassa from behind: one smooth back, the fin in the middle of it.
void _behindDolphin(Canvas canvas, _Coat coat, ForestPose pose) {
  final top = pose.headY - 0.68;
  void fluke(double s) => canvas.drawPath(
    Path()
      ..moveTo(0, -0.24)
      ..cubicTo(s * 0.2, -0.3, s * 0.54, -0.24, s * 0.66, 0.04)
      ..cubicTo(s * 0.42, 0, s * 0.16, 0.0, 0, 0.1)
      ..close(),
    _fill(coat.limb),
  );
  fluke(-1);
  fluke(1);
  for (final (s, hand) in [(-1.0, pose.handL), (1.0, pose.handR)]) {
    final from = Offset(s * 0.56, top + 1.15);
    _flipper(
      canvas,
      coat,
      from,
      Offset.lerp(from, hand, 0.5)! + Offset(s * 0.14, 0.06),
      hand.dx * s < 0.5 ? Offset(s * 0.8, from.dy + 0.5) : hand,
    );
  }
  canvas.save();
  canvas.skew(-pose.headTilt * 0.6, 0);
  final body = Path()
    ..moveTo(0, top)
    ..cubicTo(0.66, top, 0.88, top + 0.5, 0.8, top + 1.05)
    ..cubicTo(0.72, top + 1.6, 0.34, -0.4, 0.13, -0.12)
    ..lineTo(-0.13, -0.12)
    ..cubicTo(-0.34, -0.4, -0.72, top + 1.6, -0.8, top + 1.05)
    ..cubicTo(-0.88, top + 0.5, -0.66, top, 0, top)
    ..close();
  canvas.drawPath(body, _fill(coat.torso));
  _oval(canvas, Offset(-0.26, top + 0.42), 0.5, 0.3, const Color(0x33FFFFFF));
  _oval(canvas, Offset(0, top + 0.2), 0.14, 0.05, coat.edge);
  canvas.drawPath(
    Path()
      ..moveTo(-0.13, top + 1.3)
      ..quadraticBezierTo(-0.1, top + 0.86, 0, top + 0.72)
      ..quadraticBezierTo(0.1, top + 0.86, 0.13, top + 1.3)
      ..quadraticBezierTo(0, top + 1.38, -0.13, top + 1.3)
      ..close(),
    _fill(coat.edge),
  );
  canvas.restore();
}
