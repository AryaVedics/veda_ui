part of 'forest_bodies.dart';

// Danphe's own plumage. The Himalayan monal shines like polished metal, so his
// wings, tail and legs are shaded to match his head, where the white birds
// have plain feathers. Sizes are in head units, as in forest_bodies.dart.

const _indigo = Color(0xFF2E2F86), _violet = Color(0xFF6A55D6);
const _azure = Color(0xFF3F7FE0), _sea = Color(0xFF2FB3A6);
const _mint = Color(0xFF7BE3B4), _night = Color(0xFF232764);
const _horn = Color(0xFF4A3B32);

Paint _sheen(Rect rect, List<Color> colors, {bool down = false}) =>
    Paint()
      ..shader = LinearGradient(
        begin: down ? Alignment.topCenter : Alignment.centerLeft,
        end: down ? Alignment.bottomCenter : Alignment.centerRight,
        colors: colors,
      ).createShader(rect);

/// One feather lying along x, broad beyond the middle and rounded to a point.
void _plume(
  Canvas canvas,
  double length,
  double width,
  List<Color> colors, {
  double shaft = 0.35,
}) {
  final half = width / 2;
  final shape = Path()
    ..moveTo(-0.04, -half * 0.45)
    ..cubicTo(
      length * 0.4,
      -half * 1.15,
      length * 0.86,
      -half * 1.2,
      length,
      half * 0.16,
    )
    ..cubicTo(
      length * 0.88,
      half * 1.05,
      length * 0.4,
      half * 1.05,
      -0.04,
      half * 0.45,
    )
    ..close();
  canvas.drawPath(shape, _sheen(Rect.fromLTRB(0, -half, length, half), colors));
  canvas.drawPath(shape, _stroke(_night.withValues(alpha: 0.75), 0.014));
  if (shaft > 0) {
    canvas.drawPath(
      Path()
        ..moveTo(length * 0.12, 0)
        ..quadraticBezierTo(length * 0.6, -half * 0.12, length * 0.93, 0),
      _stroke(Colors.white.withValues(alpha: shaft), 0.01),
    );
  }
}

/// His wing: long flight feathers that run from indigo to sea green, two rows
/// of coverts over them, and a smooth arm that comes out of the violet of his
/// back. It opens and folds just as the other wings do.
void _shiningWing(
  Canvas canvas,
  Offset from,
  Offset bend,
  Offset to, {
  bool joined = false,
  bool spread = false,
}) {
  final m =
      (Path()
            ..moveTo(from.dx, from.dy)
            ..quadraticBezierTo(bend.dx, bend.dy, to.dx, to.dy))
          .computeMetrics()
          .first;
  Offset at(double t) => m.getTangentForOffset(m.length * t)!.position;
  final along = (to - from).direction;
  final under = to.dx < from.dx ? -1.0 : 1.0;
  final t = spread ? 1.0 : ((from.dy - to.dy + 0.45) / 0.8).clamp(0.0, 1.0);
  final open = t * t * (3 - 2 * t);

  void row(
    int count,
    double length,
    double width,
    List<Color> Function(double s) colors, {
    double first = 0.04,
    double last = 0.98,
    double shaft = 0.35,
  }) {
    for (var i = count - 1; i >= 0; i--) {
      final s = i / (count - 1);
      final inner = 0.62 + 0.8 * open, outer = -0.12 * open;
      // short by the body, longest a little before the tip
      final reach =
          length *
          (0.72 + 0.28 * open) *
          (0.72 + 0.34 * math.sin(math.pi * (0.1 + 0.62 * s)));
      canvas.save();
      final root = at(first + (last - first) * s);
      canvas.translate(root.dx, root.dy);
      canvas.rotate(along + under * (inner + (outer - inner) * s));
      canvas.scale(1, under); // the broad side always trails
      _plume(canvas, reach, width, colors(s), shaft: shaft);
      canvas.restore();
    }
  }

  row(10, 0.64, 0.17, (s) => const [_indigo, _azure, _sea, _mint]);
  row(
    9,
    0.42,
    0.155,
    (s) => [
      _indigo,
      Color.lerp(_violet, _azure, s)!,
      Color.lerp(_azure, _sea, 0.35)!,
    ],
    shaft: 0.25,
  );
  row(
    9,
    0.24,
    0.13,
    (s) => [
      Color.lerp(_violet, _azure, s)!,
      Color.lerp(const Color(0xFF8C78F0), const Color(0xFF63A6F5), s)!,
    ],
    first: 0.08,
    last: 0.94,
    shaft: 0,
  );

  // the arm, tapering to the wrist: it melts into the back at the shoulder,
  // and small round feathers lie along it like tiles
  const steps = 48;
  double thick(double t) => 0.1 - 0.058 * t;
  Color tone(double t) => t < 0.5
      ? Color.lerp(const Color(0xFF7562DE), _azure, t * 2)!
      : Color.lerp(_azure, _sea, (t - 0.5) * 1.3)!;
  for (var i = 0; i <= steps; i++) {
    final t = i / steps, edge = ((t - 0.12) / 0.3).clamp(0.0, 1.0);
    if (edge > 0) {
      canvas.drawCircle(at(t), thick(t) + 0.013 * edge, _fill(_night));
    }
  }
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    canvas.drawCircle(at(t), thick(t), _fill(tone(t)));
  }
  const tiles = 13;
  for (var i = tiles - 1; i >= 0; i--) {
    final t = 0.05 + 0.9 * i / (tiles - 1), w = thick(t);
    final p = m.getTangentForOffset(m.length * t)!;
    canvas.save();
    canvas.translate(p.position.dx, p.position.dy);
    canvas.rotate(p.angle * -1);
    for (final side in [under * 0.42, under * -0.38]) {
      final c = Offset(side > 0 == under > 0 ? 0.0 : 0.03, side * w);
      final tile = Rect.fromCenter(
        center: c,
        width: w * 1.25,
        height: w * 0.95,
      );
      final light = side > 0 == under > 0 ? 0.1 : 0.3;
      canvas.drawOval(
        tile,
        _fill(
          Color.lerp(tone(t), Colors.white, light)!.withValues(alpha: 0.55),
        ),
      );
      canvas.drawArc(
        tile,
        -math.pi / 2,
        math.pi,
        false,
        _stroke(_night.withValues(alpha: 0.4), 0.009),
      );
    }
    canvas.restore();
  }
}

