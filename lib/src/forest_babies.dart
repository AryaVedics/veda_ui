// The Vedafolk when they were little: the same faces with great shining eyes,
// on small round bodies. Lions have no mane yet, bison are cinnamon, and some
// chicks still wear their down. A baby takes any pose a grown friend can.
part of 'forest_bodies.dart';

/// How big a baby is next to a grown-up.
const _babySize = 0.52;

// set only while a baby is being painted
bool _small = false;

T _asBaby<T>(T Function() draw) {
  _small = true;
  try {
    return draw();
  } finally {
    _small = false;
  }
}

_Coat _coatOf(ForestAnimal animal) => _suited(animal, _furOf(animal));

/// The coat they were born with, whatever they have on.
_Coat _furOf(ForestAnimal animal) {
  if (_front) {
    // not kept with the others, which are filed by friend and seen side-on
    final coat = _frontCoats[animal]!;
    if (_small) return _babyCoat(animal, coat);
    return _parent == null ? coat : _makeParentCoat(animal, coat);
  }
  final coat = _coats[animal]!;
  if (_small) return _babyCoats[animal] ??= _babyCoat(animal, coat);
  return _parent == null ? coat : _parentCoat(animal, coat);
}

final _babyCoats = <ForestAnimal, _Coat>{};

_Coat _babyCoat(ForestAnimal animal, _Coat c) {
  // the head keeps nearly its full size while the rest is half as big
  final grow = c.profile != null
      ? 1.3
      : animal == ForestAnimal.dolphin
      ? 1.0
      : animal == ForestAnimal.owl
      ? 1.3
      : 1.42;
  final young = animal == ForestAnimal.lion || animal == ForestAnimal.bison;
  final lift = young ? 0.0 : c.lift;
  final p = c.profile;
  final (torso, belly, limb, edge, paw, fluff, back) = switch (animal) {
    // down instead of feathers
    ForestAnimal.penguin => (
      const Color(0xFFB4BAC6),
      const Color(0xFFD9DDE4),
      const Color(0xFFA3AAB8),
      const Color(0xFF858D9D),
      const Color(0xFFA3AAB8),
      const Color(0xFFC6CBD5),
      c.back,
    ),
    ForestAnimal.falcon => (
      const Color(0xFFF3F1EC),
      const Color(0xFFFFFFFF),
      const Color(0xFFEDEBE6),
      const Color(0xFFC4C7CD),
      const Color(0xFFDCDDE0),
      const Color(0xFFFFFFFF),
      c.back,
    ),
    ForestAnimal.crane => (
      const Color(0xFFE3B277),
      const Color(0xFFF3D3A6),
      const Color(0xFFDDA768),
      const Color(0xFFB27F47),
      const Color(0xFFC48F55),
      null,
      c.back,
    ),
    ForestAnimal.bison => (
      const Color(0xFFD59A60),
      const Color(0xFFEBC18E),
      const Color(0xFFC98A52),
      const Color(0xFFA56B3A),
      const Color(0xFF6B4A33),
      null,
      _Back.none,
    ),
    // his train comes later
    ForestAnimal.peacock => (
      c.torso,
      c.belly,
      c.limb,
      c.edge,
      c.paw,
      c.fluff,
      _Back.none,
    ),
    _ => (c.torso, c.belly, c.limb, c.edge, c.paw, c.fluff, c.back),
  };
  final chin = 0.68 + lift, face = youngFaceHeight(animal);
  return _Coat(
    torso: torso,
    belly: belly,
    limb: limb,
    edge: edge,
    paw: paw,
    pad: animal == ForestAnimal.stork ? const Color(0xFF8A8590) : c.pad,
    eye: Offset(c.eye.dx, 0.9 * (1 - face) + c.eye.dy * face),
    lid: switch (animal) {
      ForestAnimal.crane => const Color(0xFFE3B277),
      ForestAnimal.bison => const Color(0xFFE0B07A),
      _ => c.lid,
    },
    lidSize: animal == ForestAnimal.owl ? c.lidSize : c.lidSize * 1.45,
    lash: c.lash,
    lashWidth: c.lashWidth * 1.15,
    width: c.width * 1.02,
    arm: c.arm * 1.08,
    leg: c.leg * 1.05,
    lift: lift + (p != null ? -0.12 : chin * (grow - 1) * c.headScale - 0.04),
    nails: c.nails,
    socks: c.socks,
    plainSoles: c.plainSoles,
    goesBehind: c.goesBehind,
    marks: animal == ForestAnimal.bison ? _Marks.none : c.marks,
    tail: c.tail,
    tip: animal == ForestAnimal.crane ? const Color(0xFFC48F55) : c.tip,
    feet: c.feet,
    back: back,
    fluff: fluff,
    floats: c.floats,
    flippers: c.flippers,
    shines: c.shines,
    headScale: c.headScale * grow,
    profile: p == null
        ? null
        : _Profile(
            // a round ball of down on short legs, with not much neck yet
            neck: p.neck * grow,
            body: p.body + const Offset(0.06, -0.06),
            size: Size(p.size.width * 1.1, p.size.height * 1.3),
            tilt: p.tilt,
            drop: p.drop,
            leg: p.leg * 1.3,
          ),
  );
}

