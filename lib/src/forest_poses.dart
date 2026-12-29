// The Vedafolk's livelier poses: running and sneaking from the side, down on
// the ground asleep or at yoga, feelings, and friends arm in arm.
part of 'forest_bodies.dart';

/// Birds and Thalassa are built differently, so some poses become their own
/// version: a bird sleeps sitting, and stretches its wings where others go
/// down on all fours.
ForestPose _fitted(_Coat coat, ForestPose pose) {
  final bird = coat.feet == _Feet.claws, fins = coat.feet == _Feet.fins;
  if (!bird && !fins) return pose;
  final side = coat.sideFace;
  final face = pose.turn != 0 ? pose.turn : (pose.face ?? 1);
  // where things go when facing right, turned to the way they face
  Offset near(double x, double y) => Offset(x * face, y);
  ForestPose sideways({
    required Offset back,
    Offset front = const Offset(0.66, -0.66),
    bool sitting = false,
    double tilt = 0,
    double drop = 0,
    double lean = 0,
    double hop = 0,
    bool lifted = false,
    bool calm = true,
    ForestMood mood = ForestMood.plain,
    bool walking = false,
  }) => ForestPose(
    face: face,
    gait: walking ? pose.gait : null,
    fast: walking && pose.fast,
    handL: face > 0 ? back : near(front.dx, front.dy),
    handR: face > 0 ? front : near(back.dx, back.dy),
    footR: lifted ? const Offset(0.28, -0.3) : const Offset(0.28, -0.1),
    sitting: sitting,
    // Thalassa's head is most of her, so she only nods
    headTilt: tilt * face * (fins ? 0.4 : 1),
    headDrop: drop * (fins ? 0.2 : 1),
    lean: lean * face,
    hop: hop,
    calm: calm,
    mood: mood,
  );
  const rest = Offset(-0.62, -0.4);
  if (side && pose.gait != null) {
    final beat = math.sin(4 * math.pi * pose.gait!);
    return sideways(
      back: pose.fast ? Offset(-1.0, -1.2 - 0.26 * beat) : rest,
      lifted: true,
      walking: true,
      lean: pose.fast ? 0.12 : 0.03 + (fins ? 0.03 * beat : 0),
      hop: fins && !pose.fast ? 0.05 + 0.04 * beat : pose.hop,
      calm: false,
      mood: pose.mood,
    );
  }
  // a wing or a flipper goes to the cheek, or tight across the front
  if (side && pose.mood == ForestMood.shy && pose.handL.dy < -1.2) {
    return ForestPose(
      face: face,
      handL: face > 0 ? const Offset(0.44, -1.2) : const Offset(-0.66, -0.66),
      handR: face > 0 ? const Offset(0.66, -0.66) : const Offset(-0.44, -1.2),
      headTilt: 0.1 * face,
      sitting: pose.sitting,
      dangle: pose.dangle,
      mood: pose.mood,
    );
  }
  if (side && pose.mood == ForestMood.cross && pose.elbowL != null) {
    return ForestPose(
      face: face,
      handL: face > 0 ? const Offset(0.5, -0.8) : const Offset(-0.66, -0.66),
      handR: face > 0 ? const Offset(0.66, -0.66) : const Offset(-0.5, -0.8),
      headTilt: -0.08 * face,
      sitting: pose.sitting,
      dangle: pose.dangle,
      mood: pose.mood,
    );
  }
  if (side && pose.stepping) {
    final fast = pose.hop > 0;
    return sideways(
      back: fast ? const Offset(-1.0, -1.3) : const Offset(-0.9, -0.95),
      lifted: true,
      lean: fast ? 0.12 : 0.08,
      hop: fast ? pose.hop : 0,
      calm: false,
    );
  }
  if (side && pose.treeLeg) {
    return sideways(back: const Offset(-0.62, -0.66), lifted: true);
  }
  if (side) {
    return switch (pose.floor) {
      ForestFloor.none => pose,
      ForestFloor.asleep => sideways(
        back: rest,
        sitting: true,
        tilt: 0.52,
        drop: 0.3,
      ),
      ForestFloor.child => sideways(
        back: const Offset(-0.95, -0.7),
        sitting: true,
        tilt: 0.42,
        drop: 0.2,
      ),
      ForestFloor.cat => sideways(back: rest, tilt: 0.34, drop: 0.1),
      ForestFloor.cow => sideways(
        back: const Offset(-1.0, -1.25),
        tilt: -0.24,
        calm: pose.calm,
      ),
      ForestFloor.laughing => sideways(
        back: const Offset(-0.95, -0.95),
        sitting: true,
        tilt: -0.34,
        lean: -0.14,
        calm: false,
        mood: ForestMood.laugh,
      ),
      ForestFloor.stargazing => sideways(
        back: rest,
        sitting: true,
        tilt: -0.46,
        calm: false,
        mood: ForestMood.gazing,
      ),
    };
  }
  // Nazm's face is painted with his neck, which has to stay on the ground
  final bow = coat.back == _Back.fan ? 0.25 : 1.0;
  return switch (pose.floor) {
    ForestFloor.none => pose,
    ForestFloor.asleep => ForestPose(
      sitting: true,
      crossed: true,
      calm: true,
      headTilt: -0.18,
      headDrop: 0.14 * bow,
      handL: const Offset(-0.56, -0.4),
      handR: const Offset(0.56, -0.4),
    ),
    ForestFloor.child => ForestPose(
      sitting: true,
      crossed: true,
      calm: true,
      headDrop: 0.36 * bow,
      handL: const Offset(-1.02, -0.3),
      handR: const Offset(1.02, -0.3),
    ),
    ForestFloor.cat => ForestPose(
      calm: true,
      headDrop: 0.2 * bow,
      handL: const Offset(-0.26, -0.6),
      handR: const Offset(0.26, -0.6),
    ),
    ForestFloor.cow => ForestPose(
      calm: pose.calm,
      headDrop: -0.06,
      handL: const Offset(-1.08, -1.12),
      handR: const Offset(1.08, -1.12),
    ),
    ForestFloor.laughing => const ForestPose(
      sitting: true,
      mood: ForestMood.laugh,
      lean: -0.14,
      headTilt: -0.14,
      handL: Offset(-0.18, -0.5),
      handR: Offset(0.22, -0.44),
    ),
    ForestFloor.stargazing => const ForestPose(
      sitting: true,
      mood: ForestMood.gazing,
      headTilt: -0.16,
      headDrop: -0.03,
      handL: Offset(-0.74, -0.3),
      handR: Offset(0.74, -0.3),
    ),
  };
}

