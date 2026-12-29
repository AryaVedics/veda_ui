// Love and big days, and growing up. Two of a couple are drawn as a mother and
// a father are, so they are told apart.
part of 'forest_bodies.dart';

/// Draws in head units about [ground], as the bodies themselves are.
void _scene(
  Canvas canvas,
  Offset ground,
  double radius,
  void Function(Canvas c) draw,
) {
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  draw(canvas);
  canvas.restore();
}

/// A shape with a darker edge.
void _shape(
  Canvas c,
  Path path,
  Color color, {
  Color? edge,
  double line = 0.05,
}) {
  c.drawPath(path, _stroke(edge ?? Color.lerp(color, _ink, 0.32)!, line));
  c.drawPath(path, _fill(color));
}

Path _box(double l, double t, double r, double b, [double round = 0.06]) =>
    Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(l, t, r, b),
        Radius.circular(round),
      ),
    );

void _heart(
  Canvas c,
  Offset at,
  double size, {
  Color color = const Color(0xFFF2607C),
  double turn = 0,
}) {
  c.save();
  c.translate(at.dx, at.dy);
  c.rotate(turn);
  c.scale(size);
  c.drawPath(
    Path()
      ..moveTo(0, 0.42)
      ..cubicTo(-0.75, -0.08, -0.42, -0.66, 0, -0.26)
      ..cubicTo(0.42, -0.66, 0.75, -0.08, 0, 0.42)
      ..close(),
    _fill(color),
  );
  _oval(c, const Offset(-0.2, -0.24), 0.16, 0.12, const Color(0x88FFFFFF));
  c.restore();
}

/// A mother and a father of one kind, her on the left, facing each other.
void _couple(
  Canvas c,
  ForestAnimal animal,
  bool special,
  ForestPose Function(ForestParent who, double s) pose, {
  double? gap,
  double y = 0,
  double size = 0.95,
}) {
  for (final (who, s) in const [
    (ForestParent.mum, -1.0),
    (ForestParent.dad, 1.0),
  ]) {
    paintForestParent(
      who,
      () => paintForestFriend(
        c,
        animal,
        Offset(s * (gap ?? _apart(animal)), y),
        size * _parentSize(animal, who),
        special: _parentSpecial(animal, who, special),
        pose: pose(who, s),
      ),
    );
  }
}

/// One half grown: a face still young on a body between the two sizes.
const _childSize = 1.5;
void _child(
  Canvas c,
  ForestAnimal animal,
  bool special,
  Offset at,
  ForestPose pose, {
  double size = _childSize,
}) => paintForestFriend(
  c,
  animal,
  at,
  size,
  special: special,
  baby: true,
  pose: pose,
);

const _pawsAtRest = Offset(0.66, -0.66);
Offset _flip(Offset o) => Offset(-o.dx, o.dy);

/// One flower, and someone too shy to look.
void paintForestOneFlower(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace, gap = _apart(animal) + 0.12;
  final hand = Offset(side ? -0.92 : -0.78, -1.0);
  _couple(
    c,
    animal,
    special,
    gap: gap,
    (who, s) => who == ForestParent.mum
        ? ForestPose(
            face: 1,
            handL: side ? _flip(_pawsAtRest) : ForestPose.shy.handL,
            handR: side ? _pawsAtRest : ForestPose.shy.handR,
            elbowL: side ? null : ForestPose.shy.elbowL,
            elbowR: side ? null : ForestPose.shy.elbowR,
            headTilt: side ? 0.06 : 0.1,
            mood: ForestMood.shy,
            tailLeft: true,
          )
        : ForestPose(
            face: -1,
            handL: hand,
            headTilt: -0.05,
            mood: ForestMood.happy,
          ),
  );
  final at = Offset(gap + hand.dx * 0.95 - 0.04, hand.dy * 0.95);
  paintFlower(c, at + const Offset(-0.06, -0.04), 0.92);
  paintForestParent(ForestParent.dad, () => _grip(c, _coatOf(animal), at));
  for (final (x, y, size, turn) in const [
    (0.02, -2.72, 0.3, 0.1),
    (-0.3, -3.02, 0.2, -0.3),
    (0.3, -3.1, 0.16, 0.3),
  ]) {
    _heart(c, Offset(x, y), size, turn: turn);
  }
});