/// How a baby gets about, sits up, and asks to be carried.
abstract final class BabyPose {
  /// On hands and knees; a chick patters along instead.
  static const crawl = ForestPose(floor: ForestFloor.cow);

  /// "Up, please!"
  static const up = ForestPose(
    sitting: true,
    handL: Offset(-1.24, -1.46),
    handR: Offset(1.24, -1.46),
    elbowL: Offset(-1.16, -0.84),
    elbowR: Offset(1.16, -0.84),
    mood: ForestMood.happy,
  );

  /// The first steps, all wobble.
  static const steps = ForestPose(
    handL: Offset(-1.08, -1.02),
    handR: Offset(1.08, -0.86),
    footL: Offset(-0.4, -0.1),
    footR: Offset(0.44, -0.3),
    lean: 0.1,
    headTilt: -0.12,
  );
}

/// Sitting up with a rattle to shake.
void paintForestBabyRattle(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  const hand = Offset(1.04, -1.06);
  final side = _coats[animal]!.sideFace;
  final pose = ForestPose(
    sitting: true,
    handL: side ? const Offset(0.66, -0.7) : const Offset(-0.3, -0.5),
    handR: side ? const Offset(0.66, -0.66) : hand,
    face: side ? 1 : null,
    mood: ForestMood.happy,
  );
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    baby: true,
    pose: pose,
  );
  final at = side
      ? (animal == ForestAnimal.dolphin
            ? const Offset(0.6, -0.66)
            : const Offset(0.86, -0.62))
      : hand;
  paintRattle(
    canvas,
    ground + at * radius * _babySize,
    radius * _babySize,
    turn: 0.45,
  );
}

/// A rattle held at [at], a baby's hand round its handle. [ringing] draws the
/// sound, from 0 to 1.
void paintRattle(
  Canvas canvas,
  Offset at,
  double size, {
  double turn = 0,
  double ringing = 1,
}) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  canvas.rotate(turn);
  const wood = Color(0xFFE8C48A);
  canvas.drawLine(
    const Offset(0, 0.2),
    const Offset(0, -0.3),
    _stroke(wood, 0.09),
  );
  canvas.drawCircle(const Offset(0, 0.24), 0.1, _stroke(wood, 0.06));
  _oval(canvas, const Offset(0, -0.46), 0.52, 0.46, const Color(0xFFE56F6F));
  _oval(canvas, const Offset(0, -0.46), 0.52, 0.13, const Color(0xFFFFE3A6));
  for (final x in [-0.15, 0.0, 0.15]) {
    canvas.drawCircle(Offset(x, -0.46), 0.03, _fill(const Color(0xFFE56F6F)));
  }
  if (ringing <= 0) return canvas.restore();
  for (final (a, d) in [(-1.0, 0.44), (-0.3, 0.48), (0.4, 0.44)]) {
    final way = Offset(math.sin(a), -math.cos(a));
    canvas.drawLine(
      const Offset(0, -0.46) + way * d,
      const Offset(0, -0.46) + way * (d + 0.12),
      _stroke(const Color(0xFFFFE3A6).withValues(alpha: ringing), 0.045),
    );
  }
  canvas.restore();
}

