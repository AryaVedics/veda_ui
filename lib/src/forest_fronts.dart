// Sora, Vesna and Thalassa seen from the front. They are drawn side-on unless a
// pose asks for [ForestPose.front]. Their faces are in forest_animals.dart.
part of 'forest_bodies.dart';

/// The coats of the friends who can turn to the front. Danphe is built like the
/// other upright birds; the rest have bodies of their own below.
const _frontCoats = {
  ForestAnimal.monal: _monalFrontCoat,
  ForestAnimal.crane: _Coat(
    torso: Color(0xFFFBFBF8),
    belly: Color(0xFFFFFFFF),
    limb: Color(0xFFFBFBF8),
    edge: Color(0xFFC3CAD3),
    paw: Color(0xFF2E2D33),
    pad: Color(0xFF5F5D66),
    eye: Offset(0.164, -0.348),
    lid: Color(0xFFFBFBF8),
    feet: _Feet.claws,
    lidSize: 0.085,
    lashWidth: 0.08,
    lift: 0.36,
    headScale: 1.15,
    goesBehind: true,
    tip: Color(0xFF2E2D33),
    profile: _Profile(neck: 0, body: Offset(0, -0.98), size: Size(1.06, 0.92)),
  ),
  ForestAnimal.stork: _Coat(
    torso: Color(0xFFFBFBF8),
    belly: Color(0xFFFFFFFF),
    limb: Color(0xFFFBFBF8),
    edge: Color(0xFFC3CAD3),
    paw: Color(0xFF2E2D33),
    pad: Color(0xFFE0523A),
    eye: Offset(0.185, -0.352),
    lid: Color(0xFFFBFBF8),
    feet: _Feet.claws,
    lidSize: 0.09,
    lashWidth: 0.08,
    lift: 0.44,
    goesBehind: true,
    tip: Color(0xFFFBFBF8),
    profile: _Profile(neck: 0, body: Offset(0, -0.98), size: Size(1.06, 0.94)),
  ),
  ForestAnimal.dolphin: _Coat(
    torso: Color(0xFF6FA2C8),
    belly: Color(0xFFEAF3F8),
    limb: Color(0xFF5887AF),
    edge: Color(0xFF4A7699),
    paw: Color(0xFF5887AF),
    pad: Color(0xFF4A7699),
    eye: Offset(0.47, -0.032),
    lid: Color(0xFF6FA2C8),
    lidSize: 0.125,
    feet: _Feet.fins,
    floats: true,
  ),
};

/// Danphe turns to the front in any pose. The others are side-on by nature when
/// they walk, turn or lie down.
bool _turnsToFront(ForestAnimal? animal, ForestPose pose) =>
    pose.front &&
    !_front &&
    _frontCoats.containsKey(animal) &&
    (animal == ForestAnimal.monal ||
        pose.gait == null && pose.turn == 0 && pose.floor == ForestFloor.none);