/// A small table, one candle, two cups.
void paintForestFirstDate(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  _couple(
    c,
    animal,
    special,
    gap: _apart(animal) + 0.14,
    y: -0.14,
    (who, s) => ForestPose(
      face: -s,
      sitting: true,
      headTilt: -s * 0.07,
      handL: const Offset(-0.34, -0.5),
      handR: const Offset(0.34, -0.5),
      tailLeft: s < 0,
      mood: who == ForestParent.mum ? ForestMood.shy : ForestMood.happy,
    ),
  );
  const top = -0.66;
  _oval(c, const Offset(0, 0.1), 1.5, 0.2, const Color(0x33000000));
  _shape(
    c,
    Path()
      ..moveTo(-0.72, top)
      ..quadraticBezierTo(-0.84, -0.3, -0.78, 0.0)
      ..quadraticBezierTo(-0.62, 0.12, -0.46, 0.03)
      ..quadraticBezierTo(-0.24, 0.16, 0, 0.06)
      ..quadraticBezierTo(0.24, 0.16, 0.46, 0.03)
      ..quadraticBezierTo(0.62, 0.12, 0.78, 0.0)
      ..quadraticBezierTo(0.84, -0.3, 0.72, top)
      ..close(),
    const Color(0xFFD9606E),
  );
  for (final x in [-0.4, 0.0, 0.4]) {
    c.drawLine(
      Offset(x, top + 0.2),
      Offset(x * 1.14, 0.0),
      _stroke(const Color(0x33FFFFFF), 0.05),
    );
  }
  _oval(c, const Offset(0, top), 1.5, 0.36, const Color(0xFF9A3F4C));
  _oval(c, const Offset(0, top - 0.02), 1.46, 0.31, const Color(0xFFFFF4E6));
  for (final s in [-1.0, 1.0]) {
    paintCup(
      c,
      Offset(s * 0.44, top - 0.2),
      0.62,
      color: Color(s < 0 ? 0xFF6E9FC8 : 0xFF6FB08A),
    );
  }
  c.drawCircle(
    const Offset(0, top - 0.62),
    0.5,
    Paint()
      ..shader =
          const RadialGradient(
            colors: [Color(0x88FFD76A), Color(0x00FFC04A)],
          ).createShader(
            Rect.fromCircle(center: const Offset(0, top - 0.62), radius: 0.5),
          ),
  );
  c.drawLine(
    const Offset(0, top - 0.04),
    const Offset(0, top - 0.44),
    _stroke(const Color(0xFFFFFBF0), 0.13)..strokeCap = StrokeCap.butt,
  );
  _flame(c, const Offset(0, top - 0.44), 0.62);
  _heart(c, const Offset(0, -2.9), 0.32);
});

/// A flame standing on [at].
void _flame(Canvas c, Offset at, double size) {
  for (final (s, col) in const [
    (1.0, Color(0xFFF59A2E)),
    (0.66, Color(0xFFFFD75E)),
    (0.34, Color(0xFFFFF7DC)),
  ]) {
    final k = s * size;
    c.drawPath(
      Path()
        ..moveTo(at.dx, at.dy - 0.44 * k)
        ..cubicTo(
          at.dx + 0.2 * k,
          at.dy - 0.18 * k,
          at.dx + 0.14 * k,
          at.dy,
          at.dx,
          at.dy,
        )
        ..cubicTo(
          at.dx - 0.14 * k,
          at.dy,
          at.dx - 0.2 * k,
          at.dy - 0.18 * k,
          at.dx,
          at.dy - 0.44 * k,
        )
        ..close(),
      _fill(col),
    );
  }
}

/// Once round the floor together.
void paintForestDancingTogether(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace, gap = _apart(animal);
  _couple(
    c,
    animal,
    special,
    (who, s) => ForestPose(
      face: -s,
      handL: s > 0 && !side ? Offset(-gap, -1.0) : const Offset(-1.02, -1.4),
      handR: s < 0 && !side ? Offset(gap, -1.0) : const Offset(1.02, -1.4),
      footL: Offset(-0.34, s < 0 ? -0.26 : -0.1),
      footR: Offset(0.34, s > 0 ? -0.26 : -0.1),
      lean: s * 0.06,
      headTilt: -s * 0.1,
      hop: 0.06,
      tailLeft: s < 0,
      mood: ForestMood.happy,
    ),
  );
  if (!side) {
    for (final (who, x) in const [
      (ForestParent.dad, 0.05),
      (ForestParent.mum, -0.05),
    ]) {
      paintForestParent(who, () => _grip(c, _coatOf(animal), Offset(x, -1.02)));
    }
  }
  paintNote(c, const Offset(-0.36, -2.86), 0.42);
  paintNote(c, const Offset(0.4, -3.06), 0.36);
  _heart(c, const Offset(0.02, -2.56), 0.2);
});

