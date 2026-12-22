// In the air: the birds and Tulpar on the wing. Those who cannot fly find a way
// of their own: Aroha goes up with balloons, Eira flies under water, and
// Thalassa leaps.
part of 'forest_bodies.dart';

/// Tulpar's wings, as feathered as any bird's.
const _pegasus = _Coat(
  torso: Color(0xFFFFFFFF),
  belly: Color(0xFFFFFFFF),
  limb: Color(0xFFF6FAFC),
  edge: Color(0xFFB9CFDD),
  paw: Color(0xFFEAF3F8),
  pad: Color(0xFFC9DCE8),
  eye: Offset.zero,
  lid: Color(0xFFFFFFFF),
  feet: _Feet.claws,
);

/// Whether a friend can take to the air, by any means.
bool canForestFly(ForestAnimal animal) =>
    _coats[animal]!.feet == _Feet.claws ||
    _coats[animal]!.feet == _Feet.fins ||
    animal == ForestAnimal.horse;

/// A friend in flight with the middle of the body at [at]. [beat] is how high
/// the wings are, from 1 (up) to -1 (down); [climb] tips the nose up, in
/// radians. For a film, move [beat] as a sine and [at] a little against it.
void paintForestFlying(
  Canvas canvas,
  ForestAnimal animal,
  Offset at,
  double radius, {
  double beat = 1,
  double climb = 0,
  double way = 1,
  ForestMood mood = ForestMood.happy,
}) {
  final coat = _coatOf(animal);
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(radius);
  if (animal == ForestAnimal.kiwi) {
    _ballooning(canvas, animal, beat, mood);
  } else if (coat.feet == _Feet.fins) {
    _leaping(canvas, animal, coat, way, mood);
  } else {
    canvas.scale(way, 1);
    canvas.rotate(-climb);
    coat.profile != null
        ? _longNeckedFlight(canvas, animal, coat, beat, climb, mood)
        : _roundFlight(canvas, animal, coat, beat, climb, way, mood);
  }
  canvas.restore();
}

/// One spread wing from the shoulder at [from], [far] on the other side.
void _flightWing(
  Canvas canvas,
  _Coat coat,
  Offset from,
  double beat, {
  bool far = false,
  double size = 1.5,
}) {
  // from straight up and back, round to a little below level
  final a = math.pi + 0.42 * math.pi * (0.4 + 0.6 * beat) + (far ? 0.3 : 0);
  canvas.save();
  canvas.translate(from.dx, from.dy);
  canvas.scale(size * (far ? 0.9 : 1));
  final tip = Offset(math.cos(a), math.sin(a)) * 1.02;
  final bow = Offset(-tip.dy, tip.dx) * 0.16;
  _wing(canvas, coat, Offset.zero, tip * 0.5 + bow, tip, spread: true);
  canvas.restore();
}

/// A crane, a stork or a monal: neck out ahead, legs trailing.
void _longNeckedFlight(
  Canvas canvas,
  ForestAnimal animal,
  _Coat coat,
  double beat,
  double climb,
  ForestMood mood,
) {
  final side = coat.profile!, size = side.size.width / 1.2;
  const forward = 0.72;
  _flightWing(
    canvas,
    coat,
    const Offset(0.3, -0.12),
    beat,
    far: true,
    size: 1.4 * size,
  );
  // the legs stream out behind, under the tail
  final back = side.size.width * 0.3;
  for (final (dy, len) in [(0.2, 0.92), (0.27, 1.02)]) {
    final hip = Offset(-back, dy);
    final foot = hip + Offset(-len * (coat.shines ? 0.62 : 1), 0.02);
    final path = Path()
      ..moveTo(hip.dx, hip.dy)
      ..lineTo(foot.dx, foot.dy);
    if (coat.shines) {
      _shank(canvas, path, side.leg);
    } else {
      canvas.drawPath(path, _stroke(coat.pad, side.leg));
    }
    for (final a in [-0.24, 0.0, 0.24]) {
      canvas.drawLine(
        foot,
        foot + Offset(-math.cos(a), math.sin(a)) * 0.2,
        _stroke(coat.pad, 0.06),
      );
    }
  }
  canvas.save();
  canvas.rotate(forward);
  canvas.translate(-side.body.dx, -side.body.dy);
  final pose = ForestPose(
    face: 1,
    headTilt: -forward * 0.62 + climb * 0.5,
    headDrop: 0.06,
    mood: mood,
  );
  canvas.save();
  if (!coat.shines) canvas.translate(-0.3, -0.2);
  _head(canvas, animal, pose, special: false, happy: false);
  canvas.restore();
  canvas.translate(side.body.dx, side.body.dy);
  canvas.rotate(-forward - side.tilt - 0.06);
  canvas.translate(-side.body.dx, -side.body.dy);
  _longNeckedBody(canvas, coat, const ForestPose(face: 1), legs: false);
  canvas.restore();
  _flightWing(canvas, coat, const Offset(0.16, -0.12), beat, size: 1.5 * size);
}