/// A crane or a stork, upright on two long legs with a wing at each side.
void _longNeckedFront(
  Canvas canvas,
  ForestAnimal animal,
  _Coat coat,
  ForestPose pose, {
  required bool happy,
  void Function(Canvas canvas)? held,
}) {
  final side = coat.profile!;
  final middle = side.body + Offset(0, pose.sitting ? side.drop : 0);
  final w = side.size.width, h = side.size.height;

  // a hanging wing lies folded down the side, and unfolds as the hand is raised
  // or brought in to the front
  double smooth(double t) {
    t = t.clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  void wing(double s, Offset hand) {
    final from = middle + Offset(s * w * 0.36, -h * 0.2);
    final rest = middle + Offset(s * w * 0.46, h * 0.36);
    final use = math.max(
      smooth((-0.68 - hand.dy) / 0.35),
      smooth((0.56 - hand.dx * s) / 0.3),
    );
    final to = Offset.lerp(rest, hand, held != null ? 1 : use)!;
    final given = s < 0 ? pose.elbowL : pose.elbowR;
    _wing(
      canvas,
      coat,
      from,
      given ?? Offset.lerp(from, to, 0.5)! + Offset(s * 0.14, 0.06),
      to,
      joined: true,
    );
  }

  bool raised(Offset hand) => hand.dy < middle.dy - h * 0.36;

  canvas.save();
  // the body leans along with the head
  canvas.skew(-pose.headShift / -pose.headY, 0);
  // the ends of the tail, showing behind
  for (final turn in pose.sitting ? const <double>[] : [-0.5, 0.5, 0.0]) {
    canvas.save();
    canvas.translate(0, middle.dy + h * 0.22);
    canvas.rotate(turn);
    _oval(canvas, const Offset(0, 0.2), 0.25, 0.56, coat.edge);
    _oval(canvas, const Offset(0, 0.2), 0.2, 0.51, coat.tip);
    canvas.restore();
  }
  final bottom = middle.dy + h * 0.42;
  for (final s in [-1.0, 1.0]) {
    if (pose.sitting) continue;
    final foot = s < 0 ? pose.footL : pose.footR;
    final hip = Offset(s * 0.17, bottom);
    final at = Offset(s * 0.17 + (foot.dx - s * 0.28) * 0.7, foot.dy);
    // a lifted foot bends the knee outwards
    final up = smooth((-0.1 - foot.dy) / 0.3);
    final knee = Offset(
      (hip.dx + at.dx) / 2 + s * 0.2 * up,
      (hip.dy + at.dy) / 2,
    );
    canvas.drawPath(
      Path()
        ..moveTo(hip.dx, hip.dy)
        ..quadraticBezierTo(knee.dx, knee.dy, at.dx, at.dy),
      _stroke(coat.pad, side.leg),
    );
    _claw(canvas, coat, at);
  }
  final body = Path()
    ..addOval(Rect.fromCenter(center: middle, width: w, height: h));
  canvas.drawPath(body, _fill(coat.torso));
  canvas.save();
  canvas.clipPath(body);
  _oval(canvas, middle + Offset(0, h * 0.16), w * 0.7, h * 0.8, coat.belly);
  canvas.restore();
  if (pose.sitting) {
    // the feet stick out in front
    for (final s in [-1.0, 1.0]) {
      _claw(canvas, coat, Offset(s * 0.22, -0.14));
    }
  }
  canvas.restore();

  if (held == null) {
    if (!raised(pose.handL)) wing(-1, pose.handL);
    if (!raised(pose.handR)) wing(1, pose.handR);
  }
  _head(canvas, animal, pose, special: false, happy: happy);
  if (held != null) held(canvas);
  if (held != null || raised(pose.handL)) wing(-1, pose.handL);
  if (held != null || raised(pose.handR)) wing(1, pose.handR);
}

/// Thalassa from the front: her pale underside, and a flipper at each side.
void _finnedFront(
  Canvas canvas,
  ForestAnimal animal,
  _Coat coat,
  ForestPose pose, {
  required bool happy,
  void Function(Canvas canvas)? held,
}) {
  void flipper(double s, Offset hand) {
    final from = Offset(s * 0.46, pose.torsoY - 0.26);
    final given = s < 0 ? pose.elbowL : pose.elbowR;
    _flipper(
      canvas,
      coat,
      from,
      given ?? Offset.lerp(from, hand, 0.5)! + Offset(s * 0.12, 0.08),
      hand,
    );
  }

  bool raised(Offset hand) => hand.dy < pose.headY + 0.75;

  final top = pose.headY;
  canvas.save();
  canvas.skew(-pose.headShift / -pose.headY, 0);
  void flukes(Offset at, double size) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(size);
    canvas.drawPath(
      Path()
        ..moveTo(0, -0.14)
        ..cubicTo(0.2, -0.2, 0.5, -0.14, 0.62, 0.1)
        ..cubicTo(0.4, 0.06, 0.16, 0.08, 0, 0.16)
        ..cubicTo(-0.16, 0.08, -0.4, 0.06, -0.62, 0.1)
        ..cubicTo(-0.5, -0.14, -0.2, -0.2, 0, -0.14)
        ..close(),
      _fill(coat.limb),
    );
    canvas.restore();
  }

  final body = Path();
  if (pose.sitting) {
    body
      ..moveTo(-0.62, top + 0.3)
      ..cubicTo(-0.86, -0.6, -0.7, -0.04, 0, -0.04)
      ..cubicTo(0.7, -0.04, 0.86, -0.6, 0.62, top + 0.3)
      ..close();
  } else {
    flukes(const Offset(0, -0.12), 1);
    body
      ..moveTo(-0.7, top + 0.3)
      ..cubicTo(-0.82, -0.92, -0.42, -0.5, -0.15, -0.14)
      ..lineTo(0.15, -0.14)
      ..cubicTo(0.42, -0.5, 0.82, -0.92, 0.7, top + 0.3)
      ..close();
  }
  canvas.drawPath(body, _fill(coat.torso));
  canvas.save();
  canvas.clipPath(body);
  _oval(
    canvas,
    Offset(0, pose.sitting ? -0.62 : -0.98),
    pose.sitting ? 0.86 : 0.8,
    pose.sitting ? 1.0 : 1.36,
    coat.belly,
  );
  canvas.restore();
  // her tail comes round to the front when she sits
  if (pose.sitting) flukes(const Offset(0, -0.12), 0.8);
  canvas.restore();

  if (held == null) {
    if (!raised(pose.handL)) flipper(-1, pose.handL);
    if (!raised(pose.handR)) flipper(1, pose.handR);
  }
  _head(canvas, animal, pose, special: false, happy: happy);
  if (held != null) held(canvas);
  if (held != null || raised(pose.handL)) flipper(-1, pose.handL);
  if (held != null || raised(pose.handR)) flipper(1, pose.handR);
}