/// A ring in a little box, and a question.
void paintForestProposal(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace, gap = _apart(animal) + 0.16;
  final hand = Offset(side ? -0.94 : -0.84, side ? -0.92 : -0.72);
  _couple(
    c,
    animal,
    special,
    gap: gap,
    (who, s) => who == ForestParent.mum
        ? ForestPose(
            face: 1,
            handL: side ? const Offset(-0.9, -1.1) : ForestPose.shy.handL,
            handR: side ? _pawsAtRest : ForestPose.shy.handR,
            elbowL: side ? null : ForestPose.shy.elbowL,
            elbowR: side ? null : ForestPose.shy.elbowR,
            headTilt: 0.06,
            mood: ForestMood.wide,
            tailLeft: true,
          )
        : ForestPose(
            face: -1,
            sitting: true,
            handL: hand,
            handR: const Offset(0.4, -0.46),
            headTilt: -0.1,
            mood: ForestMood.happy,
          ),
  );
  final at = Offset(gap + hand.dx * 0.95 - 0.08, hand.dy * 0.95 - 0.12);
  c.save();
  c.translate(at.dx, at.dy);
  _shape(c, _box(-0.24, -0.4, 0.24, -0.04, 0.08), const Color(0xFF8E2F4C));
  _shape(c, _box(-0.18, -0.34, 0.18, -0.04, 0.05), const Color(0xFFFFF4E6));
  c.drawCircle(
    const Offset(0, -0.1),
    0.1,
    _stroke(const Color(0xFFE0A93B), 0.045),
  );
  c.drawPath(
    Path()
      ..moveTo(-0.09, -0.27)
      ..lineTo(0.09, -0.27)
      ..lineTo(0, -0.16)
      ..close(),
    _fill(const Color(0xFF7FD6F2)),
  );
  _shape(c, _box(-0.24, -0.06, 0.24, 0.14, 0.06), const Color(0xFFB8436A));
  c.restore();
  for (var i = 0; i < 5; i++) {
    final a = -math.pi / 2 + (i - 2) * 0.5;
    final d = Offset(math.cos(a), math.sin(a));
    final from = at + const Offset(0, -0.3);
    c.drawLine(
      from + d * 0.3,
      from + d * 0.42,
      _stroke(const Color(0xFFFFE9A8), 0.04),
    );
  }
  _grip(c, _coatOf(animal), at + const Offset(0.1, 0.14));
  _heart(c, const Offset(0.1, -2.9), 0.32);
});

/// Garlands exchanged, and petals coming down.
void paintForestWedding(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace, gap = _apart(animal);
  for (var i = 0; i < 22; i++) {
    final x = -2.2 + (i * 0.73) % 4.4, y = -3.3 + (i * 1.27) % 3.2;
    c.save();
    c.translate(x, y);
    c.rotate(i * 1.1);
    _oval(
      c,
      Offset.zero,
      0.15,
      0.09,
      Color(const [0xFFF7A1B5, 0xFFF08A24, 0xFFFFE08A, 0xFFE2476A][i % 4]),
    );
    c.restore();
  }
  paintForestDressed(
    ForestOutfit.wedding,
    () => _couple(
      c,
      animal,
      special,
      (who, s) => ForestPose(
        face: -s,
        headTilt: -s * 0.08,
        handL: s > 0 && !side ? Offset(-gap, -0.56) : _flip(_pawsAtRest),
        handR: s < 0 && !side ? Offset(gap, -0.56) : _pawsAtRest,
        tailLeft: s < 0,
        mood: ForestMood.happy,
      ),
    ),
  );
  if (!side) {
    for (final (who, x) in const [
      (ForestParent.dad, 0.05),
      (ForestParent.mum, -0.05),
    ]) {
      paintForestParent(who, () => _grip(c, _coatOf(animal), Offset(x, -0.56)));
    }
  }
  _heart(c, const Offset(0, -2.86), 0.34);
});