/// Wide eyes with raised brows, or lowered lids under worried ones.
void _feeling(Canvas canvas, _Coat coat, bool special, ForestMood mood) {
  final eye = special ? const Offset(0.5, 0.03) : coat.eye;
  // a brow has to show on the face, beside a panda's dark patches
  final brow = coat.marks == _Marks.band ? _ink : coat.lash;
  // Luna's are great to begin with
  final size = coat.lidSize > 0.3 ? 0.27 : math.min(coat.lidSize, 0.15);
  for (final s in coat.sideFace ? [1.0] : [-1.0, 1.0]) {
    final at = Offset(s * eye.dx, eye.dy);
    final inner = -s; // towards the nose
    final up = coat.marks == _Marks.band
        ? 0.34
        : size + (_front && coat.profile != null ? 0.03 : 0.09);
    if (mood == ForestMood.thinking || mood == ForestMood.gazing) {
      // small dark eyes look up and aside; the great ones stay as they are
      if (coat.lidSize < 0.14 && coat.lash == _ink && !coat.sideFace) {
        canvas.drawCircle(at, coat.lidSize, _fill(coat.lid));
        final look = at + const Offset(0.035, -0.045);
        canvas.drawCircle(look, 0.085, _fill(_ink));
        canvas.drawCircle(
          look + const Offset(0.025, -0.035),
          0.032,
          _fill(Colors.white),
        );
      }
      if (coat.sideFace || s < 0 || mood == ForestMood.gazing) continue;
      canvas.drawPath(
        Path()
          ..moveTo(at.dx - 0.11, at.dy - up - 0.06)
          ..quadraticBezierTo(
            at.dx + 0.02,
            at.dy - up - 0.15,
            at.dx + 0.12,
            at.dy - up - 0.05,
          ),
        _stroke(brow, 0.045),
      );
      continue;
    }
    if (mood == ForestMood.wide) {
      if (coat.lidSize > 0.3) {
        canvas.drawCircle(at, coat.lidSize, _fill(coat.lid));
      }
      canvas.drawCircle(at, size + 0.035, _fill(_ink));
      canvas.drawCircle(at, size + 0.01, _fill(Colors.white));
      canvas.drawCircle(at, size * 0.52, _fill(_ink));
      canvas.drawCircle(
        at + Offset(-size * 0.2, -size * 0.22),
        size * 0.17,
        _fill(Colors.white),
      );
      if (coat.sideFace) continue;
      canvas.drawPath(
        Path()
          ..moveTo(at.dx - 0.1, at.dy - up - 0.05)
          ..quadraticBezierTo(
            at.dx,
            at.dy - up - 0.13,
            at.dx + 0.1,
            at.dy - up - 0.05,
          ),
        _stroke(brow, 0.045),
      );
      continue;
    }
    if (coat.drawnSideOn) {
      // half a frown is hard to read on one eye: closed, with a tear
      _happyEyes(canvas, coat, special, calm: true);
      if (s < 0) continue;
      final drop = at + Offset(-0.02, coat.lidSize + 0.05);
      canvas.drawPath(
        Path()
          ..moveTo(drop.dx, drop.dy - 0.05)
          ..cubicTo(
            drop.dx + 0.1,
            drop.dy + 0.12,
            drop.dx - 0.1,
            drop.dy + 0.12,
            drop.dx,
            drop.dy - 0.05,
          ),
        _fill(const Color(0xFF6FC3EE)),
      );
      continue;
    }
    // the upper lid comes halfway down
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.save();
    canvas.clipRect(const Rect.fromLTRB(-0.5, -0.5, 0.5, -0.015));
    canvas.drawCircle(Offset.zero, coat.lidSize, _fill(coat.lid));
    canvas.restore();
    canvas.drawLine(
      Offset(-coat.lashWidth, -0.015),
      Offset(coat.lashWidth, -0.015),
      _stroke(coat.lash, 0.04),
    );
    canvas.restore();
    canvas.drawLine(
      at + Offset(-inner * 0.11, -up + 0.03),
      at + Offset(inner * 0.09, -up - 0.06),
      _stroke(brow, 0.045),
    );
  }
}