/// A round-faced bird or Tulpar: the body level, the face looking out.
void _roundFlight(
  Canvas canvas,
  ForestAnimal animal,
  _Coat coat,
  double beat,
  double climb,
  double way,
  ForestMood mood,
) {
  final horse = animal == ForestAnimal.horse, swim = coat.flippers;
  final wings = horse ? _pegasus : coat;
  void wing(bool far) {
    final from = Offset(far ? 0.24 : 0.06, -0.2);
    if (!swim) {
      return _flightWing(
        canvas,
        wings,
        from,
        beat,
        far: far,
        size: horse ? 1.5 : 1.42,
      );
    }
    final a = math.pi - 0.5 * beat - (far ? -0.5 : 0.35);
    final to = from + Offset(math.cos(a), math.sin(a)) * 0.95;
    _flipper(
      canvas,
      coat,
      from + const Offset(0, 0.14),
      Offset.lerp(from, to, 0.5)!,
      to,
    );
  }

  wing(true);
  if (coat.back == _Back.fan) {
    // his train streams out behind him
    for (final (a, reach) in const [
      (0.3, 1.5), (-0.26, 1.5), (0.17, 1.76), (-0.13, 1.76), (0.02, 1.9), //
    ]) {
      canvas.save();
      canvas.translate(-0.3, 0);
      canvas.rotate(-a);
      final feather = Rect.fromLTWH(-reach, -0.2, reach, 0.4);
      canvas.drawOval(feather, _fill(const Color(0xFF3FB59A)));
      canvas.drawOval(feather.deflate(0.035), _fill(const Color(0xFF1F7A6B)));
      for (final (d, c) in const [
        (0.26, Color(0xFFE8B84A)),
        (0.17, Color(0xFF2A6FB0)),
        (0.08, Color(0xFF14283A)),
      ]) {
        _oval(canvas, Offset(-reach + 0.22, 0), d, d, c);
      }
      canvas.restore();
    }
  } else if (coat.tail == _Tail.feathers || swim) {
    for (final a in [0.26, -0.26, 0.0]) {
      canvas.save();
      canvas.translate(-0.62, 0.02);
      canvas.rotate(a);
      _oval(canvas, const Offset(-0.24, 0), swim ? 0.5 : 0.78, 0.26, coat.edge);
      _oval(
        canvas,
        const Offset(-0.24, 0),
        swim ? 0.44 : 0.72,
        0.21,
        swim ? coat.torso : coat.tip,
      );
      canvas.restore();
    }
  } else if (horse) {
    canvas.save();
    canvas.scale(-1, 1);
    _tailAlong(
      canvas,
      coat,
      Path()
        ..moveTo(0.7, -0.1)
        ..cubicTo(1.1, -0.34, 1.3, 0.1, 1.7, -0.06),
    );
    canvas.restore();
  }
  if (horse) {
    // galloping on nothing at all
    for (final (hip, knee, foot, turn) in const [
      (Offset(0.5, 0.2), Offset(0.92, 0.3), Offset(0.84, 0.72), 0.3),
      (Offset(-0.5, 0.2), Offset(-0.6, 0.62), Offset(-1.02, 0.66), 1.0),
      (Offset(0.36, 0.24), Offset(0.92, 0.44), Offset(1.12, 0.78), -0.1),
      (Offset(-0.6, 0.2), Offset(-0.86, 0.5), Offset(-1.24, 0.42), 1.3),
    ]) {
      _bentLeg(canvas, coat, hip, knee, foot, turn: turn);
    }
  } else {
    for (final dy in [0.2, 0.3]) {
      final foot = Offset(-0.86, dy + 0.04);
      canvas.drawLine(Offset(-0.4, dy - 0.02), foot, _stroke(coat.pad, 0.11));
      for (final a in [-0.3, 0.0, 0.3]) {
        canvas.drawLine(
          foot,
          foot + Offset(-math.cos(a), math.sin(a)) * 0.16,
          _stroke(coat.pad, 0.08),
        );
      }
    }
  }
  canvas.save();
  canvas.scale(-1, 1); // built to face left
  // Tulpar's wings and Nazm's train are drawn on their own here
  _lyingTorso(canvas, coat, Offset.zero, 0.06, onBack: false);
  canvas.restore();
  wing(false);
  // the face looks out and stays level
  canvas.save();
  canvas.translate(0.72, -0.34 - coat.lift * 0.5);
  canvas.rotate(climb);
  canvas.scale(way, 1);
  if (coat.back == _Back.fan) {
    // the foot of his neck is inside the body
    canvas.clipPath(
      Path()
        ..addRect(const Rect.fromLTRB(-2, -3, 2, 0.2))
        ..addOval(
          Rect.fromCenter(
            center: const Offset(0, 0.234),
            width: 1.36,
            height: 1.38,
          ),
        ),
    );
  }
  canvas.translate(0, -ForestPose.stand.headY + coat.lift);
  _head(
    canvas,
    animal,
    ForestPose(headTilt: way * -0.08, mood: mood),
    special: false,
    happy: false,
  );
  canvas.restore();
}

