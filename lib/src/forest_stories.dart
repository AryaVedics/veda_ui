// Poses that carry a little story between two friends: sharing an umbrella,
// dozing off on a shoulder, a kind hanky, the last dumpling, one blanket and a
// dance. With them, the stronger feelings and the steps of a walk.
part of 'forest_bodies.dart';

const _tear = Color(0xFF6FC3EE);
const _blush = Color(0xFFF0707F);

/// Where a foot is, [p] of the way through its own step, and how it is turned:
/// first it carries the body backwards over the ground, then it swings ahead.
(Offset, double) _stepAt(double p, bool fast) {
  p -= p.floorToDouble();
  final reach = fast ? 0.6 : 0.4, ground = fast ? 0.4 : 0.56;
  if (p < ground) {
    // the heel comes up at the end, ready to push off
    final t = p / ground, off = ((t - 0.7) / 0.3).clamp(0.0, 1.0);
    return (
      Offset(reach * (1 - 2 * t), -0.1 - 0.05 * off * off),
      (fast ? 0.8 : 0.5) * off * off - 0.2 * math.pow(1 - t, 6),
    );
  }
  final t = (p - ground) / (1 - ground), smooth = t * t * (3 - 2 * t);
  final up = math.sin(math.pi * t);
  return (
    Offset(
      reach * (2 * smooth - 1),
      -0.1 - 0.05 * (1 - smooth) - (fast ? 0.34 : 0.16) * up * (1.2 - 0.4 * t),
    ),
    (fast ? 0.8 : 0.5) * (1 - smooth) +
        (fast ? 0.5 : 0.15) * up * (1 - t) -
        0.2 * smooth,
  );
}

/// A tear, its point at [at].
void _drop(Canvas canvas, Offset at, double size, {double turn = 0}) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.rotate(turn);
  canvas.scale(size);
  canvas.drawPath(
    Path()
      ..moveTo(0, 0)
      ..cubicTo(0.75, 1.15, 0.45, 1.6, 0, 1.6)
      ..cubicTo(-0.45, 1.6, -0.75, 1.15, 0, 0),
    _fill(_tear),
  );
  canvas.drawCircle(const Offset(-0.12, 1.1), 0.14, _fill(Colors.white));
  canvas.restore();
}