/// A foot at the end of a leg that comes from anywhere.
void _foot(Canvas canvas, _Coat coat, Offset at, {double turn = 0}) {
  if (coat.feet == _Feet.claws) return _claw(canvas, coat, at, ahead: 1);
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.rotate(turn);
  if (coat.hoofed) {
    _hoof(canvas, coat, Offset.zero);
  } else {
    _oval(canvas, Offset.zero, coat.leg + 0.18, 0.29, coat.edge);
    _oval(canvas, Offset.zero, coat.leg + 0.13, 0.24, coat.paw);
    if (coat.nails) {
      for (final dx in [0.08, 0.19]) {
        _oval(canvas, Offset(dx, 0.04), 0.09, 0.08, const Color(0xFFEDE6DC));
      }
    }
  }
  canvas.restore();
}

/// A leg with a knee in it.
void _bentLeg(
  Canvas canvas,
  _Coat coat,
  Offset hip,
  Offset knee,
  Offset foot, {
  double turn = 0,
  bool rolling = false,
}) {
  // flat on the ground, the ankle ends above the sole; [rolling] keeps it
  // there however the foot turns
  final ankle = rolling
      ? foot + Offset(math.sin(turn), -math.cos(turn)) * 0.1
      : turn == 0 && foot.dy > -0.16
      ? foot - const Offset(0, 0.1)
      : foot;
  final path = Path()
    ..moveTo(hip.dx, hip.dy)
    ..quadraticBezierTo(knee.dx, knee.dy, ankle.dx, ankle.dy);
  if (coat.shines) {
    _shank(canvas, path, 0.12);
    _thigh(canvas, hip, foot);
  } else if (coat.feet == _Feet.claws) {
    canvas.drawPath(path, _stroke(coat.pad, 0.12));
  } else {
    canvas.drawPath(path, _stroke(coat.edge, coat.leg + 0.05));
    canvas.drawPath(path, _stroke(coat.limb, coat.leg));
    if (coat.socks) canvas.drawCircle(ankle, coat.leg / 2, _fill(coat.paw));
  }
  final toe = Offset(math.cos(turn) * 0.07, math.sin(turn) * 0.07);
  _foot(canvas, coat, foot + toe, turn: turn);
}

/// Running or tiptoeing, seen from the side, the face still looking out.
void _stepping(
  Canvas canvas,
  ForestAnimal animal,
  _Coat coat,
  ForestPose pose, {
  required bool special,
  required bool happy,
}) {
  final way = pose.turn < 0 ? -1.0 : 1.0;
  void leg(double x, Offset foot) {
    final hip = Offset(x, -0.52), back = foot.dx < -0.4;
    final knee = back
        ? Offset(-0.12, -0.24)
        : Offset(
            math.max(hip.dx, foot.dx) + 0.12,
            (hip.dy + foot.dy) / 2 - 0.1,
          );
    _bentLeg(
      canvas,
      coat,
      hip,
      knee,
      foot,
      turn: back
          ? 1.15
          : foot.dy < -0.15
          ? -0.25
          : 0,
    );
  }

  canvas.save();
  canvas.scale(way, 1);
  canvas.rotate(pose.lean);
  canvas.save();
  canvas.scale(-1, 1); // the tail streams out behind
  _tail(canvas, coat, ForestPose.stand);
  canvas.restore();
  Offset bend(Offset from, Offset to) =>
      Offset.lerp(from, to, 0.5)! + const Offset(-0.04, 0.2);
  const far = Offset(0.16, -1.02), near = Offset(-0.06, -1.0);
  _limb(canvas, coat, far, bend(far, pose.handR), pose.handR);
  if (pose.gait == null) {
    leg(0.14, pose.footR);
    leg(-0.1, pose.footL);
  } else {
    for (final (x, p) in [(0.1, 0.5), (-0.06, 0.0)]) {
      final (at, turn) = _stepAt(pose.gait! + p, pose.fast);
      final hip = Offset(x, -0.52);
      final knee = Offset(
        (hip.dx + at.dx) / 2 + 0.12 - (at.dy + 0.1) * 0.5,
        (hip.dy + at.dy) / 2 - 0.04,
      );
      _bentLeg(canvas, coat, hip, knee, at, turn: turn, rolling: true);
    }
  }
  _sideTorso(canvas, coat, ForestPose.stand);
  _limb(canvas, coat, near, bend(near, pose.handL), pose.handL, joined: true);
  canvas.restore();
  canvas.save();
  canvas.rotate(pose.lean * way);
  _head(
    canvas,
    animal,
    ForestPose(
      headShift: 0.12 * way,
      headTilt: -pose.lean * way * 0.6 + pose.headTilt,
      calm: pose.calm,
      mood: pose.mood,
    ),
    special: special,
    happy: happy,
  );
  canvas.restore();
}

