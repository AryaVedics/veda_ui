// Mothers and fathers, told apart as the animals themselves are where they
// can be: a lioness has no mane and a peahen no train, a bull elephant has
// tusks, a silverback his silver. Otherwise a mother wears a flower by her ear,
// as Mei and Bela do, and a father has heavier brows and is a little bigger.
part of 'forest_bodies.dart';

// set only while one of a couple is being painted
ForestParent? _parent;

/// Anything painted inside is a mother, or a father; a baby stays a baby.
void paintForestParent(ForestParent who, void Function() paint) {
  final before = _parent;
  _parent = who;
  try {
    paint();
  } finally {
    _parent = before;
  }
}

/// Which head to draw: among the pandas the mother is like Mei, the father Bao.
bool _parentSpecial(ForestAnimal animal, ForestParent who, bool special) =>
    animal == ForestAnimal.panda ? who == ForestParent.mum : special;

/// How big each of a couple is. The mothers are the bigger ones among falcons,
/// owls and kiwis.
double _parentSize(ForestAnimal animal, ForestParent who) {
  final big = switch (animal) {
    ForestAnimal.falcon ||
    ForestAnimal.owl ||
    ForestAnimal.kiwi => ForestParent.mum,
    _ => ForestParent.dad,
  };
  return who == big ? 1 : 0.91;
}

_Coat _parentCoat(ForestAnimal animal, _Coat c) =>
    _parentCoats[(animal, _parent!)] ??= _makeParentCoat(animal, c);

_Coat _makeParentCoat(ForestAnimal animal, _Coat c) =>
    switch ((animal, _parent!)) {
      (ForestAnimal.lion, ForestParent.mum) => c.like(lift: 0.02),
      (ForestAnimal.peacock, ForestParent.mum) => c.like(
        torso: const Color(0xFF94714F),
        belly: const Color(0xFFF3E6CF),
        limb: const Color(0xFFA9825C),
        edge: const Color(0xFF6E5136),
        paw: const Color(0xFFCDB08A),
        lid: const Color(0xFFA9825C),
        back: _Back.none,
      ),
      (ForestAnimal.monal, ForestParent.mum) => c.like(
        torso: const Color(0xFF9C7449),
        belly: const Color(0xFFD9BE98),
        limb: const Color(0xFFAD8659),
        edge: const Color(0xFF6B4A2E),
        paw: const Color(0xFFCBA97E),
        tip: const Color(0xFFB98A58),
        shines: false,
      ),
      (ForestAnimal.falcon, ForestParent.mum) => c.like(
        torso: const Color(0xFF9A7B5E),
        limb: const Color(0xFF9A7B5E),
        edge: const Color(0xFF6B5039),
        paw: const Color(0xFF775A42),
        tip: const Color(0xFF775A42),
      ),
      (ForestAnimal.bison, ForestParent.mum) => c.like(
        torso: const Color(0xFFA47E58),
        belly: const Color(0xFFA47E58),
        limb: const Color(0xFF8A5F3C),
        edge: const Color(0xFF6E4A2E),
        lift: 0.26,
      ),
      (ForestAnimal.horse, ForestParent.dad) => c.like(
        tip: const Color(0xFFA5683A),
      ),
      _ => c,
    };

final _parentCoats = <(ForestAnimal, ForestParent), _Coat>{};

/// A flower and lashes for a mother, brows for a father, in the frame of the
/// head. A grandparent has silver hair and spectacles there already.
void _motherly(Canvas canvas, ForestAnimal animal, _Coat coat, bool special) {
  if (_parent == null || _small || _elder != null) return;
  final eye = special ? const Offset(0.5, 0.03) : coat.eye;
  final w = coat.lashWidth;
  if (_parent == ForestParent.mum) {
    for (final s in coat.sideFace ? [-1.0] : [-1.0, 1.0]) {
      final at = Offset(coat.sideFace ? eye.dx : s * eye.dx, eye.dy + 0.03);
      for (final (from, to) in [
        (Offset(w * 0.95, -0.01), Offset(w * 0.95 + 0.075, -0.045)),
        (Offset(w * 0.7, -0.05), Offset(w * 0.7 + 0.06, -0.115)),
      ]) {
        canvas.drawLine(
          at + Offset(s * from.dx, from.dy),
          at + Offset(s * to.dx, to.dy),
          _stroke(coat.lash, 0.032),
        );
      }
    }
    // Mei and Bela have theirs in the drawing of the face
    if (animal == ForestAnimal.panda || animal == ForestAnimal.bear) return;
    final (crown, size) = _crown(animal, special);
    final spot = coat.sideFace
        ? crown + Offset(-0.24, 0.1) * size
        : coat.smallFace
        ? crown + const Offset(0.27, -0.03)
        : Offset(0.5 * size + 0.04, crown.dy + 0.2 * size);
    final (petal, heart) = const [
      (Color(0xFFF7A1B5), Color(0xFFFFE38A)),
      (Color(0xFFFFFBF0), Color(0xFFF2C14E)),
      (Color(0xFFE2735B), Color(0xFFFFD98A)),
      (Color(0xFFB79AE8), Color(0xFFFFF2B8)),
      (Color(0xFFFFCF4A), Color(0xFFB5652B)),
    ][animal.index % 5];
    final k = coat.profile != null ? 0.8 : 1.0;
    for (var i = 0; i < 5; i++) {
      final a = i * 2 * math.pi / 5 - math.pi / 2;
      canvas.drawCircle(
        spot + Offset(math.cos(a), math.sin(a)) * 0.115 * k,
        0.1 * k,
        _fill(Color.lerp(petal, _ink, 0.3)!),
      );
    }
    for (var i = 0; i < 5; i++) {
      final a = i * 2 * math.pi / 5 - math.pi / 2;
      canvas.drawCircle(
        spot + Offset(math.cos(a), math.sin(a)) * 0.11 * k,
        0.085 * k,
        _fill(petal),
      );
    }
    canvas.drawCircle(spot, 0.06 * k, _fill(heart));
    return;
  }
  // where the mane, the train or the silver already tells
  const plain = {
    ForestAnimal.panda,
    ForestAnimal.lion,
    ForestAnimal.peacock,
    ForestAnimal.monal,
    ForestAnimal.gorilla,
    ForestAnimal.orangutan,
    ForestAnimal.camel,
    ForestAnimal.redPanda,
    ForestAnimal.crane,
    ForestAnimal.stork,
  };
  if (plain.contains(animal)) return;
  final up = coat.lidSize > 0.3 ? 0.4 : 0.22;
  final dark = Color.lerp(coat.edge, _ink, 0.45)!;
  for (final s in coat.sideFace ? [1.0] : [-1.0, 1.0]) {
    final at = Offset(s * eye.dx, eye.dy - up);
    canvas.drawPath(
      Path()
        ..moveTo(at.dx - s * w * 1.2, at.dy + 0.02)
        ..quadraticBezierTo(
          at.dx,
          at.dy - 0.09,
          at.dx + s * w * 1.3,
          at.dy + 0.03,
        ),
      _stroke(dark, 0.085),
    );
  }
}