/// The bare part of his leg: scaled in front, darker behind.
void _shank(Canvas canvas, Path path, double width) {
  for (final (c, w) in [
    (const Color(0xFF8F7850), width * 0.66 + 0.028),
    (const Color(0xFFCDB88E), width * 0.66),
  ]) {
    canvas.drawPath(path, _stroke(c, w)..strokeJoin = StrokeJoin.round);
  }
  final m = path.computeMetrics().first;
  for (var d = 0.05; d < m.length - 0.02; d += 0.042) {
    final p = m.getTangentForOffset(d)!;
    final side = Offset(-p.vector.dy, p.vector.dx) * width * 0.22;
    canvas.drawLine(
      p.position - side,
      p.position + side,
      _stroke(const Color(0x998F7850), 0.011),
    );
  }
}

/// The feathered thigh, from the [hip] towards the [foot].
void _thigh(Canvas canvas, Offset hip, Offset foot, {bool far = false}) {
  canvas.save();
  canvas.translate(hip.dx, hip.dy);
  canvas.rotate((foot - hip).direction);
  final reach = math.min(0.29, (foot - hip).distance * 0.74);
  final dark = far ? 0.35 : 0.0;
  Color shade(Color c) => Color.lerp(c, _night, dark)!;
  for (final (x, turn, w) in const [
    (-0.02, 0.34, 0.15),
    (-0.02, -0.34, 0.15),
    (0.0, 0.0, 0.17),
  ]) {
    canvas.save();
    canvas.rotate(turn);
    canvas.translate(x, 0);
    _plume(canvas, reach, w, [
      shade(_violet),
      shade(const Color(0xFF4A3FA8)),
      shade(_azure),
    ], shaft: 0);
    canvas.restore();
  }
  canvas.restore();
}

/// Both legs as he stands, the far one tucked up when [lifted].
void _shiningLegs(
  Canvas canvas,
  Offset middle,
  double bottom,
  double width,
  bool lifted,
) {
  for (final (x, far) in const [(0.25, true), (-0.13, false)]) {
    final hip = Offset(middle.dx + x, bottom);
    final up = far && lifted;
    final joint =
        hip + (up ? const Offset(0.24, 0.2) : const Offset(-0.03, 0.2));
    final foot = up
        ? hip + const Offset(0.1, 0.32)
        : Offset(hip.dx + 0.03, far ? -0.11 : -0.09);
    _shank(
      canvas,
      Path()
        ..moveTo(hip.dx, hip.dy)
        ..lineTo(joint.dx, joint.dy)
        ..lineTo(foot.dx, foot.dy),
      width,
    );
    _talons(canvas, foot, ahead: 1);
    _thigh(canvas, hip, joint + (joint - hip) * 0.6, far: far);
  }
}