/// The left foot against the right leg, the knee out to the side.
void _treeLeg(Canvas canvas, _Coat coat) {
  if (coat.feet == _Feet.claws) {
    canvas.drawLine(
      const Offset(-0.24, -0.34),
      const Offset(-0.1, -0.22),
      _stroke(coat.pad, 0.12),
    );
    return _claw(canvas, coat, const Offset(-0.1, -0.22));
  }
  final path = Path()
    ..moveTo(-0.3, -0.5)
    ..quadraticBezierTo(-0.92, -0.36, -0.04, -0.27);
  canvas.drawPath(path, _stroke(coat.edge, coat.leg * 0.86 + 0.05));
  canvas.drawPath(path, _stroke(coat.limb, coat.leg * 0.86));
  const at = Offset(0.04, -0.28);
  if (coat.hoofed) {
    _oval(canvas, at, 0.27, 0.33, coat.edge);
    _oval(canvas, at, 0.22, 0.28, coat.paw);
    return;
  }
  _oval(canvas, at, 0.35, 0.3, coat.edge);
  _oval(canvas, at, 0.3, 0.25, coat.paw);
}

/// Knees drawn up in front, feet flat on the ground.
void _knees(Canvas canvas, _Coat coat) {
  if (coat.feet == _Feet.claws) return;
  for (final s in [-1.0, 1.0]) {
    final knee = Offset(s * 0.27, -0.52), ankle = Offset(s * 0.3, -0.2);
    canvas.drawLine(knee, ankle, _stroke(coat.edge, coat.leg + 0.09));
    canvas.drawLine(knee, ankle, _stroke(coat.limb, coat.leg + 0.04));
    if (coat.socks) canvas.drawCircle(ankle, coat.leg / 2, _fill(coat.paw));
    final at = Offset(s * 0.32, -0.1);
    if (coat.hoofed) {
      _hoof(canvas, coat, at);
      continue;
    }
    _oval(canvas, at, coat.leg + 0.13, 0.29, coat.edge);
    _oval(canvas, at, coat.leg + 0.08, 0.24, coat.paw);
    if (coat.nails) _nails(canvas, at + const Offset(0, 0.05));
  }
}

/// A tail laid along [path], from its root to its tip.
void _tailAlong(Canvas canvas, _Coat coat, Path path) {
  final m = path.computeMetrics().first;
  Offset at(double t) => m.getTangentForOffset(m.length * t)!.position;
  switch (coat.tail) {
    case _Tail.none || _Tail.feathers:
      break;
    case _Tail.striped || _Tail.spotted:
      canvas.drawPath(path, _stroke(coat.edge, 0.23));
      canvas.drawPath(path, _stroke(coat.torso, 0.18));
      canvas.drawPath(
        m.extractPath(m.length * 0.84, m.length),
        _stroke(coat.tip, 0.18),
      );
      for (final t in [0.3, 0.5, 0.68]) {
        if (coat.tail == _Tail.striped) {
          _across(canvas, m, t, 0.06, 0.06, _ink);
        } else {
          canvas.drawCircle(at(t), 0.05, _fill(coat.tip));
        }
      }
    case _Tail.puff:
      for (final grow in [0.025, 0.0]) {
        for (final d in const [
          Offset.zero,
          Offset(0.1, -0.1),
          Offset(0.12, 0.05),
        ]) {
          canvas.drawCircle(
            at(0) + d,
            0.14 + grow,
            _fill(grow > 0 ? coat.edge : coat.torso),
          );
        }
      }
    case _Tail.flowing:
      canvas.drawPath(path, _stroke(coat.tip, 0.26));
      canvas.drawPath(
        path.shift(const Offset(0, -0.05)),
        _stroke(const Color(0xFFF0D8A6), 0.1),
      );
    case _Tail.thin:
      canvas.drawPath(path, _stroke(coat.edge, 0.07));
      _oval(canvas, at(1), 0.2, 0.15, coat.tip);
    case _Tail.bushy || _Tail.ringed:
      const steps = 60;
      for (final grow in [0.025, 0.0]) {
        for (var i = 0; i <= steps; i++) {
          final t = i / steps;
          final light = coat.tail == _Tail.ringed
              ? (t * 5.5).floor().isOdd
              : t > 0.72;
          canvas.drawCircle(
            at(t),
            0.07 + 0.14 * math.sin(math.pi * math.pow(t, 1.3)) + grow,
            _fill(
              grow > 0
                  ? coat.edge
                  : light
                  ? coat.tip
                  : coat.torso,
            ),
          );
        }
      }
  }
}

/// The body lying along the ground, the back up and the shoulders to the left.
/// With [bellyUp], on the back instead.
void _lyingTorso(
  Canvas canvas,
  _Coat coat,
  Offset middle,
  double tilt, {
  bool bellyUp = false,
  bool onBack = true,
}) {
  canvas.save();
  canvas.translate(middle.dx, middle.dy);
  canvas.rotate((bellyUp ? -math.pi : math.pi) / 2 + tilt);
  canvas.scale(0.84, bellyUp ? 1.24 : -1.24);
  canvas.translate(0, -ForestPose.stand.torsoY);
  _sideTorso(canvas, coat, ForestPose.stand, onBack: onBack && !bellyUp);
  canvas.restore();
}