/// Blushing, cross, close to tears, or crying.
void _strongFeeling(Canvas canvas, _Coat coat, bool special, ForestMood mood) {
  final eye = special ? const Offset(0.5, 0.03) : coat.eye;
  final band = coat.marks == _Marks.band;
  final brow = band ? _ink : coat.lash;
  final size = coat.lidSize > 0.3 ? 0.27 : math.min(coat.lidSize, 0.15);
  final up = band ? 0.34 : size + 0.09;
  final sides = coat.sideFace ? [1.0] : [-1.0, 1.0];

  void cheeks(double w, double h, double strength) {
    for (final s in sides) {
      final at = coat.sideFace
          ? eye + const Offset(-0.16, 0.26)
          : coat.smallFace
          ? Offset(s * (eye.dx + 0.09), eye.dy + 0.17)
          : Offset(s * (eye.dx + 0.17), eye.dy + 0.3);
      canvas.drawOval(
        coat.smallFace
            ? Rect.fromCenter(center: at, width: w * 0.55, height: h * 0.6)
            : Rect.fromCenter(center: at, width: w, height: h),
        Paint()
          ..color = _blush.withValues(alpha: strength)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.03),
      );
    }
  }

  void worried(Offset at, double inner) => canvas.drawLine(
    at + Offset(-inner * 0.12, -up + 0.02),
    at + Offset(inner * 0.09, -up - 0.08),
    _stroke(brow, 0.045),
  );

  switch (mood) {
    case ForestMood.shy:
      cheeks(0.36, 0.2, 0.75);
      for (final s in sides) {
        // one eye stays open to peek
        if (s < 0) continue;
        final at = Offset(s * eye.dx, eye.dy), w = coat.lashWidth;
        canvas.drawCircle(at, coat.lidSize, _fill(coat.lid));
        canvas.drawPath(
          Path()
            ..moveTo(at.dx - w, at.dy + 0.04)
            ..quadraticBezierTo(
              at.dx,
              at.dy + 0.04 - 0.18 * w / 0.11,
              at.dx + w,
              at.dy + 0.04,
            ),
          _stroke(coat.lash, 0.05),
        );
      }
    case ForestMood.cross:
      cheeks(0.32, 0.22, 0.36);
      for (final s in sides) {
        final at = Offset(s * eye.dx, eye.dy);
        // towards the nose, or the beak
        final inner = coat.sideFace ? 1.0 : -s;
        canvas.save();
        canvas.translate(at.dx, at.dy);
        canvas.rotate(inner * 0.3);
        canvas.save();
        canvas.clipRect(const Rect.fromLTRB(-0.5, -0.5, 0.5, -0.02));
        canvas.drawCircle(Offset.zero, coat.lidSize, _fill(coat.lid));
        canvas.restore();
        canvas.drawLine(
          Offset(-coat.lashWidth, -0.02),
          Offset(coat.lashWidth, -0.02),
          _stroke(coat.lash, 0.045),
        );
        canvas.restore();
        canvas.drawLine(
          at + Offset(-inner * 0.14, -up - 0.06),
          at + Offset(inner * 0.12, -up + 0.06),
          _stroke(brow, 0.06),
        );
      }
    case ForestMood.teary:
      for (final s in sides) {
        final at = Offset(s * eye.dx, eye.dy);
        final r = math.max(size * 1.12, 0.145);
        if (coat.lidSize > 0.3) {
          canvas.drawCircle(at, coat.lidSize, _fill(coat.lid));
        }
        canvas.drawCircle(at, r + 0.035, _fill(_ink));
        canvas.drawCircle(at, r, _fill(Colors.white));
        canvas.save();
        canvas.clipPath(
          Path()..addOval(Rect.fromCircle(center: at, radius: r)),
        );
        canvas.drawCircle(at + Offset(0, -r * 0.06), r * 0.84, _fill(_ink));
        // the water rises along the bottom
        canvas.drawPath(
          Path()
            ..moveTo(at.dx - r, at.dy + r * 0.42)
            ..quadraticBezierTo(
              at.dx - r * 0.5,
              at.dy + r * 0.66,
              at.dx,
              at.dy + r * 0.44,
            )
            ..quadraticBezierTo(
              at.dx + r * 0.5,
              at.dy + r * 0.24,
              at.dx + r,
              at.dy + r * 0.46,
            )
            ..lineTo(at.dx + r, at.dy + r)
            ..lineTo(at.dx - r, at.dy + r)
            ..close(),
          _fill(_tear),
        );
        canvas.restore();
        for (final (x, y, d) in const [
          (-0.3, -0.36, 0.28), (0.3, 0.06, 0.16), (0.1, -0.56, 0.1), //
        ]) {
          canvas.drawCircle(at + Offset(x, y) * r, d * r, _fill(Colors.white));
        }
        if (!coat.sideFace) worried(at, -s);
        if (s > 0) _drop(canvas, at + Offset(r * 0.4, r + 0.01), 0.085);
      }
    case ForestMood.crying:
      final great = coat.lidSize > 0.3;
      if (great) _happyEyes(canvas, coat, special, calm: true);
      for (final s in sides) {
        final at = Offset(s * eye.dx, eye.dy);
        // a stream down each cheek, wider as it goes
        final out = coat.sideFace ? -1.0 : s;
        canvas.drawPath(
          Path()
            ..moveTo(at.dx - 0.06, at.dy + 0.04)
            ..cubicTo(
              at.dx - 0.06 + out * 0.04,
              at.dy + 0.3,
              at.dx - 0.1 + out * 0.08,
              at.dy + 0.42,
              at.dx - 0.09 + out * 0.1,
              at.dy + 0.58,
            )
            ..arcToPoint(
              Offset(at.dx + 0.11 + out * 0.1, at.dy + 0.58),
              radius: const Radius.circular(0.1),
              clockwise: false,
            )
            ..cubicTo(
              at.dx + 0.11 + out * 0.08,
              at.dy + 0.42,
              at.dx + 0.06 + out * 0.04,
              at.dy + 0.3,
              at.dx + 0.06,
              at.dy + 0.04,
            )
            ..close(),
          _fill(_tear.withValues(alpha: 0.88)),
        );
        canvas.drawLine(
          at + Offset(out * 0.03, 0.2),
          at + Offset(out * 0.09, 0.5),
          _stroke(const Color(0xCCFFFFFF), 0.03),
        );
      }
      if (!great) _happyEyes(canvas, coat, special, calm: true);
      for (final s in sides) {
        final at = Offset(s * eye.dx, eye.dy);
        if (!coat.sideFace) worried(at, -s);
        // and some that fly off
        final out = coat.sideFace ? -1.0 : s;
        _drop(canvas, at + Offset(out * 0.5, -0.2), 0.07, turn: out * 0.9);
        _drop(canvas, at + Offset(out * 0.62, 0.06), 0.055, turn: out * 0.6);
      }
    default:
      break;
  }
}