/// Someone new on the way: a round tummy, or an egg in the nest.
void paintForestExpecting(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final coat = _coats[animal]!;
  final eggs = coat.feet == _Feet.claws;
  paintForestParent(ForestParent.mum, () {
    paintForestFriend(
      c,
      animal,
      Offset(coat.profile != null ? -0.5 : 0, eggs ? -0.2 : 0),
      1,
      special: _parentSpecial(animal, ForestParent.mum, special),
      pose: ForestPose(
        face: 1,
        handL: eggs ? const Offset(-0.62, -0.56) : const Offset(-0.36, -0.86),
        handR: eggs ? const Offset(0.62, -0.56) : const Offset(0.4, -0.5),
        headTilt: 0.07,
        calm: true,
      ),
      held: eggs
          ? null
          : (c) {
              final mum = _coatOf(animal), side = mum.sideFace;
              final at = Offset(side ? 0.26 : 0, side ? -0.72 : -0.64);
              final w = side ? 0.86 : mum.width * 0.94;
              final h = side ? 0.86 : 1.02;
              _oval(c, at, w + 0.05, h + 0.05, mum.edge);
              _oval(c, at, w, h, mum.torso);
              _oval(
                c,
                at + const Offset(0, 0.02),
                w * 0.84,
                h * 0.84,
                mum.belly,
              );
              _heart(c, at + Offset(side ? 0.08 : 0.04, 0.08), 0.26);
            },
    );
  });
  if (!eggs) return;
  c.save();
  c.translate(coat.profile != null ? 0.96 : 0, 0.08);
  _oval(c, const Offset(0, 0.04), 1.7, 0.22, const Color(0x33000000));
  _oval(c, const Offset(0, -0.3), 1.36, 0.34, const Color(0xFF6B4A2A));
  for (final (x, tilt) in const [(-0.22, -0.16), (0.2, 0.14)]) {
    c.save();
    c.translate(x, -0.48);
    c.rotate(tilt);
    final egg = Path()
      ..moveTo(0, -0.34)
      ..cubicTo(0.25, -0.34, 0.32, 0.28, 0, 0.28)
      ..cubicTo(-0.32, 0.28, -0.25, -0.34, 0, -0.34)
      ..close();
    _shape(c, egg, const Color(0xFFFFF6E4), edge: const Color(0xFFC9B48C));
    for (final (dx, dy) in const [(-0.08, -0.1), (0.07, 0.02), (0.02, -0.2)]) {
      c.drawCircle(Offset(dx, dy), 0.028, _fill(const Color(0xFFD9B98A)));
    }
    c.restore();
  }
  final nest = Path()
    ..moveTo(-0.72, -0.34)
    ..quadraticBezierTo(0, -0.12, 0.72, -0.34)
    ..quadraticBezierTo(0.62, 0.06, 0.3, 0.06)
    ..lineTo(-0.3, 0.06)
    ..quadraticBezierTo(-0.62, 0.06, -0.72, -0.34)
    ..close();
  _shape(c, nest, const Color(0xFFA9793C));
  for (var i = 0; i < 14; i++) {
    final x = -0.62 + (i * 0.37) % 1.2, y = -0.2 + (i * 0.11) % 0.2;
    c.drawLine(
      Offset(x, y),
      Offset(x + 0.2, y + (i.isEven ? 0.08 : -0.06)),
      _stroke(Color(i % 3 == 0 ? 0xFF7E5226 : 0xFFD9B06A), 0.035),
    );
  }
  _heart(c, const Offset(0, -1.06), 0.24);
  c.restore();
});

// ---- growing up