void _haunch(Canvas canvas, _Coat coat, Offset at, double size) {
  _oval(canvas, at, size + 0.05, size * 0.88 + 0.05, coat.edge);
  _oval(canvas, at, size, size * 0.88, coat.limb);
  if (coat.marks == _Marks.stripes) {
    for (final dx in [-0.08, 0.1]) {
      canvas.drawLine(
        at + Offset(dx, -size * 0.36),
        at + Offset(dx - 0.03, -size * 0.12),
        _stroke(_ink, 0.06),
      );
    }
  } else if (coat.marks == _Marks.rosettes) {
    for (final d in const [Offset(-0.12, -0.1), Offset(0.12, -0.04)]) {
      _rosette(canvas, at + d, 0.06, coat.tip);
    }
  }
}

void _onFloor(
  Canvas canvas,
  ForestAnimal animal,
  _Coat coat,
  ForestPose pose, {
  required bool special,
  required bool happy,
}) {
  final way = pose.turn > 0 ? -1.0 : 1.0;
  canvas.drawOval(
    Rect.fromCenter(center: Offset.zero, width: 2.5, height: 0.26),
    Paint()
      ..color = const Color(0x40000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.06),
  );
  canvas.save();
  canvas.scale(way, 1);
  final Offset face;
  var tilt = 0.0;
  switch (pose.floor) {
    case ForestFloor.none:
      face = Offset.zero;
    case ForestFloor.asleep:
      _lyingTorso(canvas, coat, const Offset(0.44, -0.5), 0.06);
      _haunch(canvas, coat, const Offset(0.86, -0.4), 0.72);
      _foot(canvas, coat, const Offset(0.56, -0.12), turn: math.pi);
      _tailAlong(
        canvas,
        coat,
        Path()
          ..moveTo(1.14, -0.4)
          ..cubicTo(1.5, -0.1, 1.0, 0.04, 0.34, -0.06),
      );
      // the chin rests on the paws
      _limb(
        canvas,
        coat,
        const Offset(0.1, -0.3),
        const Offset(-0.1, -0.06),
        const Offset(-0.4, -0.1),
      );
      face = const Offset(-0.46, -0.84);
      tilt = -0.12;
    case ForestFloor.child:
      _tailAlong(
        canvas,
        coat,
        Path()
          ..moveTo(1.0, -0.62)
          ..cubicTo(1.4, -0.7, 1.5, -0.4, 1.42, -0.12),
      );
      for (final (x, y) in [(-1.12, -0.2), (-1.22, -0.1)]) {
        _limb(
          canvas,
          coat,
          const Offset(-0.05, -0.4),
          Offset(-0.5, y + 0.02),
          Offset(x, y),
        );
      }
      _lyingTorso(canvas, coat, const Offset(0.36, -0.58), -0.3);
      // sitting back on the heels
      _foot(canvas, coat, const Offset(1.08, -0.12));
      final shin = Path()
        ..moveTo(0.5, -0.2)
        ..lineTo(0.92, -0.19);
      canvas.drawPath(shin, _stroke(coat.edge, coat.leg * 0.8 + 0.05));
      canvas.drawPath(shin, _stroke(coat.limb, coat.leg * 0.8));
      _haunch(canvas, coat, const Offset(0.8, -0.5), 0.74);
      face = const Offset(-0.36, -0.76);
    case ForestFloor.cat || ForestFloor.cow:
      final cat = pose.floor == ForestFloor.cat;
      _allFours(canvas, coat, cat: cat, gait: pose.gait);
      face = Offset(-0.74, cat ? -0.96 : -1.3);
      tilt = cat ? -0.14 : 0.1;
    case ForestFloor.laughing || ForestFloor.stargazing:
      final laughing = pose.floor == ForestFloor.laughing;
      _tailAlong(
        canvas,
        coat,
        Path()
          ..moveTo(1.05, -0.24)
          ..cubicTo(1.4, -0.04, 1.6, -0.1, 1.78, -0.3),
      );
      if (coat.back == _Back.wings) {
        // spread out on the ground
        for (final (x, y, a) in [(0.0, -0.2, -0.06), (0.1, -0.13, 0.05)]) {
          canvas.save();
          canvas.translate(x, y);
          canvas.rotate(a);
          _oval(
            canvas,
            const Offset(0.62, 0),
            1.24,
            0.3,
            const Color(0xFFC9DCE8),
          );
          _oval(
            canvas,
            const Offset(0.62, 0),
            1.2,
            0.26,
            const Color(0xFFFFFFFF),
          );
          canvas.restore();
        }
      }
      void leg(double x, bool near) {
        if (laughing) {
          // kicking the air
          final foot = near
              ? const Offset(1.2, -1.08)
              : const Offset(0.78, -1.26);
          _bentLeg(
            canvas,
            coat,
            Offset(x, -0.52),
            Offset(x + 0.26, -0.72),
            foot,
            turn: near ? -0.9 : -1.4,
          );
        } else {
          _bentLeg(
            canvas,
            coat,
            Offset(x, -0.42),
            Offset(x + 0.42, -1.3),
            Offset(x + 0.5, -0.12),
          );
        }
      }
      leg(0.72, false);
      // an elbow shows beside the head
      _limb(
        canvas,
        coat,
        const Offset(-0.2, -0.4),
        const Offset(-0.7, -0.1),
        Offset(-1.24, laughing ? -0.16 : -0.5),
      );
      _lyingTorso(canvas, coat, const Offset(0.4, -0.48), 0, bellyUp: true);
      leg(0.86, true);
      _limb(
        canvas,
        coat,
        const Offset(0.06, -0.5),
        const Offset(0.1, -0.94),
        Offset(laughing ? 0.52 : 0.46, -0.84),
        joined: true,
      );
      face = Offset(-0.46, laughing ? -0.86 : -0.84);
      tilt = laughing ? -0.24 : -0.16;
  }
  canvas.restore();
  // long chins and manes need a little more room
  final under = switch (animal) {
    ForestAnimal.elephant => 0.14,
    ForestAnimal.koala || ForestAnimal.lion => 0.1,
    _ => 0.0,
  };
  canvas.translate(face.dx * way, face.dy - coat.lift * 0.8 - under);
  _head(
    canvas,
    animal,
    ForestPose(
      headTilt: tilt * way + pose.headTilt,
      headDrop: -ForestPose.stand.headY + coat.lift + pose.headDrop,
      calm: pose.calm,
      mood: pose.mood,
    ),
    special: special,
    happy: happy,
  );
}