/// Aroha has no wings to speak of, but she does have balloons.
void _ballooning(
  Canvas canvas,
  ForestAnimal animal,
  double beat,
  ForestMood mood,
) {
  final sway = 0.05 * beat;
  canvas.rotate(sway);
  const knot = Offset(0.86, -1.02);
  for (final (at, c) in const [
    (Offset(0.2, -3.0), Color(0xFFE56F6F)),
    (Offset(1.5, -2.9), Color(0xFF5FA8D8)),
    (Offset(0.86, -3.3), Color(0xFFF2B63A)),
    (Offset(0.5, -2.5), Color(0xFF7DB07E)),
    (Offset(1.2, -2.42), Color(0xFFB58BD8)),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(knot.dx, knot.dy)
        ..quadraticBezierTo(
          (knot.dx + at.dx) / 2 + 0.06,
          (knot.dy + at.dy) / 2,
          at.dx,
          at.dy + 0.4,
        ),
      _stroke(const Color(0xCCFFFFFF), 0.025),
    );
    paintBalloon(canvas, at, 0.4, color: c);
  }
  canvas.translate(0, 1.0);
  final coat = _coatOf(animal);
  // no shadow under her: she is off the ground
  final pose = ForestPose(
    handL: const Offset(-0.86, -1.0),
    handR: const Offset(0.86, -2.02),
    footL: const Offset(-0.32, -0.02),
    footR: const Offset(0.32, -0.12),
    mood: mood,
  );
  _leg(canvas, coat, -1, pose.footL);
  _leg(canvas, coat, 1, pose.footR);
  _torso(canvas, coat, pose.torsoY);
  _arm(canvas, coat, -1, pose.handL, pose);
  _head(canvas, animal, pose, special: false, happy: false);
  _arm(canvas, coat, 1, pose.handR, pose);
}

/// A balloon with a shine on it, [at] its middle.
void paintBalloon(
  Canvas canvas,
  Offset at,
  double size, {
  Color color = const Color(0xFFE56F6F),
}) {
  canvas.drawPath(
    Path()
      ..moveTo(at.dx, at.dy + size * 0.98)
      ..lineTo(at.dx - size * 0.14, at.dy + size * 1.2)
      ..lineTo(at.dx + size * 0.14, at.dy + size * 1.2)
      ..close(),
    _fill(color),
  );
  _oval(canvas, at, size * 1.76, size * 2.1, color);
  _oval(
    canvas,
    at + Offset(-size * 0.34, -size * 0.42),
    size * 0.34,
    size * 0.52,
    const Color(0x66FFFFFF),
  );
}

/// Thalassa clear of the water, in a curve of spray.
void _leaping(
  Canvas canvas,
  ForestAnimal animal,
  _Coat coat,
  double way,
  ForestMood mood,
) {
  canvas.scale(way, 1);
  // the arc she came up in
  for (final (i, (x, y, r)) in const [
    (-1.5, 1.0, 0.1), (-1.32, 0.66, 0.07), (-1.66, 0.62, 0.06), //
    (-1.12, 0.94, 0.08), (-1.4, 0.3, 0.05), (-0.9, 1.16, 0.07),
  ].indexed) {
    canvas.drawCircle(
      Offset(x, y),
      r,
      _fill(Color(i.isEven ? 0xFFCFE6F3 : 0xFFFFFFFF)),
    );
  }
  canvas.rotate(0.42);
  canvas.translate(0, 1.1);
  const pose = ForestPose(
    face: 1,
    handL: Offset(-0.86, -1.24),
    handR: Offset(0.7, -0.7),
  );
  _finned(
    canvas,
    animal,
    coat,
    ForestPose(face: 1, handL: pose.handL, handR: pose.handR, mood: mood),
    happy: false,
  );
}