/// The bigger one has the little one by the paw.
void paintForestSiblings(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace;
  final wide = side ? 0.86 : 0.8;
  const grown = _babySize * _childSize;
  final meet = Offset(side ? 0.3 : 0.2, -0.42);
  _child(
    c,
    animal,
    special,
    Offset(-wide, 0),
    ForestPose(
      face: 1,
      handL: const Offset(-0.98, -1.4),
      handR: side ? _pawsAtRest : (meet + Offset(wide, 0)) / grown,
      headTilt: 0.06,
      tailLeft: true,
      mood: ForestMood.happy,
    ),
  );
  _child(
    c,
    animal,
    special,
    Offset(wide + 0.1, 0),
    size: 1,
    ForestPose(
      face: side ? -1 : 1,
      handL: side
          ? _flip(_pawsAtRest)
          : (meet - Offset(wide + 0.1, 0)) / _babySize,
      handR: side ? _pawsAtRest : const Offset(1.0, -1.4),
      headTilt: -0.08,
      mood: ForestMood.laugh,
    ),
  );
  if (!side) {
    c.drawCircle(meet, 0.09, _fill(_coats[animal]!.edge));
    c.drawCircle(meet, 0.07, _fill(_coats[animal]!.paw));
  }
  _heart(c, Offset(side ? 0.1 : 0.42, -2.3), 0.26);
});

/// A first tooth out; a bird has its first grown-up feather instead.
void paintForestFirstTooth(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final beaked = _coats[animal]!.feet == _Feet.claws;
  _asBaby(
    () => _raised(
      c,
      animal,
      Offset.zero,
      _babySize * _childSize,
      special,
      mood: ForestMood.laugh,
      (c, hand) {
        c.save();
        c.translate(hand.dx + 0.2, hand.dy - 0.34);
        c.scale(0.84);
        c.drawCircle(
          Offset.zero,
          0.66,
          Paint()
            ..shader = const RadialGradient(
              colors: [Color(0x99FFF2B8), Color(0x00FFF2B8)],
            ).createShader(Rect.fromCircle(center: Offset.zero, radius: 0.66)),
        );
        if (beaked) {
          c.rotate(0.3);
          final blue = _coats[animal]!.edge;
          _shape(
            c,
            Path()
              ..moveTo(0, 0.4)
              ..cubicTo(-0.3, 0.1, -0.24, -0.44, 0.04, -0.62)
              ..cubicTo(0.3, -0.36, 0.26, 0.1, 0, 0.4)
              ..close(),
            Color.lerp(blue, Colors.white, 0.35)!,
          );
          c.drawLine(
            const Offset(0, 0.5),
            const Offset(0.03, -0.5),
            _stroke(const Color(0xFFFFFBF0), 0.05),
          );
        } else {
          _shape(
            c,
            Path()
              ..moveTo(-0.26, -0.22)
              ..cubicTo(-0.2, -0.38, -0.06, -0.3, 0, -0.26)
              ..cubicTo(0.06, -0.3, 0.2, -0.38, 0.26, -0.22)
              ..cubicTo(0.3, -0.02, 0.2, 0.1, 0.16, 0.34)
              ..cubicTo(0.1, 0.38, 0.08, 0.1, 0, 0.1)
              ..cubicTo(-0.08, 0.1, -0.1, 0.38, -0.16, 0.34)
              ..cubicTo(-0.2, 0.1, -0.3, -0.02, -0.26, -0.22)
              ..close(),
            const Color(0xFFFFFDF6),
            edge: const Color(0xFFAFC0CC),
          );
        }
        c.restore();
      },
    ),
  );
});

/// The first day, with a new satchel.
void paintForestFirstSchoolDay(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final coat = _coats[animal]!, side = coat.sideFace;
  const k = _babySize * _childSize;
  _child(
    c,
    animal,
    special,
    Offset.zero,
    const ForestPose(
      face: 1,
      handL: Offset(-1.04, -1.46),
      headTilt: 0.06,
      mood: ForestMood.happy,
      tailLeft: true,
    ),
  );
  c.save();
  c.scale(k);
  final bag = side ? const Offset(-0.06, -0.62) : const Offset(0.5, -0.46);
  if (side) {
    c.drawLine(
      bag + const Offset(-0.16, -0.2),
      bag + const Offset(0.2, -0.5),
      _stroke(const Color(0xFF7E3B22), 0.08),
    );
  } else {
    c.save();
    c.clipRect(const Rect.fromLTRB(-2, -0.98, 2, 1));
    c.drawLine(
      const Offset(-0.44, -1.1),
      bag,
      _stroke(const Color(0xFF7E3B22), 0.1),
    );
    c.restore();
  }
  c.translate(bag.dx, bag.dy);
  _shape(c, _box(-0.36, -0.26, 0.36, 0.3, 0.09), const Color(0xFFC46A35));
  _shape(
    c,
    Path()
      ..moveTo(-0.38, -0.28)
      ..lineTo(0.38, -0.28)
      ..lineTo(0.3, 0.04)
      ..lineTo(-0.3, 0.04)
      ..close(),
    const Color(0xFFE08A4C),
  );
  for (final x in [-0.18, 0.18]) {
    c.drawRect(
      Rect.fromCenter(center: Offset(x, 0.06), width: 0.09, height: 0.13),
      _fill(const Color(0xFFF6D36B)),
    );
  }
  c.restore();
});