/// On hands and knees: the back rounds up like a cat's, or dips like a cow's.
void _allFours(Canvas canvas, _Coat coat, {required bool cat, double? gait}) {
  // opposite corners move together; each foot slides back on the ground, then
  // lifts and reaches forward again
  void leg(double x, double phase) {
    final hip = Offset(x, -0.6);
    var up = 0.0;
    if (gait != null) {
      final p = (gait + phase) % 1;
      if (p < 0.5) {
        x += -0.16 + 0.64 * p;
      } else {
        final u = p * 2 - 1;
        x += 0.16 - 0.32 * u * u * (3 - 2 * u);
        up = 0.13 * math.sin(math.pi * u);
      }
    }
    canvas.drawLine(
      hip,
      Offset(x, -0.2 - up),
      _stroke(coat.edge, coat.leg * 0.86 + 0.05),
    );
    canvas.drawLine(
      hip,
      Offset(x, -0.2 - up),
      _stroke(coat.limb, coat.leg * 0.86),
    );
    if (coat.socks) {
      canvas.drawCircle(Offset(x, -0.2 - up), coat.leg * 0.43, _fill(coat.paw));
    }
    if (coat.hoofed) return _hoof(canvas, coat, Offset(x, -0.1 - up));
    _oval(
      canvas,
      Offset(x - 0.04, -0.1 - up),
      coat.leg + 0.09,
      0.29,
      coat.edge,
    );
    _oval(canvas, Offset(x - 0.04, -0.1 - up), coat.leg + 0.04, 0.24, coat.paw);
    if (coat.nails) _nails(canvas, Offset(x - 0.06, -0.05 - up));
  }

  final spine = Path()
    ..moveTo(-0.42, -0.74)
    ..quadraticBezierTo(0.16, cat ? -1.22 : -0.5, 0.72, -0.78);
  final m = spine.computeMetrics().first;
  final thick = 0.62 + (coat.width - 1.04) * 0.4;
  // a point on the back, [t] along from the shoulders, [out] from the spine
  Offset back(double t, double out) {
    final p = m.getTangentForOffset(m.length * t)!;
    return p.position + Offset(p.vector.dy, -p.vector.dx) * out;
  }

  _tailAlong(
    canvas,
    coat,
    cat
        ? (Path()
            ..moveTo(0.92, -0.78)
            ..cubicTo(1.3, -0.72, 1.36, -0.5, 1.3, -0.24))
        : (Path()
            ..moveTo(0.92, -0.86)
            ..cubicTo(1.3, -0.84, 1.4, -1.1, 1.26, -1.42)),
  );
  leg(-0.24, 0);
  leg(0.86, 0.5);
  if (coat.back == _Back.humps) {
    for (final t in [0.42, 0.74]) {
      _oval(canvas, back(t, thick * 0.52), 0.52, 0.5, coat.edge);
      _oval(canvas, back(t, thick * 0.52), 0.44, 0.42, coat.belly);
    }
  } else if (coat.back == _Back.wings) {
    for (var k = 3; k >= 0; k--) {
      canvas.save();
      final root = back(0.45, thick * 0.3);
      canvas.translate(root.dx, root.dy);
      canvas.rotate(0.35 + 0.28 * k);
      final reach = 1.0 - 0.12 * k;
      final feather = Rect.fromLTWH(-0.14, -reach, 0.28, reach);
      canvas.drawOval(feather.inflate(0.02), _fill(const Color(0xFFC9DCE8)));
      canvas.drawOval(
        feather,
        _fill(k.isOdd ? const Color(0xFFFFFFFF) : const Color(0xFFEAF3F8)),
      );
      canvas.restore();
    }
  }
  if (coat.fluff != null) {
    for (final edge in [true, false]) {
      for (var i = 0; i <= 9; i++) {
        for (final side in [-1.0, 1.0]) {
          canvas.drawCircle(
            back(i / 9, side * thick * 0.43),
            edge ? 0.155 : 0.13,
            _fill(
              edge
                  ? coat.edge
                  : i.isEven
                  ? coat.torso
                  : coat.fluff!,
            ),
          );
        }
      }
    }
  }
  canvas.drawPath(spine, _stroke(coat.torso, thick));
  switch (coat.marks) {
    case _Marks.band:
      canvas.drawPath(
        m.extractPath(0, m.length * 0.24),
        _stroke(coat.limb, thick),
      );
    case _Marks.stripes:
      for (final t in [0.42, 0.6, 0.78, 0.94]) {
        canvas.drawLine(
          back(t, thick * 0.47),
          back(t + 0.01, thick * 0.16),
          _stroke(_ink, 0.07),
        );
      }
    case _Marks.rosettes:
      for (final (t, out) in [
        (0.4, 0.3), (0.52, 0.02), (0.62, 0.32), (0.74, 0.04), (0.86, 0.3), //
      ]) {
        _rosette(canvas, back(t, thick * out), 0.065, coat.tip);
      }
    case _Marks.dorsal:
      final line = Path()
        ..moveTo(back(0.1, thick * 0.45).dx, back(0.1, thick * 0.45).dy);
      for (var t = 0.15; t < 1; t += 0.05) {
        final p = back(t, thick * 0.45);
        line.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(line, _stroke(coat.tip, 0.09));
    default:
      break;
  }
  if (coat.back == _Back.shoulder) {
    _oval(canvas, back(0.16, thick * 0.24), 0.84, 0.72, coat.limb);
  }
  leg(-0.46, 0.5);
  leg(0.64, 0);
}

/// Where a held thing goes, in head units, between the paws or on the wing.
Offset forestHeldAt(ForestAnimal animal, ForestPose pose) {
  final coat = _coatOf(animal), side = coat.profile;
  if (side != null) {
    return Offset(0.66, -0.96 + (pose.sitting ? side.drop : 0));
  }
  if (coat.feet == _Feet.fins) {
    return Offset(0.5, pose.sitting ? -0.62 : -0.92);
  }
  return Offset.lerp(pose.handL, pose.handR, 0.5)!;
}

/// Paints something on the head of a friend in [pose], such as a hat, in the
/// units of [paintAnimalHead] (the head's radius is 1, its centre at zero). For
/// the held things of [paintForestFriend], in the friend's own units.
void paintOnForestHead(
  Canvas canvas,
  ForestAnimal animal,
  ForestPose pose,
  void Function(Canvas canvas) paint,
) {
  final coat = _coatOf(animal), as = _fitted(coat, pose);
  final at = _headAt(coat, as);
  canvas.save();
  // as in [_head]
  canvas.translate(at.dx, at.dy + 0.6);
  canvas.rotate(as.headTilt);
  canvas.translate(0, -0.6);
  canvas.scale(
    coat.headScale * (coat.sideFace ? _facing(as) : 1),
    coat.headScale,
  );
  paint(canvas);
  canvas.restore();
}

/// An open book seen from the cover side, a gold star on the front.
void paintBook(
  Canvas canvas,
  Offset at,
  double size, {
  Color color = const Color(0xFF3F6FA8),
}) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  Path half(double s, double grow) => Path()
    ..moveTo(0, -0.28 - grow)
    ..lineTo(s * (0.48 + grow), -0.36 - grow)
    ..lineTo(s * (0.48 + grow), 0.26 + grow)
    ..lineTo(0, 0.34 + grow)
    ..close();
  for (final s in [-1.0, 1.0]) {
    // the pages show above the cover
    canvas.drawPath(
      half(s, 0).shift(const Offset(0, -0.05)),
      _fill(const Color(0xFFFFF8E8)),
    );
    canvas.drawPath(half(s, 0.02), _fill(Color.lerp(color, _ink, 0.35)!));
    canvas.drawPath(
      half(s, 0),
      _fill(s < 0 ? color : Color.lerp(color, Colors.white, 0.1)!),
    );
  }
  canvas.drawLine(
    const Offset(0, -0.27),
    const Offset(0, 0.33),
    _stroke(Color.lerp(color, _ink, 0.35)!, 0.05),
  );
  final star = Path();
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4, r = i.isEven ? 0.12 : 0.045;
    final p = Offset(0.24 + math.sin(a) * r, -0.02 - math.cos(a) * r);
    i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
  }
  canvas.drawPath(star..close(), _fill(const Color(0xFFE8C36A)));
  canvas.restore();
}