/// Folded arms, a tapping foot and a huff of steam.
void paintForestCross(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    pose: ForestPose.cross,
  );
  final coat = _coatOf(animal);
  final head = _headAt(coat, ForestPose.cross);
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  for (final (r, w) in const [(0.16, 0.9), (0.28, 0.8)]) {
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(coat.sideFace ? 0.4 : 0.66, -0.12),
        radius: r,
      ),
      -w / 2 + (coat.sideFace ? 0 : -0.1),
      w,
      false,
      _stroke(const Color(0xB3FFFFFF), 0.045),
    );
  }
  canvas.translate(head.dx, head.dy);
  for (final s in coat.sideFace ? [-1.0] : [-1.0, 1.0]) {
    paintHuff(canvas, Offset(s * 1.12, -0.5), 1, way: s);
  }
  canvas.restore();
}

/// A little cloud of temper going off to [way].
void paintHuff(Canvas canvas, Offset at, double size, {double way = 1}) {
  for (final (x, y, r) in const [
    (0.0, 0.0, 0.08), (0.12, -0.08, 0.11), (0.27, -0.13, 0.08), //
    (0.2, 0.01, 0.07),
  ]) {
    canvas.drawCircle(
      at + Offset(x * way, y) * size,
      r * size,
      _fill(const Color(0xE6FFFFFF)),
    );
  }
}

/// Something behind the back, not quite out of sight.
void paintForestHiding(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) {
  final coat = _coatOf(animal);
  // behind the wide ones it has to stick out further
  final out = coat.sideFace
      ? Offset(coat.profile == null ? -1.0 : -0.86, -0.72)
      : Offset(
          -coat.width / 2 - (coat.back == _Back.wings ? 0.62 : 0.32),
          coat.back == _Back.wings ? -0.32 : -0.52,
        );
  void gift() => paintGift(canvas, ground + out * radius, radius * 0.94);
  if (coat.profile == null) gift();
  paintForestFriend(
    canvas,
    animal,
    ground,
    radius,
    special: special,
    pose: ForestPose.hide,
  );
  if (coat.profile != null) gift();
}

/// A present in the middle of [at], with a bow.
void paintGift(
  Canvas canvas,
  Offset at,
  double size, {
  Color color = const Color(0xFFE2574C),
}) {
  const gold = Color(0xFFF3CF6B);
  final dark = Color.lerp(color, _ink, 0.22)!;
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  canvas.rotate(-0.1);
  RRect box(double l, double t, double r, double b) => RRect.fromRectAndRadius(
    Rect.fromLTRB(l, t, r, b),
    const Radius.circular(0.04),
  );
  canvas.drawRRect(box(-0.3, -0.16, 0.3, 0.32), _fill(color));
  canvas.drawRRect(box(-0.35, -0.28, 0.35, -0.12), _fill(dark));
  canvas.drawRect(const Rect.fromLTRB(-0.06, -0.28, 0.06, 0.32), _fill(gold));
  for (final s in [-1.0, 1.0]) {
    canvas.drawPath(
      Path()
        ..moveTo(0, -0.28)
        ..cubicTo(s * 0.12, -0.56, s * 0.38, -0.5, s * 0.28, -0.36)
        ..cubicTo(s * 0.22, -0.28, s * 0.1, -0.28, 0, -0.28),
      _stroke(gold, 0.06),
    );
  }
  canvas.drawCircle(const Offset(0, -0.3), 0.06, _fill(gold));
  canvas.restore();
}

/// The same place seen by a friend who stands at [foot] and leans.
Offset _leaning(Offset at, Offset foot, double lean) {
  final d = at - foot, c = math.cos(lean), s = math.sin(lean);
  return Offset(d.dx * c + d.dy * s, d.dy * c - d.dx * s);
}

/// A paw closing round something that was drawn over the arm.
void _grip(Canvas canvas, _Coat coat, Offset at) {
  if (coat.feet == _Feet.claws || coat.feet == _Feet.fins) return;
  canvas.drawCircle(at, coat.arm * 0.5 + 0.025, _fill(coat.edge));
  canvas.drawCircle(at, coat.arm * 0.5, _fill(coat.paw));
}