/// Fast asleep in a hanging cradle of cloth, only the face showing.
void paintForestCradle(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  double swing = 0,
  Color color = const Color(0xFFE59A6B),
}) {
  final coat = _coats[animal]!;
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  canvas.drawOval(
    Rect.fromCenter(center: Offset.zero, width: 1.9, height: 0.2),
    Paint()
      ..color = const Color(0x33000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.06),
  );
  // it hangs from a point above and swings about it
  const top = Offset(0, -3.1);
  canvas.translate(top.dx, top.dy);
  canvas.rotate(swing);
  canvas.translate(-top.dx, -top.dy);
  final dark = Color.lerp(color, _ink, 0.28)!;
  for (final s in [-1.0, 1.0]) {
    canvas.drawPath(
      Path()
        ..moveTo(0, top.dy)
        ..quadraticBezierTo(s * 0.5, -1.9, s * 1.16, -0.98)
        ..lineTo(s * 0.86, -0.9)
        ..quadraticBezierTo(s * 0.3, -1.9, 0, top.dy)
        ..close(),
      _fill(s < 0 ? color : dark),
    );
  }
  canvas.drawCircle(top, 0.09, _fill(const Color(0xFFE8C36A)));
  // the inside of the cloth, a pillow, and the sleeper
  _oval(canvas, const Offset(0, -0.86), 2.2, 0.5, dark);
  _oval(canvas, const Offset(-0.05, -0.9), 1.5, 0.56, const Color(0xFFFFF4E2));
  final long = coat.profile != null;
  _asBaby(() {
    final c = _coatOf(animal);
    canvas.save();
    // nothing shows below the cloth
    canvas.clipRect(const Rect.fromLTRB(-3, -5, 3, -0.4));
    canvas.translate(long ? -0.16 : -0.05, long ? -0.72 : -1.16);
    canvas.scale(long ? 0.56 : 0.52);
    _head(
      canvas,
      animal,
      ForestPose(
        face: 1,
        headTilt: long ? 0.3 : -0.16,
        headDrop: -ForestPose.stand.headY + c.lift - (long ? 0.3 : 0),
        calm: true,
      ),
      special: special,
      happy: false,
    );
    canvas.restore();
  });
  // the cloth in front
  final cloth = Path()
    ..moveTo(-1.18, -0.98)
    ..quadraticBezierTo(0, -0.36, 1.18, -0.98)
    ..cubicTo(1.04, -0.3, 0.6, -0.12, 0, -0.12)
    ..cubicTo(-0.6, -0.12, -1.04, -0.3, -1.18, -0.98)
    ..close();
  canvas.drawPath(cloth, _fill(color));
  canvas.save();
  canvas.clipPath(cloth);
  for (final (dy, c) in const [
    (0.0, Color(0xFFFFE3A6)),
    (0.2, Color(0xFF3FA79B)),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(-1.18, -0.86 + dy)
        ..quadraticBezierTo(0, -0.24 + dy, 1.18, -0.86 + dy),
      _stroke(c, 0.055),
    );
  }
  canvas.restore();
  canvas.restore();
}

/// A grown friend walking hand in hand with a little one.
void paintForestWithBaby(
  Canvas canvas,
  ForestAnimal grown,
  ForestAnimal little,
  Offset ground,
  double radius, {
  bool grownSpecial = false,
  bool littleSpecial = false,
}) {
  final side = _coats[grown]!.sideFace, small = _coats[little]!.sideFace;
  final at = Offset(side || small ? 0.95 : 0.84, 0);
  // the two hands meet between them
  const meet = Offset(0.2, -0.56);
  paintForestFriend(
    canvas,
    grown,
    ground - const Offset(0.72, 0) * radius,
    radius,
    special: grownSpecial,
    pose: ForestPose(
      tailLeft: true,
      face: 1,
      headTilt: 0.08,
      handR: side ? const Offset(0.66, -0.66) : meet + const Offset(0.72, 0),
      footL: const Offset(-0.34, -0.18),
    ),
  );
  // (a chick keeps its wings to itself, and simply stays close)
  paintForestFriend(
    canvas,
    little,
    ground + at * radius,
    radius,
    special: littleSpecial,
    baby: true,
    pose: ForestPose(
      face: -1,
      headTilt: -0.12,
      handL: small ? const Offset(-0.66, -0.66) : (meet - at) / _babySize,
      footR: const Offset(0.36, -0.24),
      mood: ForestMood.happy,
    ),
  );
}