/// A round cup of something warm.
void paintCup(
  Canvas canvas,
  Offset at,
  double size, {
  Color color = const Color(0xFFD9694F),
}) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  for (final x in [-0.1, 0.1]) {
    canvas.drawPath(
      Path()
        ..moveTo(x, -0.3)
        ..cubicTo(x - 0.09, -0.4, x + 0.09, -0.48, x, -0.6),
      _stroke(const Color(0x99FFFFFF), 0.045),
    );
  }
  canvas.drawPath(
    Path()
      ..moveTo(-0.27, -0.2)
      ..lineTo(0.27, -0.2)
      ..cubicTo(0.27, 0.12, 0.16, 0.24, 0, 0.24)
      ..cubicTo(-0.16, 0.24, -0.27, 0.12, -0.27, -0.2)
      ..close(),
    _fill(color),
  );
  _oval(canvas, const Offset(0, -0.2), 0.54, 0.15, const Color(0xFFFFF4E2));
  _oval(canvas, const Offset(0, -0.19), 0.44, 0.1, const Color(0xFFA8683C));
  canvas.restore();
}

/// A friend looking round a tree on the left, one paw on the bark.
void paintForestPeek(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  bool happy = false,
}) {
  final coat = _coatOf(animal);
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    happy: happy,
    pose: ForestPose(
      lean: 0.16,
      headTilt: 0.04,
      face: coat.sideFace ? 1 : null,
    ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  const bark = Color(0xFF7A5638);
  final trunk = Path()
    ..moveTo(-1.42, 0.06)
    ..quadraticBezierTo(-1.08, -0.1, -1.08, -0.6)
    ..lineTo(-1.04, -3.6)
    ..lineTo(-0.1, -3.6)
    ..lineTo(-0.12, -0.6)
    ..quadraticBezierTo(-0.1, -0.1, 0.22, 0.06)
    ..quadraticBezierTo(-0.6, 0.18, -1.42, 0.06)
    ..close();
  canvas.drawPath(trunk, _fill(bark));
  for (final (x, y, l) in [
    (-0.3, -3.2, 0.5),
    (-0.8, -2.6, 0.5),
    (-0.42, -2.1, 0.6),
    (-0.86, -1.3, 0.55), //
    (-0.5, -0.8, 0.4), (-0.7, -0.35, 0.2),
  ]) {
    canvas.drawLine(
      Offset(x, y),
      Offset(x + 0.02, y + l),
      _stroke(const Color(0xFF5F4029), 0.05),
    );
  }
  if (!coat.sideFace) {
    _limb(
      canvas,
      coat,
      const Offset(-0.02, -0.92),
      const Offset(-0.14, -0.94),
      const Offset(-0.34, -1.0),
    );
  }
  canvas.restore();
}

/// Friends in a row, each with an arm round the next, [ground] in the middle.
void paintForestGroup(
  Canvas canvas,
  List<(ForestAnimal, bool)> friends,
  Offset ground,
  double radius, {
  double gap = 1.86,
  bool happy = true,
}) {
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  double x(int i) => (i - (friends.length - 1) / 2) * gap;
  void at(int i, void Function(_Coat coat) draw) {
    canvas.save();
    canvas.translate(x(i), 0);
    draw(_coats[friends[i].$1]!);
    canvas.restore();
  }

  ForestPose pose(int i) => ForestPose(
    tailLeft: i == 0 && friends.length > 1,
    headTilt: friends.length == 1
        ? 0
        : 0.07 * (1 - 2 * i / (friends.length - 1)),
    // beaks point outwards, clear of the next friend
    face: i * 2 < friends.length ? -1 : 1,
  );
  // big ears, beaks and friends seen from the side go behind the others
  int depth(int i) {
    final coat = _coats[friends[i].$1]!;
    return coat.sideFace
        ? 0
        : coat.goesBehind
        ? 1
        : 2;
  }

  final order = [for (var i = 0; i < friends.length; i++) i]
    ..sort((a, b) => depth(a) != depth(b) ? depth(a) - depth(b) : a - b);
  for (final i in order) {
    final (animal, _) = friends[i];
    at(i, (coat) {
      _shadow(canvas);
      if (coat.feet == _Feet.fins) {
        _finned(canvas, animal, coat, pose(i), happy: happy);
      } else if (coat.profile != null) {
        _longNecked(canvas, animal, coat, pose(i), happy: happy);
      }
    });
  }
  for (var i = 0; i < friends.length; i++) {
    at(i, (coat) {
      if (coat.sideFace) return;
      canvas.save();
      if (pose(i).tailLeft) canvas.scale(-1, 1);
      _tail(canvas, coat, pose(i));
      canvas.restore();
      _onBack(canvas, coat, pose(i));
      _leg(canvas, coat, -1, pose(i).footL);
      _leg(canvas, coat, 1, pose(i).footR);
      _torso(canvas, coat, pose(i).torsoY);
      // the arm at the end of the row hangs down
      if (i == 0) _arm(canvas, coat, -1, pose(i).handL, pose(i));
      if (i == friends.length - 1)
        _arm(canvas, coat, 1, pose(i).handR, pose(i));
    });
  }
  // one arm over the shoulder, the other round the waist
  for (var i = 0; i + 1 < friends.length; i++) {
    for (final (who, s, y) in [(i + 1, -1.0, -0.68), (i, 1.0, -0.98)]) {
      at(who, (coat) {
        if (coat.sideFace) return;
        final from = Offset(s * 0.4, -1.04), to = Offset(s * (gap - 0.56), y);
        _limb(
          canvas,
          coat,
          from,
          Offset.lerp(from, to, 0.5)! + const Offset(0, 0.1),
          to,
          joined: true,
        );
      });
    }
  }
  for (final i in order) {
    final (animal, special) = friends[i];
    at(i, (coat) {
      if (coat.sideFace) return;
      _head(canvas, animal, pose(i), special: special, happy: happy);
    });
  }
  canvas.restore();
}