/// How far ears and horns stand up over the others'.
double _ears(ForestAnimal animal) => switch (animal) {
  ForestAnimal.fox || ForestAnimal.wolf || ForestAnimal.horse => 0.42,
  ForestAnimal.onager || ForestAnimal.bison => 0.36,
  ForestAnimal.camel || ForestAnimal.lion || ForestAnimal.monal => 0.26,
  ForestAnimal.peacock || ForestAnimal.owl || ForestAnimal.llama => 0.26,
  ForestAnimal.orangutan || ForestAnimal.crane => 0.14,
  _ => 0,
};

/// The left one holds the umbrella, but mostly over the other, and gets wet.
/// With [share] 1 it stands fairly over both.
void paintForestUmbrella(
  Canvas canvas,
  ForestPair pair,
  Offset ground,
  double radius, {
  double share = 0,
  ForestMood leftMood = ForestMood.happy,
  ForestMood rightMood = ForestMood.plain,
  Color color = const Color(0xFFE2574C),
}) {
  final gap = 2.32 - 0.2 * share;
  final hand = Offset(0.02, -0.98);
  final top = Offset(
    0.5 * (1 - share),
    -3.76 - math.max(_ears(pair.right), _ears(pair.left) - 0.1),
  );
  // drawn first, so that ears and brows come in front of the handle
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  paintUmbrella(canvas, top, hand + const Offset(0, 0.3), color: color);
  canvas.restore();
  _both(
    canvas,
    pair,
    ground,
    radius,
    gap,
    // beaks point outwards, clear of the handle
    ForestPose(
      handR: hand + Offset(gap / 2, 0),
      elbowR: const Offset(0.84, -0.7),
      tailLeft: true,
      face: -1,
      mood: leftMood,
    ),
    ForestPose(
      handL: const Offset(-0.1, -0.74),
      handR: const Offset(0.1, -0.74),
      headTilt: -0.05,
      face: 1,
      mood: rightMood,
    ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  if (share < 0.5) {
    // drips from the ear, the chin and the elbow that stay outside
    for (final (x, y, size) in const [
      (-0.92, -2.3, 0.09), (-0.98, -1.5, 0.08), (-0.6, -0.8, 0.07), //
      (-0.72, -2.72, 0.07),
    ]) {
      _drop(canvas, Offset(x - gap / 2, y), size);
    }
  }
  canvas.restore();
}

/// An umbrella with its crown at [top] and the end of the handle at [grip].
void paintUmbrella(
  Canvas canvas,
  Offset top,
  Offset grip, {
  double size = 1,
  Color color = const Color(0xFFE2574C),
}) {
  final along = top - grip, turn = along.direction + math.pi / 2;
  final long = along.distance / size;
  canvas.save();
  canvas.translate(top.dx, top.dy);
  canvas.save();
  canvas.rotate(turn);
  canvas.scale(size);
  canvas.drawLine(
    const Offset(0, 0),
    Offset(0, long - 0.1),
    _stroke(const Color(0xFF7A5638), 0.075),
  );
  canvas.drawArc(
    Rect.fromCircle(center: Offset(0.12, long - 0.1), radius: 0.12),
    0,
    math.pi,
    false,
    _stroke(const Color(0xFF7A5638), 0.085),
  );
  canvas.restore();
  // the top tips only a little, so it keeps clear of a face
  canvas.rotate(turn * 0.5);
  canvas.scale(size);
  const half = 1.66, deep = 0.92, panels = 5;
  final dome = Path()..moveTo(-half, deep);
  dome.cubicTo(-half, -0.3, half, -0.3, half, deep);
  // the edge hangs in scallops
  for (var i = 0; i < panels; i++) {
    final from = half - 2 * half * i / panels;
    final to = half - 2 * half * (i + 1) / panels;
    dome.quadraticBezierTo((from + to) / 2, deep - 0.2, to, deep);
  }
  dome.close();
  canvas.drawPath(dome, _fill(color));
  canvas.save();
  canvas.clipPath(dome);
  final light = Color.lerp(color, Colors.white, 0.72)!;
  // every second panel is pale, drawn from the crown
  for (final i in [1, 3]) {
    final from = -half + 2 * half * i / panels, to = from + 2 * half / panels;
    final a = from * 1.0, b = to * 1.0;
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(a * 1.05, 0.2, a, deep + 0.1)
        ..lineTo(b, deep + 0.1)
        ..quadraticBezierTo(b * 1.05, 0.2, 0, 0)
        ..close(),
      _fill(light),
    );
  }
  canvas.restore();
  canvas.drawLine(
    const Offset(0, 0.02),
    const Offset(0, -0.14),
    _stroke(const Color(0xFF7A5638), 0.09),
  );
  canvas.restore();
}

/// Slanting rain in [area], moving down as [t] goes from 0 to 1 and round
/// again, [size] being a head unit. Nothing falls inside [dry].
void paintRain(
  Canvas canvas,
  Rect area,
  double size, {
  double t = 0,
  Rect? dry,
  Color color = const Color(0x8CBFE3F5),
}) {
  final random = math.Random(7);
  final count = (area.width * area.height / (size * size) * 3.4).round();
  canvas.save();
  canvas.clipRect(area);
  for (var i = 0; i < count; i++) {
    final x = area.left + random.nextDouble() * area.width;
    final start = random.nextDouble(), long = 0.16 + 0.12 * random.nextDouble();
    final y = area.top + ((start + t) % 1.0) * area.height;
    if (dry != null && dry.contains(Offset(x, y))) continue;
    canvas.drawLine(
      Offset(x, y),
      Offset(x - long * 0.2 * size, y + long * size),
      _stroke(color, 0.035 * size),
    );
  }
  canvas.restore();
}

/// The right one has dozed off on the left one, who keeps perfectly still.
/// [breath] from 0 to 1 lifts the sleeper a little.
void paintForestDozing(
  Canvas canvas,
  ForestPair pair,
  Offset ground,
  double radius, {
  double breath = 0,
  ForestMood leftMood = ForestMood.plain,
}) {
  final left = _coatOf(pair.left), right = _coatOf(pair.right);
  // a wide face has to stay clear of the other one's eyes
  double wide(ForestAnimal animal, bool special) => switch (animal) {
    ForestAnimal.fox => 0.3,
    ForestAnimal.horse || ForestAnimal.wolf => 0.18,
    ForestAnimal.panda => special ? 0.2 : 0.1,
    ForestAnimal.hippo || ForestAnimal.orangutan => 0.1,
    _ => 0,
  };
  final gap = right.sideFace || left.sideFace
      ? 1.9
      : 1.84 +
            wide(pair.right, pair.rightSpecial) +
            wide(pair.left, pair.leftSpecial) * 0.6;
  final big = right.goesBehind;
  _both(
    canvas,
    pair,
    ground,
    radius,
    gap,
    ForestPose(
      sitting: true,
      handL: const Offset(-0.3, -0.5),
      handR: const Offset(0.3, -0.5),
      headShift: -0.12,
      headTilt: 0.05,
      tailLeft: true,
      face: -1,
      mood: leftMood,
    ),
    ForestPose(
      sitting: true,
      handL: const Offset(-0.22, -0.46),
      handR: const Offset(0.24, -0.46),
      headShift: right.sideFace ? 0 : -0.08,
      headTilt: right.sideFace ? 0.3 : -0.34,
      headDrop: (right.back == _Back.fan ? 0.06 : 0.2) - 0.03 * breath,
      calm: true,
      face: 1,
    ),
    leftOnTop: big,
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  paintZs(
    canvas,
    Offset(gap / 2 + (right.sideFace ? 0.7 : 0.55), -2.5 - right.lift),
    1,
  );
  canvas.restore();
}

/// Three letters of sleep going up to the right.
void paintZs(Canvas canvas, Offset at, double size, {Color? color}) {
  for (final (x, y, s) in const [
    (0.0, 0.0, 0.16), (0.26, -0.3, 0.22), (0.58, -0.68, 0.3), //
  ]) {
    final o = at + Offset(x, y) * size, h = s * size;
    canvas.drawPath(
      Path()
        ..moveTo(o.dx, o.dy)
        ..lineTo(o.dx + h, o.dy)
        ..lineTo(o.dx, o.dy + h)
        ..lineTo(o.dx + h, o.dy + h),
      _stroke(color ?? const Color(0xE6FFFFFF), 0.28 * h)
        ..strokeJoin = StrokeJoin.round,
    );
  }
}

/// The right one cries, and the left one is there with a hanky.
void paintForestComforting(
  Canvas canvas,
  ForestPair pair,
  Offset ground,
  double radius, {
  ForestMood rightMood = ForestMood.crying,
}) {
  final left = _coatOf(pair.left), right = _coatOf(pair.right);
  final gap = 2.2 + (left.sideFace ? 0.5 : 0) + (right.goesBehind ? 0.2 : 0);
  // just under the near cheek
  final to = Offset(gap - (left.sideFace ? 1.2 : 0.88), -1.06);
  _both(
    canvas,
    pair,
    ground,
    radius,
    gap,
    ForestPose(
      sitting: true,
      handL: const Offset(-0.34, -0.48),
      handR: to,
      elbowR: Offset(to.dx * 0.6, -0.66),
      headTilt: 0.12,
      tailLeft: true,
      face: 1,
      mood: left.sideFace ? ForestMood.plain : ForestMood.sad,
    ),
    ForestPose(
      sitting: true,
      handL: const Offset(-0.2, -0.44),
      handR: const Offset(0.24, -0.44),
      headTilt: right.sideFace ? 0.06 : 0.1,
      face: 1,
      mood: rightMood,
    ),
    leftOnTop: true,
  );
  canvas.save();
  canvas.translate(ground.dx - gap / 2 * radius, ground.dy);
  canvas.scale(radius);
  paintHanky(canvas, to + const Offset(0.04, 0.02), 1);
  _grip(canvas, left, to);
  canvas.restore();
}

/// A soft handkerchief hanging from [at].
void paintHanky(
  Canvas canvas,
  Offset at,
  double size, {
  Color color = const Color(0xFFFFFFFF),
}) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  final cloth = Path()
    ..moveTo(-0.06, -0.04)
    ..quadraticBezierTo(-0.26, 0.16, -0.24, 0.46)
    ..quadraticBezierTo(-0.12, 0.38, -0.02, 0.52)
    ..quadraticBezierTo(0.08, 0.38, 0.22, 0.44)
    ..quadraticBezierTo(0.24, 0.14, 0.06, -0.04)
    ..close();
  canvas.drawPath(cloth, _stroke(const Color(0xFFB9CBD8), 0.05));
  canvas.drawPath(cloth, _fill(color));
  canvas.drawPath(
    Path()
      ..moveTo(-0.17, 0.34)
      ..quadraticBezierTo(-0.08, 0.28, -0.01, 0.4)
      ..quadraticBezierTo(0.07, 0.28, 0.16, 0.33),
    _stroke(const Color(0xFFF2849E), 0.03),
  );
  canvas.restore();
}

/// One dumpling left, and each wants the other to have it. [push] slides the
/// plate from the left one (-1) to the right one (1).
void paintForestSharing(
  Canvas canvas,
  ForestPair pair,
  Offset ground,
  double radius, {
  double push = 0,
  ForestMood leftMood = ForestMood.happy,
  ForestMood rightMood = ForestMood.happy,
}) {
  final left = _coatOf(pair.left), right = _coatOf(pair.right);
  final gap = 2.76 + _room(pair) * 0.5;
  final at = Offset(push * 0.2, -0.46);
  final l = at + const Offset(-0.42, -0.02), r = at + const Offset(0.42, -0.02);
  _both(
    canvas,
    pair,
    ground,
    radius,
    gap,
    ForestPose(
      sitting: true,
      handL: left.profile != null
          ? l + Offset(gap / 2, 0)
          : const Offset(-0.34, -0.48),
      handR: l + Offset(gap / 2, 0),
      headTilt: 0.05,
      tailLeft: true,
      face: 1,
      mood: leftMood,
    ),
    ForestPose(
      sitting: true,
      handR: right.profile != null
          ? r - Offset(gap / 2, 0)
          : const Offset(0.34, -0.48),
      handL: r - Offset(gap / 2, 0),
      headTilt: -0.05,
      face: -1,
      mood: rightMood,
    ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  // a low round table
  const wood = Color(0xFFB98350), dark = Color(0xFF8F6038);
  for (final x in [-0.42, 0.42]) {
    canvas.drawLine(Offset(x, -0.24), Offset(x, 0.06), _stroke(dark, 0.12));
  }
  _oval(canvas, const Offset(0, -0.27), 1.34, 0.32, dark);
  _oval(canvas, const Offset(0, -0.32), 1.34, 0.3, wood);
  canvas.translate(at.dx, at.dy);
  _oval(canvas, const Offset(0, 0.11), 0.8, 0.22, const Color(0xFFB9CBD8));
  _oval(canvas, const Offset(0, 0.08), 0.8, 0.21, const Color(0xFFFFFFFF));
  _oval(canvas, const Offset(0, 0.08), 0.58, 0.13, const Color(0xFFDCE8EF));
  paintDumpling(canvas, const Offset(0, 0.08), 1);
  canvas.translate(-at.dx, -at.dy);
  _grip(canvas, left, l);
  _grip(canvas, right, r);
  canvas.restore();
}

/// A steamed momo, pleated at the top, sitting at [at].
void paintDumpling(Canvas canvas, Offset at, double size) {
  const dough = Color(0xFFFFF1D8), fold = Color(0xFFD9B98A);
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  for (final x in [-0.09, 0.09]) {
    canvas.drawPath(
      Path()
        ..moveTo(x, -0.46)
        ..cubicTo(x - 0.08, -0.56, x + 0.08, -0.62, x, -0.74),
      _stroke(const Color(0x99FFFFFF), 0.04),
    );
  }
  final shape = Path()
    ..moveTo(-0.27, -0.04)
    ..cubicTo(-0.29, -0.24, -0.12, -0.3, -0.05, -0.38)
    ..quadraticBezierTo(0, -0.42, 0.05, -0.38)
    ..cubicTo(0.12, -0.3, 0.29, -0.24, 0.27, -0.04)
    ..quadraticBezierTo(0, 0.06, -0.27, -0.04)
    ..close();
  canvas.drawPath(shape, _stroke(fold, 0.045));
  canvas.drawPath(shape, _fill(dough));
  for (final x in [-0.15, -0.05, 0.05, 0.15]) {
    canvas.drawPath(
      Path()
        ..moveTo(x * 0.3, -0.36)
        ..quadraticBezierTo(x * 0.7, -0.26, x, -0.15),
      _stroke(fold, 0.028),
    );
  }
  canvas.restore();
}

/// One blanket for two. [pull] goes from -1, all on the left, to 1, all on the
/// right; whoever has the worse of it shows a cold foot.
void paintForestBlanket(
  Canvas canvas,
  ForestPair pair,
  Offset ground,
  double radius, {
  double pull = 0.8,
  ForestMood? leftMood,
  ForestMood? rightMood,
  Color color = const Color(0xFF5B7FB8),
}) {
  final left = _coatOf(pair.left), right = _coatOf(pair.right);
  const gap = 1.96;
  final cosyLeft = pull <= 0.2, cosyRight = pull >= -0.2;
  // the edges on the ground, and where each has hold of the top
  final lo = -1.96 + math.max(pull, 0) * 0.86;
  final hi = 1.96 + math.min(pull, 0) * 0.86;
  final gl = Offset(-gap / 2 - 0.34 + math.max(pull, 0) * 0.34, -0.66);
  final gr = Offset(gap / 2 + 0.34 + math.min(pull, 0) * 0.34, -0.66);
  ForestPose pose(bool isLeft) {
    final s = isLeft ? -1.0 : 1.0, cosy = isLeft ? cosyLeft : cosyRight;
    final mood = isLeft ? leftMood : rightMood;
    // both paws on it
    final hold = (isLeft ? gl : gr) - Offset(s * gap / 2, 0);
    return ForestPose(
      sitting: true,
      handL: isLeft ? hold : hold - const Offset(0.3, 0),
      handR: isLeft ? hold + const Offset(0.3, 0) : hold,
      tailLeft: isLeft,
      face: s,
      headTilt: cosy ? s * 0.04 : -s * 0.06,
      calm: cosy && mood == null,
      mood: mood ?? (cosy ? ForestMood.plain : ForestMood.cross),
    );
  }

  _both(canvas, pair, ground, radius, gap, pose(true), pose(false));
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  final cloth = Path()
    ..moveTo(gl.dx, gl.dy)
    ..quadraticBezierTo(lo + 0.02, -0.56, lo, -0.02)
    ..quadraticBezierTo((lo + hi) / 2, 0.16, hi, -0.02)
    ..quadraticBezierTo(hi - 0.02, -0.56, gr.dx, gr.dy)
    ..quadraticBezierTo(0, -0.58, gl.dx, gl.dy)
    ..close();
  canvas.drawPath(cloth, _stroke(Color.lerp(color, _ink, 0.35)!, 0.06));
  canvas.drawPath(cloth, _fill(color));
  canvas.save();
  canvas.clipPath(cloth);
  // little gold stars, and a pale hem along the ground
  for (var row = 0; row < 3; row++) {
    for (var i = -5; i <= 5; i++) {
      final at = Offset(
        i * 0.42 + (row.isOdd ? 0.21 : 0) + pull * 0.24,
        -0.74 + row * 0.25,
      );
      final star = Path();
      for (var k = 0; k < 8; k++) {
        final a = k * math.pi / 4, r = k.isEven ? 0.075 : 0.028;
        final p = at + Offset(math.sin(a), -math.cos(a)) * r;
        k == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(star..close(), _fill(const Color(0xFFF3CF6B)));
    }
  }
  canvas.drawPath(
    Path()
      ..moveTo(lo, -0.02)
      ..quadraticBezierTo((lo + hi) / 2, 0.16, hi, -0.02),
    _stroke(Color.lerp(color, Colors.white, 0.6)!, 0.14),
  );
  // the creases of a good tug
  for (final (at, s) in [(gl, 1.0), (gr, -1.0)]) {
    for (final (x, y) in const [(0.44, 0.16), (0.32, 0.34)]) {
      canvas.drawLine(
        at + Offset(s * x * 0.4, y * 0.5),
        at + Offset(s * x, y),
        _stroke(Color.lerp(color, _ink, 0.22)!, 0.035),
      );
    }
  }
  canvas.restore();
  // faces and paws come out over the hem; a long neck is clear of it already
  for (final (animal, coat, special, isLeft) in [
    (pair.right, right, pair.rightSpecial, false),
    (pair.left, left, pair.leftSpecial, true),
  ]) {
    if (coat.profile != null || coat.back == _Back.fan) continue;
    canvas.save();
    canvas.translate((isLeft ? -1 : 1) * gap / 2, 0);
    _head(canvas, animal, pose(isLeft), special: special, happy: false);
    canvas.restore();
  }
  for (final x in [0.0, 0.3]) {
    _grip(canvas, left, gl + Offset(x, 0.03));
    _grip(canvas, right, gr + Offset(-x, 0.03));
  }
  canvas.restore();
}

/// Round and round, hand in hand, each leaning out. [sway] goes from -1 to 1
/// and back as they turn.
void paintForestTwirl(
  Canvas canvas,
  ForestPair pair,
  Offset ground,
  double radius, {
  double sway = 0.4,
}) {
  final gap = 2.02 + _room(pair) * 0.4;
  final lean = 0.13;
  final l = Offset(-gap / 2, 0), r = Offset(gap / 2, 0);
  final hold = Offset(0, -1.1 - 0.04 * sway);
  final liftL = 0.16 * math.max(0, -sway), liftR = 0.16 * math.max(0, sway);
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  // the ground turns under them
  for (final (w, a) in const [(3.7, 0.2), (4.3, 0.5)]) {
    for (final from in [a, math.pi - a - 0.8]) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset.zero, width: w, height: w * 0.17),
        from,
        0.8,
        false,
        _stroke(const Color(0x80FFFFFF), 0.045),
      );
    }
  }
  canvas.restore();
  _both(
    canvas,
    pair,
    ground,
    radius,
    gap,
    ForestPose(
      handL: Offset(-1.06, -1.3 - 0.16 * sway),
      handR: _leaning(hold, l, -lean),
      footL: Offset(-0.46, -0.16 - liftL),
      footR: const Offset(0.2, -0.1),
      lean: -lean,
      headTilt: lean + 0.06 * sway,
      tailLeft: true,
      face: 1,
      mood: ForestMood.happy,
    ),
    ForestPose(
      handR: Offset(1.06, -1.3 + 0.16 * sway),
      handL: _leaning(hold, r, lean),
      footR: Offset(0.46, -0.16 - liftR),
      footL: const Offset(-0.2, -0.1),
      lean: lean,
      headTilt: -lean + 0.06 * sway,
      face: -1,
      mood: ForestMood.happy,
    ),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  final up = math.max(_ears(pair.left), _ears(pair.right)) * 0.8;
  paintNote(canvas, Offset(-0.22, -3.1 - up - 0.06 * sway), 1);
  paintNote(canvas, Offset(0.2, -3.5 - up + 0.06 * sway), 0.8, two: true);
  canvas.restore();
}

/// A music note, or [two] with a beam, the lowest head at [at].
void paintNote(
  Canvas canvas,
  Offset at,
  double size, {
  bool two = false,
  Color color = const Color(0xFFF3CF6B),
}) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  canvas.rotate(0.12);
  final line = _stroke(color, 0.05);
  void head(double x) {
    canvas.save();
    canvas.translate(x, 0);
    canvas.rotate(-0.35);
    _oval(canvas, Offset.zero, 0.2, 0.15, color);
    canvas.restore();
    canvas.drawLine(Offset(x + 0.08, -0.03), Offset(x + 0.08, -0.42), line);
  }

  head(0);
  if (two) {
    head(0.3);
    canvas.drawLine(
      const Offset(0.08, -0.42),
      const Offset(0.38, -0.42),
      _stroke(color, 0.1),
    );
  } else {
    canvas.drawPath(
      Path()
        ..moveTo(0.08, -0.42)
        ..quadraticBezierTo(0.12, -0.28, 0.24, -0.2),
      line,
    );
  }
  canvas.restore();
}