/// Standing very straight against the wall, for the mark.
void paintForestMeasuring(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  final side = _coats[animal]!.sideFace;
  const pose = ForestPose(face: 1, mood: ForestMood.happy);
  const k = _babySize * _childSize;
  final head = _asBaby(() {
    final coat = _coatOf(animal);
    return _headAt(coat, pose) +
        (_crown(animal, special).$1 - const Offset(0, 0.1)) * coat.headScale;
  });
  // his mane stands up, and does not count
  final top = head.dy * k + (animal == ForestAnimal.camel ? 0.34 : 0);
  final wall = side ? -1.24 : -1.3;
  _shape(
    c,
    _box(wall - 0.3, math.min(-3.1, top - 0.24), wall + 0.3, 0.02, 0.05),
    const Color(0xFFF6E2B4),
  );
  for (var i = 1; i < 15; i++) {
    final y = -i * 0.2;
    c.drawLine(
      Offset(wall - 0.3, y),
      Offset(wall - (i % 5 == 0 ? -0.06 : 0.1), y),
      _stroke(const Color(0xFF9C6A34), i % 5 == 0 ? 0.045 : 0.03),
    );
  }
  for (final (y, col) in [
    (top * 0.62, const Color(0xFF3F8FB8)),
    (top * 0.8, const Color(0xFF35A362)),
  ]) {
    c.drawLine(
      Offset(wall - 0.02, y),
      Offset(wall + 0.24, y),
      _stroke(col, 0.05),
    );
  }
  _child(c, animal, special, const Offset(0.1, 0), pose);
  // a ruler laid flat across the top
  _shape(
    c,
    _box(wall + 0.02, top - 0.12, 0.62 + head.dx * k, top, 0.02),
    const Color(0xFFE2574C),
  );
  _heart(c, Offset(wall + 0.06, top - 0.3), 0.16);
});

/// Cap on, and the scroll at last.
void paintForestGraduation(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
}) => _scene(canvas, ground, radius, (c) {
  paintForestDressed(
    ForestOutfit.graduate,
    () => _holding(
      c,
      animal,
      Offset.zero,
      1,
      special: special,
      grip: const Offset(0.42, 0.04),
      (c, side) {
        c.save();
        c.rotate(-0.12);
        _shape(
          c,
          _box(-0.56, -0.15, 0.56, 0.15, 0.13),
          const Color(0xFFFFF6DC),
        );
        _oval(c, const Offset(0.5, 0), 0.13, 0.27, const Color(0xFFE2CB95));
        _oval(c, const Offset(0.5, 0), 0.06, 0.13, const Color(0xFFB89A5C));
        c.drawLine(
          const Offset(0, -0.15),
          const Offset(0, 0.15),
          _stroke(const Color(0xFFD9443C), 0.12)..strokeCap = StrokeCap.butt,
        );
        for (final s in [-1.0, 1.0]) {
          c.drawLine(
            const Offset(0, 0.02),
            Offset(s * 0.12, 0.3),
            _stroke(const Color(0xFFD9443C), 0.07),
          );
        }
        c.drawCircle(
          const Offset(0, 0.02),
          0.09,
          _fill(const Color(0xFFF4C542)),
        );
        c.restore();
      },
    ),
  );
  for (var i = 0; i < 14; i++) {
    final x = -1.6 + (i * 0.83) % 3.2, y = -3.4 + (i * 0.47) % 1.3;
    if (x.abs() < 0.8 && y > -3.1) continue;
    c.save();
    c.translate(x, y);
    c.rotate(i * 0.9);
    c.drawRect(
      const Rect.fromLTRB(-0.07, -0.035, 0.07, 0.035),
      _fill(_powders[i % 6]),
    );
    c.restore();
  }
});