/// Three toes in front and a small one behind, each with its claw. [ahead] is
/// 0 from the front, or 1 seen from the side, facing right.
void _talons(Canvas canvas, Offset at, {double ahead = 0}) {
  final toes = ahead == 0
      ? const [
          (Offset(-0.18, 0.06), 0.046),
          (Offset(0.18, 0.06), 0.046),
          (Offset(0, 0.1), 0.05),
        ]
      : const [
          (Offset(-0.13, 0.06), 0.036),
          (Offset(0.22, 0.015), 0.044),
          (Offset(0.19, 0.075), 0.046),
          (Offset(0.07, 0.115), 0.046),
        ];
  final knuckle = at + const Offset(0, 0.015);
  Path toe(Offset tip) => Path()
    ..moveTo(knuckle.dx, knuckle.dy)
    ..quadraticBezierTo(
      at.dx + tip.dx * 0.55,
      at.dy + tip.dy * 0.35,
      at.dx + tip.dx,
      at.dy + tip.dy - 0.012,
    );
  for (final (tip, width) in toes) {
    final end = at + tip, way = tip.dx == 0 ? 0.0 : tip.dx.sign;
    // the claw curves down out of the toe
    canvas.drawPath(
      Path()
        ..moveTo(end.dx, end.dy - 0.03)
        ..quadraticBezierTo(
          end.dx + way * 0.09,
          end.dy - 0.035,
          end.dx + way * 0.095,
          end.dy + (way == 0 ? 0.07 : 0.035),
        )
        ..quadraticBezierTo(
          end.dx + way * 0.05,
          end.dy + 0.006,
          end.dx - way * 0.01,
          end.dy + 0.012,
        )
        ..close(),
      _fill(_horn),
    );
    canvas.drawPath(toe(tip), _stroke(const Color(0xFF8F7850), width + 0.022));
  }
  for (final (tip, width) in toes) {
    canvas.drawPath(toe(tip), _stroke(const Color(0xFFCDB88E), width));
  }
}

/// His body and rust-coloured tail, in a frame already turned to the body.
void _shiningBody(Canvas canvas, Size size) {
  for (final turn in [0.36, -0.36, 0.18, -0.18, 0.0]) {
    canvas.save();
    canvas.translate(-size.width * 0.36, 0);
    canvas.rotate(math.pi + turn);
    _plume(canvas, 0.62, 0.2, const [
      Color(0xFF8A4A1E),
      Color(0xFFC77B3A),
      Color(0xFFEBAA63),
    ], shaft: 0.3);
    canvas.restore();
  }
  final rect = Rect.fromCenter(
    center: Offset.zero,
    width: size.width,
    height: size.height,
  );
  canvas.drawOval(
    rect,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.15, -0.6),
        radius: 1.05,
        colors: [Color(0xFF8F7BF2), _violet, Color(0xFF453A9E), _indigo],
        stops: [0, 0.38, 0.78, 1],
      ).createShader(rect),
  );
  // the breast feathers, only hinted at
  canvas.save();
  canvas.clipPath(Path()..addOval(rect));
  for (var r = 0; r < 4; r++) {
    for (var i = 0; i < 7; i++) {
      final p = Offset(
        size.width * (0.02 + i * 0.085 - r * 0.012 + (r.isOdd ? 0.042 : 0)),
        size.height * (0.06 + r * 0.115),
      );
      canvas.drawArc(
        Rect.fromCenter(center: p, width: 0.12, height: 0.1),
        0.25,
        math.pi - 0.5,
        false,
        _stroke(const Color(0x40A99BFF), 0.014),
      );
    }
  }
  canvas.restore();
}

/// His body from the front, the breast darker towards the feet.
void _shiningFront(Canvas canvas, Offset middle, double width) {
  final rect = Rect.fromCenter(center: middle, width: width, height: 1.18);
  canvas.drawOval(
    rect,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(0, -0.75),
        radius: 1.05,
        colors: [Color(0xFF8F7BF2), _violet, Color(0xFF453A9E), _indigo],
        stops: [0, 0.38, 0.78, 1],
      ).createShader(rect),
  );
  canvas.save();
  canvas.clipPath(Path()..addOval(rect));
  for (var r = 0; r < 6; r++) {
    for (var i = -4; i <= 4; i++) {
      canvas.drawArc(
        Rect.fromCenter(
          center:
              middle +
              Offset(i * 0.14 + (r.isOdd ? 0.07 : 0), -0.12 + r * 0.115),
          width: 0.13,
          height: 0.11,
        ),
        0.25,
        math.pi - 0.5,
        false,
        _stroke(const Color(0x40A99BFF), 0.014),
      );
    }
  }
  canvas.restore();
}

/// One leg from the front, feathered to the joint.
void _shiningLeg(Canvas canvas, Offset hip, Offset foot) {
  _shank(
    canvas,
    Path()
      ..moveTo(hip.dx, hip.dy)
      ..lineTo(foot.dx, foot.dy),
    0.12,
  );
  _talons(canvas, foot);
  _thigh(canvas, hip, foot + const Offset(0, 0.06));
}

/// The rust-coloured tail, fanned behind him and seen from the front.
void _shiningTail(Canvas canvas, double y) {
  for (final turn in [0.75, -0.75, 0.38, -0.38, 0.0]) {
    canvas.save();
    canvas.translate(0, y - 0.1);
    canvas.rotate(math.pi / 2 + turn);
    _plume(canvas, 0.52, 0.22, const [
      Color(0xFF8A4A1E),
      Color(0xFFC77B3A),
      Color(0xFFEBAA63),
    ], shaft: 0.3);
    canvas.restore();
  }
}
