// Full bodies for the Vedafolk, for comics and pictures where a friend has to
// do something. The round faces stay the everyday look: these bodies sit under
// the very same heads (forest_animals.dart).
//
// All sizes are in head units: the head is about 1.7 wide, (0, 0) is the
// ground between the feet, and up is negative.
import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import 'forest_animals.dart';

part 'forest_babies.dart';
part 'forest_back_view.dart';
part 'forest_days.dart';
part 'forest_elders.dart';
part 'forest_flight.dart';
part 'forest_fronts.dart';
part 'forest_fun.dart';
part 'forest_jobs.dart';
part 'forest_love.dart';
part 'forest_moments.dart';
part 'forest_monal.dart';
part 'forest_music.dart';
part 'forest_outfits.dart';
part 'forest_outings.dart';
part 'forest_pairs.dart';
part 'forest_parents.dart';
part 'forest_poses.dart';
part 'forest_stories.dart';
part 'forest_summer.dart';
part 'forest_table.dart';

const _ink = Color(0xFF2A211C);

/// How a friend feels: happy closes the eyes in a smile, wide opens them in
/// surprise, and sad lowers the lids under worried brows. A laugh and a yawn
/// open the mouth; a thinker looks up with a raised brow, a stargazer without.
/// Shy blushes and peeks with one eye, cross lowers the brows and puffs the
/// cheeks, teary has great wet eyes, and crying lets it all out.
enum ForestMood {
  plain,
  happy,
  wide,
  sad,
  laugh,
  yawn,
  thinking,
  gazing,
  shy,
  cross,
  teary,
  crying,
}

/// Poses down on the ground, drawn from the side.
enum ForestFloor { none, asleep, child, cat, cow, laughing, stargazing }

/// Where a friend's hands, feet and head go. Left and right are as seen.
class ForestPose {
  const ForestPose({
    this.handL = const Offset(-0.66, -0.66),
    this.handR = const Offset(0.66, -0.66),
    this.footL = const Offset(-0.28, -0.1),
    this.footR = const Offset(0.28, -0.1),
    this.sitting = false,
    this.lean = 0,
    this.headTilt = 0,
    this.headShift = 0,
    this.armsInFront = false,
    this.tailLeft = false,
    this.turn = 0,
    this.face,
    this.crossed = false,
    this.calm = false,
    this.mood = ForestMood.plain,
    this.hop = 0,
    this.headDrop = 0,
    this.stepping = false,
    this.kneesUp = false,
    this.treeLeg = false,
    this.floor = ForestFloor.none,
    this.elbowL,
    this.elbowR,
    this.armsBehind = false,
    this.gait,
    this.fast = false,
    this.front = false,
    this.dangle,
  });

  final Offset handL, handR, footL, footR;
  final bool sitting;

  /// Sitting with the legs folded and crossed in front, as in meditation.
  final bool crossed;

  /// The eyes gently closed.
  final bool calm;

  final ForestMood mood;

  /// How far off the ground a jump is, and how far the head hangs.
  final double hop, headDrop;

  /// Seen from the side, facing [turn], with feet and hands where they are
  /// placed as if facing right: left is the near one, right the far one.
  final bool stepping;

  /// Sitting with the knees drawn up in front.
  final bool kneesUp;

  /// The left foot rests against the other leg, as in the tree pose.
  final bool treeLeg;

  /// Where an elbow goes, when it should not just bow outwards.
  final Offset? elbowL, elbowR;

  /// Down on the ground, the head on the left, or on the right with [turn] 1.
  final ForestFloor floor;

  /// Turns in radians: the whole friend about the feet, and the head alone.
  final double lean, headTilt;

  /// Moves the head sideways, so two round faces fit above a close hug.
  final double headShift;

  /// Draws the arms over the face, for holding something up.
  final bool armsInFront;

  /// The paws meet behind the back, with something to hide perhaps.
  final bool armsBehind;

  /// How far through a walk or a run, 0 to 1 for two steps, [fast] for a run.
  /// See [ForestPose.stride].
  final double? gait;
  final bool fast;

  /// The tail shows on the right unless this is set.
  final bool tailLeft;

  /// Turns the body side-on while the face still looks out: -1 faces left,
  /// 1 faces right, 0 faces the front. Draw the arms separately.
  final double turn;

  /// For a friend drawn side-on: -1 looks left, 1 right, whatever the arms do.
  final double? face;

  /// Turns Danphe, Sora, Vesna or Thalassa, who are otherwise drawn side-on, to
  /// look straight out. The other friends take no notice of it.
  final bool front;

  /// Sitting on an edge at the ground line with the legs hanging over it, -1 to
  /// 1 through a slow swing of the feet. Birds hold on with their claws.
  final double? dangle;

  double get torsoY => sitting ? -0.62 : -0.86;
  double get headY => sitting ? -1.6 : -1.86;

  static const stand = ForestPose();
  static const wave = ForestPose(handR: Offset(1.12, -1.5), headTilt: 0.07);
  static const walk = ForestPose(
    handL: Offset(-0.76, -0.82),
    handR: Offset(0.6, -0.6),
    footL: Offset(-0.36, -0.1),
    footR: Offset(0.4, -0.26),
    lean: 0.06,
  );
  static const sit = ForestPose(
    sitting: true,
    handL: Offset(-0.3, -0.5),
    handR: Offset(0.3, -0.5),
  );

  /// Both paws together in front, around whatever is held.
  static const hold = ForestPose(
    handL: Offset(-0.26, -0.68),
    handR: Offset(0.2, -0.88),
  );
  static const pointLeft = ForestPose(
    handL: Offset(-1.12, -1.04),
    headTilt: -0.06,
  );
  static const cheer = ForestPose(
    handL: Offset(-1.1, -1.62),
    handR: Offset(1.1, -1.62),
  );

  /// Cross-legged, paws resting on the knees, eyes closed.
  static const meditate = ForestPose(
    sitting: true,
    crossed: true,
    calm: true,
    handL: Offset(-0.62, -0.38),
    handR: Offset(0.62, -0.38),
  );

  static const run = ForestPose(
    stepping: true,
    turn: 1,
    handL: Offset(0.66, -0.98),
    handR: Offset(-0.6, -0.9),
    footL: Offset(-0.72, -0.4),
    footR: Offset(0.52, -0.2),
    lean: 0.12,
    hop: 0.14,
  );

  /// On tiptoe, paws out in front.
  static const sneak = ForestPose(
    stepping: true,
    turn: 1,
    handL: Offset(0.7, -0.84),
    handR: Offset(0.86, -0.96),
    footL: Offset(0.46, -0.32),
    footR: Offset(-0.16, -0.1),
    lean: 0.1,
  );
  static const dance = ForestPose(
    handL: Offset(-1.06, -1.42),
    handR: Offset(0.64, -0.7),
    footL: Offset(-0.5, -0.3),
    footR: Offset(0.16, -0.1),
    lean: 0.1,
    headTilt: -0.12,
    mood: ForestMood.happy,
  );
  static const surprised = ForestPose(
    handL: Offset(-1.04, -1.26),
    handR: Offset(1.04, -1.26),
    footL: Offset(-0.42, -0.14),
    footR: Offset(0.42, -0.14),
    hop: 0.22,
    mood: ForestMood.wide,
  );

  /// Waving with both arms.
  static const hello = ForestPose(
    handL: Offset(-1.12, -1.6),
    handR: Offset(1.16, -1.34),
    footR: Offset(0.42, -0.22),
    lean: -0.05,
    headTilt: 0.08,
  );

  /// Standing on one leg, paws together.
  static const tree = ForestPose(
    handL: Offset(-0.08, -0.84),
    handR: Offset(0.08, -0.84),
    footR: Offset(0.12, -0.1),
    treeLeg: true,
    calm: true,
  );

  /// Sitting with something in both paws: a book, or a cup to sip from.
  static const read = ForestPose(
    sitting: true,
    crossed: true,
    handL: Offset(-0.44, -0.44),
    handR: Offset(0.44, -0.44),
  );
  static const sip = ForestPose(
    sitting: true,
    handL: Offset(-0.2, -0.56),
    handR: Offset(0.2, -0.56),
    calm: true,
  );
  static const sulk = ForestPose(
    sitting: true,
    kneesUp: true,
    handL: Offset(-0.06, -0.4),
    handR: Offset(0.08, -0.46),
    headTilt: 0.1,
    headDrop: 0.06,
    mood: ForestMood.sad,
  );
  static const sleep = ForestPose(floor: ForestFloor.asleep, calm: true);
  static const child = ForestPose(floor: ForestFloor.child, calm: true);
  static const cat = ForestPose(floor: ForestFloor.cat, calm: true);
  static const cow = ForestPose(floor: ForestFloor.cow, calm: true);

  /// Rolling on the back with a paw on the tummy.
  static const laugh = ForestPose(
    floor: ForestFloor.laughing,
    mood: ForestMood.laugh,
  );

  /// On the back, paws behind the head, looking up.
  static const stargaze = ForestPose(
    floor: ForestFloor.stargazing,
    mood: ForestMood.gazing,
  );

  /// A paw on the chin, the other under the elbow.
  static const think = ForestPose(
    handL: Offset(0.36, -0.68),
    handR: Offset(0.24, -1.13),
    elbowL: Offset(-0.4, -0.56),
    elbowR: Offset(0.92, -0.62),
    headTilt: 0.08,
    mood: ForestMood.thinking,
  );

  /// Holding something out to someone.
  static const give = ForestPose(
    handL: Offset(0.42, -0.72),
    handR: Offset(0.7, -0.84),
    lean: 0.05,
    headTilt: 0.04,
  );
  static const namaste = ForestPose(
    handL: Offset(-0.07, -0.82),
    handR: Offset(0.07, -0.82),
    headDrop: 0.08,
    calm: true,
  );
  static const yawn = ForestPose(
    handL: Offset(-0.98, -1.66),
    handR: Offset(1.08, -1.42),
    lean: -0.04,
    headTilt: -0.12,
    mood: ForestMood.yawn,
  );

  /// Both paws on the cheeks, washing the face.
  static const wash = ForestPose(
    handL: Offset(-0.52, -1.3),
    handR: Offset(0.52, -1.3),
    elbowL: Offset(-0.98, -0.92),
    elbowR: Offset(0.98, -0.92),
    calm: true,
  );
  static const water = ForestPose(
    handL: Offset(0.4, -0.76),
    handR: Offset(0.76, -1.0),
    lean: 0.05,
  );

  /// One paw on the pot, the other on the spoon.
  static const stir = ForestPose(
    handL: Offset(-0.5, -0.56),
    handR: Offset(0.34, -0.86),
  );

  /// Paws on hot cheeks.
  static const shy = ForestPose(
    handL: Offset(-0.48, -1.42),
    handR: Offset(0.48, -1.42),
    elbowL: Offset(-0.9, -0.94),
    elbowR: Offset(0.9, -0.94),
    footL: Offset(-0.18, -0.1),
    footR: Offset(0.18, -0.1),
    headTilt: 0.1,
    mood: ForestMood.shy,
  );

  /// Arms folded, one foot up to tap.
  static const cross = ForestPose(
    handL: Offset(0.32, -0.72),
    handR: Offset(-0.3, -0.86),
    elbowL: Offset(-0.56, -0.54),
    elbowR: Offset(0.6, -0.62),
    footR: Offset(0.42, -0.18),
    mood: ForestMood.cross,
  );

  /// Trying hard not to cry, and then not trying any more.
  static const teary = ForestPose(
    handL: Offset(-0.1, -0.78),
    handR: Offset(0.1, -0.78),
    footL: Offset(-0.18, -0.1),
    footR: Offset(0.18, -0.1),
    headDrop: 0.05,
    mood: ForestMood.teary,
  );
  static const cry = ForestPose(
    sitting: true,
    handL: Offset(-0.34, -0.46),
    handR: Offset(0.34, -0.46),
    headTilt: 0.05,
    mood: ForestMood.crying,
  );

  /// Paws behind the back, looking anywhere else.
  static const hide = ForestPose(
    armsBehind: true,
    handL: Offset(-0.2, -0.56),
    handR: Offset(0.2, -0.56),
    elbowL: Offset(-0.98, -0.66),
    elbowR: Offset(0.98, -0.66),
    headTilt: -0.08,
    mood: ForestMood.gazing,
  );

  /// On hands and knees and moving: [t] goes from 0 to 1 over one round of the
  /// four legs, and round again without a jump. [way] is 1 to the right.
  static ForestPose crawling(
    double t, {
    double way = 1,
    ForestMood mood = ForestMood.plain,
  }) => ForestPose(
    floor: ForestFloor.cow,
    turn: way,
    gait: t - t.floorToDouble(),
    headTilt: 0.05 * math.sin(2 * math.pi * t),
    headDrop: 0.025 * math.cos(4 * math.pi * t),
    mood: mood,
  );

  /// Walking, or running when [fast], seen from the side: [t] goes from 0 to 1
  /// over two steps and round again without a jump. [way] is 1 to the right.
  static ForestPose stride(
    double t, {
    bool fast = false,
    double way = 1,
    ForestMood mood = ForestMood.plain,
  }) {
    final a = 2 * math.pi * t;
    final near = -math.cos(a); // the arm goes against the leg on its side
    Offset hand(double swing) => fast
        ? Offset(0.04 + 0.56 * swing, -0.84 - 0.12 * swing)
        : Offset(0.06 + 0.4 * swing, -0.52 - 0.1 * swing.abs());
    return ForestPose(
      stepping: true,
      gait: t - t.floorToDouble(),
      fast: fast,
      turn: way,
      handL: hand(near),
      handR: hand(-near),
      lean: fast ? 0.12 : 0.03,
      hop: fast ? 0.05 + 0.09 * (1 - math.cos(2 * a - 0.6)) : 0,
      headTilt: (fast ? 0.03 : 0.04) * math.sin(a),
      mood: mood,
    );
  }
}

enum _Tail {
  none,
  striped,
  spotted,
  thin,
  bushy,
  ringed,
  puff,
  flowing,
  feathers,
}

/// What a friend has at the end of a leg.
enum _Feet { paws, hooves, cloven, fins, claws }

/// What a friend carries on the back.
enum _Back { none, wings, humps, shoulder, fan }

enum _Marks { none, stripes, rosettes, band, dorsal, scallops, bars }

/// One friend's colours, build and markings.
class _Coat {
  const _Coat({
    required this.torso,
    required this.belly,
    required this.limb,
    required this.edge,
    required this.paw,
    required this.pad,
    required this.eye,
    required this.lid,
    this.lidSize = 0.1,
    this.lash = _ink,
    this.width = 1.22,
    this.arm = 0.3,
    this.leg = 0.4,
    this.lift = 0,
    this.nails = false,
    this.socks = false,
    this.plainSoles = false,
    this.goesBehind = false,
    this.marks = _Marks.none,
    this.tail = _Tail.none,
    this.tip = _ink,
    this.feet = _Feet.paws,
    this.back = _Back.none,
    this.fluff,
    this.floats = false,
    this.flippers = false,
    this.shines = false,
    this.headScale = 1,
    this.lashWidth = 0.11,
    this.profile,
  });

  final Color torso, belly, limb, edge, paw, pad, lid, lash, tip;

  /// Where the right eye is on the face, for closing it.
  final Offset eye;
  final double lidSize, width, arm, leg;

  /// Raises a head with a long chin or a mane, so the body still shows.
  final double lift;

  final bool nails, socks, plainSoles, goesBehind;
  final _Marks marks;
  final _Tail tail;
  final _Feet feet;
  final _Back back;

  /// A second tone for a woolly outline.
  final Color? fluff;

  /// Goes a little above the ground when walking.
  final bool floats;

  /// Smooth flippers rather than feathered wings.
  final bool flippers;

  /// Metallic plumage, drawn in forest_monal.dart.
  final bool shines;

  final double headScale, lashWidth;

  /// For a friend whose face is drawn from the side.
  final _Profile? profile;

  /// The same with a few things changed.
  _Coat like({
    Color? torso,
    Color? belly,
    Color? limb,
    Color? edge,
    Color? paw,
    Color? lid,
    Color? tip,
    double? lift,
    _Back? back,
    bool? shines,
    _Marks? marks,
    Color? fluff,
  }) => _Coat(
    torso: torso ?? this.torso,
    belly: belly ?? this.belly,
    limb: limb ?? this.limb,
    edge: edge ?? this.edge,
    paw: paw ?? this.paw,
    pad: pad,
    eye: eye,
    lid: lid ?? this.lid,
    lidSize: lidSize,
    lash: lash,
    width: width,
    arm: arm,
    leg: leg,
    lift: lift ?? this.lift,
    nails: nails,
    socks: socks,
    plainSoles: plainSoles,
    goesBehind: goesBehind,
    marks: marks ?? this.marks,
    tail: tail,
    tip: tip ?? this.tip,
    feet: feet,
    back: back ?? this.back,
    fluff: this.fluff == null ? null : fluff ?? this.fluff,
    floats: floats,
    flippers: flippers,
    shines: shines ?? this.shines,
    headScale: headScale,
    lashWidth: lashWidth,
    profile: profile,
  );

  /// Sora, Vesna and Thalassa. Danphe from the front is built like the others.
  bool get drawnSideOn => feet == _Feet.fins || profile != null;

  bool get sideFace => !_front && drawnSideOn;

  /// Sora's or Vesna's small round face, from the front.
  bool get smallFace => _front && profile != null;

  bool get hoofed => feet == _Feet.hooves || feet == _Feet.cloven;
}

/// How a long-necked bird is put together, seen facing right.
class _Profile {
  const _Profile({
    required this.neck,
    required this.body,
    required this.size,
    this.tilt = -0.25,
    this.drop = 0.5,
    this.leg = 0.09,
  });

  /// How far the head sits forward, so that the neck meets the body.
  final double neck;
  final Offset body;
  final Size size;
  final double tilt;

  /// How far everything comes down when sitting.
  final double drop;
  final double leg;
}

/// The bodies of all the friends but Milo the monkey, who is resting.
const _coats = {
  ForestAnimal.tiger: _Coat(
    torso: Color(0xFFF0A24A),
    belly: Color(0xFFFFF1DA),
    limb: Color(0xFFF0A24A),
    edge: Color(0xFFD98835),
    paw: Color(0xFFFFF1DA),
    pad: Color(0xFFF2B09A),
    eye: Offset(0.31, -0.06),
    lid: Color(0xFFF0A24A),
    width: 1.08,
    tail: _Tail.striped,
    marks: _Marks.stripes,
  ),
  ForestAnimal.elephant: _Coat(
    torso: Color(0xFF9DAAB8),
    belly: Color(0xFFB9C4CF),
    limb: Color(0xFF9DAAB8),
    edge: Color(0xFF7F8D9C),
    paw: Color(0xFF9DAAB8),
    pad: Color(0xFFF2B7B7),
    eye: Offset(0.31, -0.14),
    lid: Color(0xFF9DAAB8),
    leg: 0.46,
    nails: true,
    goesBehind: true,
    tail: _Tail.thin,
    tip: Color(0xFF5C6875),
  ),
  ForestAnimal.panda: _Coat(
    torso: Color(0xFFFBF7EF),
    belly: Color(0xFFFBF7EF),
    limb: Color(0xFF2F2F33),
    edge: Color(0xFF4A4A51),
    paw: Color(0xFF2F2F33),
    pad: Color(0xFF8A7F82),
    eye: Offset(0.42, 0),
    lid: Color(0xFF2F2F33),
    lidSize: 0.16,
    lash: Color(0xFFFBF7EF),
    marks: _Marks.band,
  ),
  ForestAnimal.lion: _Coat(
    torso: Color(0xFFF2C06B),
    belly: Color(0xFFFFF0CF),
    limb: Color(0xFFF2C06B),
    edge: Color(0xFFD6A04C),
    paw: Color(0xFFFFF0CF),
    pad: Color(0xFFF2B09A),
    eye: Offset(0.25, -0.1),
    lid: Color(0xFFF2C06B),
    width: 1.14,
    lift: 0.1,
    tail: _Tail.thin,
    tip: Color(0xFFB7692E),
  ),
  ForestAnimal.bear: _Coat(
    torso: Color(0xFF9A6A47),
    belly: Color(0xFFE2C39A),
    limb: Color(0xFF9A6A47),
    edge: Color(0xFF7D5336),
    paw: Color(0xFF9A6A47),
    pad: Color(0xFFE2C39A),
    eye: Offset(0.29, -0.1),
    lid: Color(0xFF9A6A47),
    width: 1.26,
  ),
  ForestAnimal.hippo: _Coat(
    torso: Color(0xFF9AA3C4),
    belly: Color(0xFFD2D7EA),
    limb: Color(0xFF9AA3C4),
    edge: Color(0xFF7C86AA),
    paw: Color(0xFF9AA3C4),
    pad: Color(0xFFF2B9C8),
    eye: Offset(0.36, -0.36),
    lid: Color(0xFF9AA3C4),
    lidSize: 0.14,
    width: 1.36,
    leg: 0.46,
    nails: true,
    lift: 0.05,
    tail: _Tail.thin,
    tip: Color(0xFF6E779B),
  ),
  ForestAnimal.fox: _Coat(
    torso: Color(0xFFEE8A3C),
    belly: Color(0xFFFFF2DE),
    limb: Color(0xFFEE8A3C),
    edge: Color(0xFFCC6F28),
    paw: Color(0xFF4B3A33),
    pad: Color(0xFFA88A7E),
    eye: Offset(0.42, -0.1),
    lid: Color(0xFFEE8A3C),
    width: 1.04,
    lift: 0.18,
    socks: true,
    tail: _Tail.bushy,
    tip: Color(0xFFFFF2DE),
  ),
  ForestAnimal.redPanda: _Coat(
    torso: Color(0xFFC2532F),
    belly: Color(0xFF3B2A28),
    limb: Color(0xFF3B2A28),
    edge: Color(0xFF5A4541),
    paw: Color(0xFF3B2A28),
    pad: Color(0xFF9A7A72),
    eye: Offset(0.29, -0.1),
    lid: Color(0xFFC2532F),
    tail: _Tail.ringed,
    tip: Color(0xFFE39A6B),
  ),
  ForestAnimal.polarBear: _Coat(
    torso: Color(0xFFF6F8FC),
    belly: Color(0xFFFFFFFF),
    limb: Color(0xFFF6F8FC),
    edge: Color(0xFFBFCDDF),
    paw: Color(0xFFF6F8FC),
    pad: Color(0xFF8E97A6),
    eye: Offset(0.3, -0.1),
    lid: Color(0xFFF6F8FC),
    width: 1.28,
  ),
  ForestAnimal.koala: _Coat(
    torso: Color(0xFF9EA3AA),
    belly: Color(0xFFD3D4D6),
    limb: Color(0xFF9EA3AA),
    edge: Color(0xFF80858D),
    paw: Color(0xFF9EA3AA),
    pad: Color(0xFF5A565B),
    eye: Offset(0.3, -0.12),
    lid: Color(0xFF9EA3AA),
    goesBehind: true,
  ),
  ForestAnimal.orangutan: _Coat(
    torso: Color(0xFFC9682D),
    belly: Color(0xFFE08A45),
    limb: Color(0xFFC9682D),
    edge: Color(0xFFA94F1E),
    paw: Color(0xFFE6B488),
    pad: Color(0xFFD59A68),
    eye: Offset(0.25, -0.1),
    lid: Color(0xFFE6B488),
    plainSoles: true,
    width: 1.26,
    arm: 0.33,
    lift: 0.06,
  ),
  ForestAnimal.gorilla: _Coat(
    torso: Color(0xFF3F3F49),
    belly: Color(0xFF6B6672),
    limb: Color(0xFF3F3F49),
    edge: Color(0xFF5E5E6B),
    paw: Color(0xFF6B6672),
    pad: Color(0xFF8C848E),
    eye: Offset(0.23, -0.05),
    lid: Color(0xFF3F3F49),
    lash: Color(0xFFD8D2DA),
    plainSoles: true,
    width: 1.38,
    arm: 0.37,
    leg: 0.44,
  ),
  ForestAnimal.capybara: _Coat(
    torso: Color(0xFFA67B50),
    belly: Color(0xFFCDA97E),
    limb: Color(0xFFA67B50),
    edge: Color(0xFF8A6340),
    paw: Color(0xFF8A6340),
    pad: Color(0xFFCDA97E),
    eye: Offset(0.43, -0.14),
    lid: Color(0xFFA67B50),
    width: 1.34,
  ),
  ForestAnimal.jaguar: _Coat(
    torso: Color(0xFFE8B24E),
    belly: Color(0xFFFFF1D6),
    limb: Color(0xFFE8B24E),
    edge: Color(0xFFC9923A),
    paw: Color(0xFFFFF1D6),
    pad: Color(0xFFF2B09A),
    eye: Offset(0.32, -0.06),
    lid: Color(0xFFE8B24E),
    width: 1.14,
    tail: _Tail.spotted,
    tip: Color(0xFF4A3322),
    marks: _Marks.rosettes,
  ),
  ForestAnimal.wolf: _Coat(
    torso: Color(0xFF8B949B),
    belly: Color(0xFFE9E3D6),
    limb: Color(0xFF8B949B),
    edge: Color(0xFF6B747B),
    paw: Color(0xFFE9E3D6),
    pad: Color(0xFF5C646B),
    eye: Offset(0.32, -0.22),
    lid: Color(0xFF5C646B),
    lidSize: 0.15,
    lift: 0.22,
    tail: _Tail.bushy,
    tip: Color(0xFF5C646B),
  ),
  ForestAnimal.llama: _Coat(
    torso: Color(0xFFEAD9BE),
    belly: Color(0xFFF7EEDC),
    limb: Color(0xFFEAD9BE),
    edge: Color(0xFFC8AE86),
    paw: Color(0xFF8A6F52),
    pad: Color(0xFFC8AE86),
    eye: Offset(0.31, -0.14),
    lid: Color(0xFFEAD9BE),
    width: 1.12,
    arm: 0.28,
    leg: 0.34,
    lift: 0.1,
    feet: _Feet.cloven,
    fluff: Color(0xFFF3E7D2),
    tail: _Tail.puff,
  ),
  ForestAnimal.horse: _Coat(
    torso: Color(0xFFE2B462),
    belly: Color(0xFFF6E2BC),
    limb: Color(0xFFE2B462),
    edge: Color(0xFFC2934A),
    paw: Color(0xFF7A5238),
    pad: Color(0xFFC2934A),
    eye: Offset(0.46, -0.1),
    lid: Color(0xFFE2B462),
    width: 1.1,
    arm: 0.28,
    leg: 0.36,
    lift: 0.26,
    feet: _Feet.hooves,
    back: _Back.wings,
    tail: _Tail.flowing,
    tip: Color(0xFFFFF0D2),
    floats: true,
  ),
  ForestAnimal.camel: _Coat(
    torso: Color(0xFF8E6B46),
    belly: Color(0xFFB48B5C),
    limb: Color(0xFF8E6B46),
    edge: Color(0xFF6D4F33),
    paw: Color(0xFF4F3A28),
    pad: Color(0xFF6D4F33),
    eye: Offset(0.34, -0.12),
    lid: Color(0xFFCDA672),
    width: 1.22,
    arm: 0.31,
    leg: 0.38,
    lift: 0.36,
    feet: _Feet.cloven,
    back: _Back.humps,
    fluff: Color(0xFF7D5C3C),
    tail: _Tail.thin,
    tip: Color(0xFF6D4F33),
  ),
  ForestAnimal.onager: _Coat(
    torso: Color(0xFFCFA070),
    belly: Color(0xFFF6EAD3),
    limb: Color(0xFFCFA070),
    edge: Color(0xFFA67B4E),
    paw: Color(0xFF5A4030),
    pad: Color(0xFFA67B4E),
    eye: Offset(0.3, -0.12),
    lid: Color(0xFFF6EAD3),
    width: 1.1,
    arm: 0.28,
    leg: 0.35,
    lift: 0.24,
    feet: _Feet.hooves,
    marks: _Marks.dorsal,
    tail: _Tail.thin,
    tip: Color(0xFF6E4E34),
  ),
  ForestAnimal.bison: _Coat(
    torso: Color(0xFF8A6A4A),
    belly: Color(0xFF8A6A4A),
    limb: Color(0xFF5B3E2A),
    edge: Color(0xFF3F2B1E),
    paw: Color(0xFF2E211A),
    pad: Color(0xFF3F2B1E),
    eye: Offset(0.31, -0.1),
    lid: Color(0xFF8A6A4A),
    width: 1.42,
    arm: 0.35,
    leg: 0.42,
    lift: 0.34,
    feet: _Feet.cloven,
    back: _Back.shoulder,
    marks: _Marks.band,
    tail: _Tail.thin,
    tip: Color(0xFF3F2B1E),
  ),
  ForestAnimal.dolphin: _Coat(
    torso: Color(0xFF6FA2C8),
    belly: Color(0xFFEAF3F8),
    limb: Color(0xFF5887AF),
    edge: Color(0xFF4A7699),
    paw: Color(0xFF5887AF),
    pad: Color(0xFF4A7699),
    eye: Offset(0.163, -0.032),
    lid: Color(0xFF6FA2C8),
    lidSize: 0.125,
    feet: _Feet.fins,
    floats: true,
  ),
  ForestAnimal.peacock: _Coat(
    torso: Color(0xFF2873B3),
    belly: Color(0xFF2873B3),
    limb: Color(0xFF2F80C8),
    edge: Color(0xFF1F5C94),
    paw: Color(0xFF63C3EA),
    pad: Color(0xFFE8B84A),
    eye: Offset(0.26, 0.07),
    lid: Color(0xFF2F80C8),
    feet: _Feet.claws,
    lidSize: 0.165,
    width: 1.14,
    lift: 0.16,
    headScale: 1.3,
    back: _Back.fan,
    goesBehind: true,
  ),
  ForestAnimal.owl: _Coat(
    torso: Color(0xFF6C4F73),
    belly: Color(0xFFEBDDBF),
    limb: Color(0xFF6C4F73),
    edge: Color(0xFF4E3A56),
    paw: Color(0xFF8E7196),
    pad: Color(0xFFE59A3A),
    eye: Offset(0.38, -0.02),
    lid: Color(0xFFEBDDBF),
    feet: _Feet.claws,
    lidSize: 0.365,
    lashWidth: 0.2,
    width: 1.3,
    lift: 0.12,
    headScale: 0.88,
    marks: _Marks.scallops,
    tail: _Tail.feathers,
    tip: Color(0xFF5A4161),
  ),
  ForestAnimal.kiwi: _Coat(
    torso: Color(0xFF8C6B44),
    belly: Color(0xFFB18C5C),
    limb: Color(0xFF8C6B44),
    edge: Color(0xFF6C5032),
    paw: Color(0xFFA9875A),
    pad: Color(0xFFD8BC86),
    eye: Offset(0.31, -0.12),
    lid: Color(0xFFB18C5C),
    feet: _Feet.claws,
    width: 1.26,
    arm: 0.22,
    lift: 0.14,
    fluff: Color(0xFF7B5D3A),
  ),
  ForestAnimal.penguin: _Coat(
    torso: Color(0xFF2B2E3A),
    belly: Color(0xFFFAFAF7),
    limb: Color(0xFF2B2E3A),
    edge: Color(0xFF4A4F62),
    paw: Color(0xFF2B2E3A),
    pad: Color(0xFFF2A23C),
    eye: Offset(0.25, -0.1),
    lid: Color(0xFFFAFAF7),
    feet: _Feet.claws,
    width: 1.3,
    lift: 0.04,
    flippers: true,
  ),
  ForestAnimal.falcon: _Coat(
    torso: Color(0xFF627086),
    belly: Color(0xFFF5ECDD),
    limb: Color(0xFF627086),
    edge: Color(0xFF465266),
    paw: Color(0xFF465266),
    pad: Color(0xFFF1CA4F),
    eye: Offset(0.31, -0.1),
    lid: Color(0xFFF5ECDD),
    feet: _Feet.claws,
    lidSize: 0.16,
    width: 1.18,
    lift: 0.16,
    marks: _Marks.bars,
    tail: _Tail.feathers,
    tip: Color(0xFF465266),
  ),
  ForestAnimal.crane: _Coat(
    torso: Color(0xFFFBFBF8),
    belly: Color(0xFFFFFFFF),
    limb: Color(0xFFFBFBF8),
    edge: Color(0xFFC3CAD3),
    paw: Color(0xFF2E2D33),
    pad: Color(0xFF5F5D66),
    eye: Offset(-0.304, -0.348),
    lid: Color(0xFFFBFBF8),
    feet: _Feet.claws,
    lidSize: 0.085,
    lashWidth: 0.08,
    lift: 0.36,
    headScale: 1.15,
    goesBehind: true,
    tip: Color(0xFF2E2D33),
    profile: _Profile(
      neck: 0.32,
      body: Offset(-0.14, -1.0),
      size: Size(1.2, 0.82),
    ),
  ),
  ForestAnimal.stork: _Coat(
    torso: Color(0xFFFBFBF8),
    belly: Color(0xFFFFFFFF),
    limb: Color(0xFFFBFBF8),
    edge: Color(0xFFC3CAD3),
    paw: Color(0xFF2E2D33),
    pad: Color(0xFFE0523A),
    eye: Offset(-0.164, -0.352),
    lid: Color(0xFFFBFBF8),
    feet: _Feet.claws,
    lidSize: 0.09,
    lashWidth: 0.08,
    lift: 0.44,
    goesBehind: true,
    tip: Color(0xFFFBFBF8),
    profile: _Profile(
      neck: 0.36,
      body: Offset(-0.34, -1.0),
      size: Size(1.16, 0.84),
    ),
  ),
  ForestAnimal.monal: _Coat(
    torso: Color(0xFF6A55D6),
    belly: Color(0xFF453A9E),
    limb: Color(0xFF3F7FE0),
    edge: Color(0xFF2F62B8),
    paw: Color(0xFF2FA8A0),
    pad: Color(0xFFC9B48C),
    eye: Offset(-0.007, -0.293),
    lid: Color(0xFF3F7FE0),
    feet: _Feet.claws,
    lidSize: 0.135,
    lashWidth: 0.08,
    lift: 0.06,
    headScale: 1.2,
    goesBehind: true,
    shines: true,
    tip: Color(0xFFC77B3A),
    profile: _Profile(
      neck: 0.26,
      body: Offset(-0.1, -0.885),
      size: Size(1.36, 0.99),
      tilt: -0.2,
      drop: 0.28,
      leg: 0.12,
    ),
  ),
};

/// Danphe seen from the front. The body is built like the other upright birds.
const _monalFrontCoat = _Coat(
  torso: Color(0xFF6A55D6),
  belly: Color(0xFF453A9E),
  limb: Color(0xFF3F7FE0),
  edge: Color(0xFF2F62B8),
  paw: Color(0xFF2FA8A0),
  pad: Color(0xFFC9B48C),
  eye: Offset(0.202, -0.276),
  lid: Color(0xFF3F7FE0),
  feet: _Feet.claws,
  lidSize: 0.135,
  lashWidth: 0.08,
  lift: 0.06,
  headScale: 1.2,
  goesBehind: true,
  shines: true,
  tail: _Tail.feathers,
  tip: Color(0xFFC77B3A),
);

bool _front = false;

T _facingFront<T>(T Function() draw) {
  _front = true;
  try {
    return draw();
  } finally {
    _front = false;
  }
}

bool hasForestBody(ForestAnimal animal) => _coats.containsKey(animal);

/// The middle of the face, for placing speech bubbles and the like.
Offset forestHeadAt(
  Offset ground,
  double radius,
  ForestPose pose, {
  ForestAnimal? animal,
  bool baby = false,
}) {
  if (baby && !_small) {
    return _asBaby(
      () => forestHeadAt(ground, radius * _babySize, pose, animal: animal),
    );
  }
  if (_turnsToFront(animal, pose)) {
    return _facingFront(
      () => forestHeadAt(ground, radius, pose, animal: animal, baby: baby),
    );
  }
  final coat = _coats.containsKey(animal) ? _coatOf(animal!) : null;
  final at = coat == null
      ? Offset(pose.headShift, pose.headY)
      : _headAt(coat, pose);
  final x = at.dx * radius, y = at.dy * radius;
  final c = math.cos(pose.lean), s = math.sin(pose.lean);
  return ground + Offset(x * c - y * s, x * s + y * c);
}

Offset _headAt(_Coat coat, ForestPose pose) {
  final side = coat.profile;
  // a long-necked bird comes down by the length of the legs
  final drop = side != null && pose.sitting
      ? side.drop - (ForestPose.sit.headY - ForestPose.stand.headY)
      : 0.0;
  return Offset(
    pose.headShift + (side == null ? 0 : side.neck * _facing(pose)),
    pose.headY - coat.lift + drop + pose.headDrop,
  );
}

/// Draws a whole friend standing at [ground]. [happy] closes the eyes in a
/// smile; [held] draws something, in head units, under the paws. A [baby] is
/// drawn to the same scale as a grown-up of this [radius], so much smaller.
void paintForestFriend(
  Canvas canvas,
  ForestAnimal animal,
  Offset ground,
  double radius, {
  bool special = false,
  ForestPose pose = ForestPose.stand,
  bool happy = false,
  void Function(Canvas canvas)? held,
  bool baby = false,
}) {
  if (baby && !_small) {
    return _asBaby(
      () => paintForestFriend(
        canvas,
        animal,
        ground,
        radius * _babySize,
        special: special,
        pose: pose,
        happy: happy,
        held: held,
      ),
    );
  }
  if (_turnsToFront(animal, pose)) {
    return _facingFront(
      () => paintForestFriend(
        canvas,
        animal,
        ground,
        radius,
        special: special,
        pose: pose,
        happy: happy,
        held: held,
        baby: baby,
      ),
    );
  }
  final coat = _coatOf(animal);
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  pose = _fitted(coat, pose);
  if (pose.floor != ForestFloor.none) {
    _onFloor(canvas, animal, coat, pose, special: special, happy: happy);
    canvas.restore();
    return;
  }
  _shadow(canvas);
  void behind() {
    if (!pose.armsBehind) return;
    _arm(canvas, coat, -1, pose.handL, pose);
    _arm(canvas, coat, 1, pose.handR, pose);
  }

  if (pose.hop != 0) canvas.translate(0, -pose.hop);
  if (pose.stepping) {
    _stepping(canvas, animal, coat, pose, special: special, happy: happy);
    canvas.restore();
    return;
  }
  canvas.rotate(pose.lean);
  if (coat.floats && pose.footR.dy < -0.2) canvas.translate(0, -0.2);
  if (coat.feet == _Feet.fins) {
    (_front ? _finnedFront : _finned)(
      canvas,
      animal,
      coat,
      pose,
      happy: happy,
      held: held,
    );
    canvas.restore();
    return;
  }

  if (coat.profile != null) {
    (_front ? _longNeckedFront : _longNecked)(
      canvas,
      animal,
      coat,
      pose,
      happy: happy,
      held: held,
    );
    canvas.restore();
    return;
  }

  canvas.save();
  if (pose.tailLeft) canvas.scale(-1, 1);
  _tail(canvas, _furOf(animal), pose);
  canvas.restore();
  if (pose.turn != 0) {
    _sideBody(canvas, coat, pose);
  } else {
    _onBack(canvas, coat, pose);
    if (!pose.sitting) {
      if (!pose.treeLeg) _leg(canvas, coat, -1, pose.footL);
      _leg(canvas, coat, 1, pose.footR);
    }
    behind();
    _torso(canvas, coat, pose.torsoY);
    if (pose.treeLeg) _treeLeg(canvas, coat);
  }
  if (pose.kneesUp) {
    _knees(canvas, coat);
  } else if (pose.sitting && pose.crossed) {
    _crossedLegs(canvas, coat);
  } else if (pose.sitting && pose.dangle != null && coat.feet != _Feet.claws) {
    _hangingLeg(canvas, coat, -1, pose.dangle!);
    _hangingLeg(canvas, coat, 1, -pose.dangle!);
  } else if (pose.sitting) {
    _sole(canvas, coat, -1);
    _sole(canvas, coat, 1);
  }

  // a raised arm goes over the cheek or ear, a lowered one tucks under the chin
  // (Danphe's neck feathers lie over the shoulders of a wing held out wide)
  bool raised(Offset hand) =>
      pose.armsInFront ||
      hand.dy < pose.headY + 0.75 && !(_front && hand.dx.abs() > 0.8);
  final raisedL = raised(pose.handL), raisedR = raised(pose.handR);
  if (held == null && !pose.armsBehind) {
    if (!raisedL) _arm(canvas, coat, -1, pose.handL, pose);
    if (!raisedR) _arm(canvas, coat, 1, pose.handR, pose);
  }

  _head(canvas, animal, pose, special: special, happy: happy);

  if (held != null) held(canvas);
  if (raisedL || held != null) {
    _arm(canvas, coat, -1, pose.handL, pose);
  }
  if (raisedR || held != null) {
    _arm(canvas, coat, 1, pose.handR, pose);
  }
  canvas.restore();
}

void _head(
  Canvas canvas,
  ForestAnimal animal,
  ForestPose pose, {
  required bool special,
  required bool happy,
}) {
  canvas.save();
  final coat = _coatOf(animal), at = _headAt(coat, pose);
  final neck =
      coat.profile != null ||
      _front && animal == ForestAnimal.monal ||
      animal == ForestAnimal.peacock;
  if (!neck) _aroundNeck(canvas, animal, coat, at);
  canvas.translate(at.dx, at.dy + 0.6);
  canvas.rotate(pose.headTilt);
  canvas.translate(0, -0.6);
  canvas.scale(
    coat.headScale * (coat.sideFace ? _facing(pose) : 1),
    coat.headScale,
  );
  paintAnimalHead(
    canvas,
    animal,
    Offset.zero,
    1,
    special: special,
    holding: false,
    young: _small,
    parent: _small ? null : _parent,
    front: _front,
    mouth: switch (pose.mood) {
      ForestMood.wide ||
      ForestMood.yawn ||
      ForestMood.crying => AnimalMouth.open,
      ForestMood.laugh => AnimalMouth.laugh,
      ForestMood.sad ||
      ForestMood.cross ||
      ForestMood.teary => AnimalMouth.frown,
      _ => AnimalMouth.smile,
    },
  );
  if (pose.mood == ForestMood.wide ||
      pose.mood == ForestMood.sad ||
      pose.mood == ForestMood.thinking ||
      pose.mood == ForestMood.gazing) {
    _feeling(canvas, coat, special, pose.mood);
  } else if (pose.mood == ForestMood.shy ||
      pose.mood == ForestMood.cross ||
      pose.mood == ForestMood.teary ||
      pose.mood == ForestMood.crying) {
    _strongFeeling(canvas, coat, special, pose.mood);
  } else if (happy ||
      pose.mood == ForestMood.happy ||
      pose.mood == ForestMood.laugh) {
    _happyEyes(canvas, coat, special);
  } else if (pose.calm || pose.mood == ForestMood.yawn) {
    _happyEyes(canvas, coat, special, calm: true);
  }
  if (neck) _aroundLongNeck(canvas, animal);
  _onHead(canvas, animal, coat, special);
  _motherly(canvas, animal, coat, special);
  _elderly(canvas, animal, coat, special);
  canvas.restore();
}

void _shadow(Canvas canvas) {
  if (_floating) return;
  canvas.drawOval(
    Rect.fromCenter(center: Offset.zero, width: 1.5, height: 0.24),
    Paint()
      ..color = const Color(0x40000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.06),
  );
}

/// Two friends side by side with their arms around each other. [ground] is the
/// point between them.
void paintForestHug(
  Canvas canvas,
  ForestAnimal left,
  ForestAnimal right,
  Offset ground,
  double radius, {
  bool leftSpecial = false,
  bool rightSpecial = false,
}) {
  const gap = 0.62;
  final pair = [(right, rightSpecial, 1.0), (left, leftSpecial, -1.0)];
  // big ears, beaks and fans go behind the other face, not over it
  final order = _coatOf(left).goesBehind ? pair.reversed : pair;
  // the bodies face each other while the faces look out
  final beaks = _coatOf(left).profile != null && _coatOf(right).profile != null;
  ForestPose pose(double s) => ForestPose(
    turn: -s,
    tailLeft: s < 0,
    headShift: s * 0.32,
    // two long beaks point up and meet, as storks do when they greet
    headTilt: s * (beaks ? 0.32 : -0.1),
  );
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.scale(radius);
  for (final (animal, special, s) in order) {
    canvas.save();
    canvas.translate(s * gap, 0);
    _shadow(canvas);
    canvas.save();
    if (s < 0) canvas.scale(-1, 1);
    _tail(canvas, _coatOf(animal), pose(s));
    canvas.restore();
    if (_coatOf(animal).feet == _Feet.fins) {
      _finnedBody(canvas, _coatOf(animal), pose(s));
    } else if (_coatOf(animal).profile != null) {
      // the neck runs down into the body, so the head is drawn first
      _head(canvas, animal, pose(s), special: special, happy: true);
      _longNeckedBody(canvas, _coatOf(animal), pose(s));
    } else {
      _sideBody(canvas, _coatOf(animal), pose(s));
    }
    canvas.restore();
  }
  // each shows the near arm, from the shoulder to the other's side; the
  // shoulders tuck in under the chins
  for (final (animal, s, y) in [(right, 1.0, -0.66), (left, -1.0, -0.86)]) {
    _limb(
      canvas,
      _coatOf(animal),
      Offset(s * (gap + 0.06), -1.0),
      Offset(s * (gap - 0.12), y + 0.08),
      Offset(-s * 0.2, y),
      joined: true,
    );
  }
  for (final (animal, special, s) in order) {
    if (_coatOf(animal).profile != null) continue;
    canvas.save();
    canvas.translate(s * gap, 0);
    _head(canvas, animal, pose(s), special: special, happy: true);
    canvas.restore();
  }
  canvas.restore();
}

/// A bamboo shoot with three leaves, the third one a little greener.
void paintBamboo(Canvas canvas, Offset from, Offset to, {double width = 0.11}) {
  final line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(
    from,
    to,
    line
      ..strokeWidth = width
      ..color = const Color(0xFF7FB06A),
  );
  final along = to - from;
  final side = Offset(-along.dy, along.dx) / along.distance;
  for (final t in [0.3, 0.6, 0.85]) {
    final at = from + along * t;
    canvas.drawLine(
      at - side * width * 0.5,
      at + side * width * 0.5,
      line
        ..strokeWidth = width * 0.25
        ..color = const Color(0xFF5E9050),
    );
  }
  final angle = along.direction;
  for (final (t, turn, colour) in [
    (0.75, 0.8, const Color(0xFF8FBF73)),
    (0.92, -0.75, const Color(0xFF8FBF73)),
    (1.0, 0.1, const Color(0xFF4FA646)),
  ]) {
    final at = from + along * t;
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle + turn);
    final l = width * 4.2, w = width * 0.85;
    canvas.drawPath(
      Path()
        ..quadraticBezierTo(l * 0.4, -w, l, 0)
        ..quadraticBezierTo(l * 0.4, w, 0, 0),
      Paint()..color = colour,
    );
    canvas.restore();
  }
}

/// Thalassa and the long-necked birds are always in profile. Each looks the way they point or turn, and
/// waves with the flipper behind them, clear of the beak.
double _facing(ForestPose pose) => pose.face != null
    ? pose.face!
    : pose.turn != 0
    ? pose.turn
    : pose.handL.dx < -1 && pose.handR.dx < 1 ||
          pose.handR.dy < -1.3 && pose.handL.dy > -1.3
    ? -1
    : 1;

/// A crane, a stork or a monal: a small head on a long neck.
void _longNecked(
  Canvas canvas,
  ForestAnimal animal,
  _Coat coat,
  ForestPose pose, {
  required bool happy,
  void Function(Canvas canvas)? held,
}) {
  final face = _facing(pose), side = coat.profile!;
  final near = face > 0 ? pose.handL : Offset(-pose.handR.dx, pose.handR.dy);
  final far = face > 0 ? pose.handR : Offset(-pose.handL.dx, pose.handL.dy);
  final down = Offset(0, pose.sitting ? side.drop : 0);
  void wing(Offset from, Offset to) {
    canvas.save();
    canvas.scale(face, 1);
    final out = to.dx < from.dx ? -0.06 : 0.06;
    _wing(
      canvas,
      coat,
      from,
      Offset.lerp(from, to, 0.5)! + Offset(out, 0.1),
      to,
    );
    canvas.restore();
  }

  final nearAt = side.body + down + const Offset(0.1, -0.12);
  final farAt = side.body + down + const Offset(0.36, -0.14);
  // at rest the near wing lies folded along the back, and the other is hidden
  // behind the body; both unfold smoothly from there
  double lifted(Offset hand) {
    final t = ((-0.68 - hand.dy) / 0.35).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  final rest = side.body + down + Offset(-side.size.width * 0.36, 0.14);
  if (held == null && lifted(far) > 0) {
    // it grows out from behind the body
    canvas.save();
    canvas.translate(farAt.dx * face, farAt.dy);
    canvas.scale(lifted(far));
    canvas.translate(-farAt.dx * face, -farAt.dy);
    wing(farAt, far);
    canvas.restore();
  }
  // the neck runs down into the body
  _head(canvas, animal, pose, special: false, happy: happy);
  _longNeckedBody(canvas, coat, pose);
  if (held != null) {
    canvas.save();
    canvas.scale(face, 1);
    held(canvas);
    canvas.restore();
  }
  // what is held rests on the tip of the near wing, out in front
  wing(
    nearAt,
    held != null
        ? const Offset(0.5, -0.86) + down
        : near.dx < 0
        ? Offset.lerp(rest, near, lifted(near))!
        : near,
  );
}

void _longNeckedBody(
  Canvas canvas,
  _Coat coat,
  ForestPose pose, {
  bool legs = true,
}) {
  final side = coat.profile!;
  canvas.save();
  canvas.scale(_facing(pose), 1);
  canvas.skew(-pose.headShift * _facing(pose) / -pose.headY, 0);
  final middle = side.body + Offset(0, pose.sitting ? side.drop : 0);
  final bottom = middle.dy + side.size.height * 0.4;
  if (!legs) {
    // they are drawn elsewhere, as when flying
  } else if (pose.sitting) {
    for (final x in [0.1, 0.36]) {
      _claw(canvas, coat, Offset(middle.dx + x, -0.1), ahead: 1);
    }
  } else if (pose.gait != null) {
    for (final (x, p) in [(0.16, 0.5), (-0.1, 0.0)]) {
      final hip = Offset(middle.dx + x, bottom);
      final (at, _) = _stepAt(pose.gait! + p, pose.fast);
      final foot = Offset(middle.dx + 0.03 + at.dx * 0.8, at.dy);
      final knee = Offset(
        (hip.dx + foot.dx) / 2 + 0.1 - (at.dy + 0.1) * 0.5,
        (hip.dy + foot.dy) / 2,
      );
      final path = Path()
        ..moveTo(hip.dx, hip.dy)
        ..quadraticBezierTo(knee.dx, knee.dy, foot.dx, foot.dy);
      if (coat.shines) {
        _shank(canvas, path, side.leg);
        _talons(canvas, foot, ahead: 1);
        _thigh(canvas, hip, Offset.lerp(knee, foot, 0.4)!, far: p > 0);
        continue;
      }
      canvas.drawPath(path, _stroke(coat.pad, side.leg));
      _claw(canvas, coat, foot, ahead: 1);
    }
  } else if (coat.shines) {
    _shiningLegs(canvas, middle, bottom, side.leg, pose.footR.dy < -0.2);
  } else {
    final lifted = pose.footR.dy < -0.2;
    final leg = _stroke(coat.pad, side.leg);
    final hip = Offset(middle.dx + 0.16, bottom);
    if (lifted) {
      // one long leg tucked up, as cranes and storks like to stand
      final knee = Offset(hip.dx + 0.3, bottom + 0.2);
      final foot = Offset(hip.dx + 0.12, math.min(bottom + 0.42, -0.16));
      canvas.drawLine(hip, knee, leg);
      canvas.drawLine(knee, foot, leg);
      _claw(canvas, coat, foot, ahead: 1);
    } else {
      canvas.drawLine(hip, Offset(hip.dx + 0.02, -0.1), leg);
      _claw(canvas, coat, Offset(hip.dx + 0.02, -0.1), ahead: 1);
    }
    final near = Offset(middle.dx - 0.1, bottom);
    canvas.drawLine(near, Offset(near.dx, -0.08), leg);
    _claw(canvas, coat, Offset(near.dx, -0.08), ahead: 1);
  }
  canvas.translate(middle.dx, middle.dy);
  canvas.rotate(side.tilt);
  if (coat.shines) {
    _shiningBody(canvas, side.size);
    canvas.restore();
    return;
  }
  // the tail
  for (final turn in [0.28, 0.0, -0.28]) {
    canvas.save();
    canvas.translate(-side.size.width * 0.36, 0);
    canvas.rotate(turn);
    _oval(canvas, const Offset(-0.28, 0), 0.66, 0.25, coat.edge);
    _oval(canvas, const Offset(-0.28, 0), 0.61, 0.2, coat.tip);
    canvas.restore();
  }
  final body = Path()
    ..addOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: side.size.width,
        height: side.size.height,
      ),
    );
  canvas.drawPath(body, _fill(coat.torso));
  canvas.clipPath(body);
  _oval(
    canvas,
    Offset(side.size.width * 0.12, side.size.height * 0.42),
    side.size.width * 0.9,
    side.size.height * 0.5,
    coat.belly,
  );
  canvas.restore();
}

/// A feathered wing: long flight feathers along the trailing edge, a row of
/// shorter ones over them, and a smooth leading edge. It fans open as it is
/// raised and folds flat as it comes down.
void _wing(
  Canvas canvas,
  _Coat coat,
  Offset from,
  Offset bend,
  Offset to, {
  bool joined = false,
  bool spread = false,
}) {
  if (coat.shines) {
    return _shiningWing(canvas, from, bend, to, joined: joined, spread: spread);
  }
  final m =
      (Path()
            ..moveTo(from.dx, from.dy)
            ..quadraticBezierTo(bend.dx, bend.dy, to.dx, to.dy))
          .computeMetrics()
          .first;
  Offset at(double t) => m.getTangentForOffset(m.length * t)!.position;
  final size = coat.arm / 0.3;
  final along = (to - from).direction;
  // the feathers hang from the lower side
  final under = to.dx < from.dx ? -1.0 : 1.0;
  final t = spread ? 1.0 : ((from.dy - to.dy + 0.45) / 0.8).clamp(0.0, 1.0);
  final open = t * t * (3 - 2 * t);

  void row(int count, double length, double width, Color color) {
    // from the tip inwards, each lying over the one before
    for (var i = count - 1; i >= 0; i--) {
      final s = i / (count - 1);
      final inner = 0.62 + 0.8 * open, outer = -0.1 * open;
      final reach =
          length *
          size *
          (0.72 + 0.28 * open) *
          (0.78 + 0.22 * math.sin(math.pi * (0.15 + 0.6 * s)));
      canvas.save();
      final root = at(0.04 + 0.94 * s);
      canvas.translate(root.dx, root.dy);
      canvas.rotate(along + under * (inner + (outer - inner) * s));
      final w = width * size;
      final feather = Path()
        ..moveTo(-0.04, -w * 0.3)
        ..cubicTo(reach * 0.5, -w * 0.62, reach * 0.95, -w * 0.6, reach, 0)
        ..cubicTo(reach * 0.95, w * 0.6, reach * 0.5, w * 0.62, -0.04, w * 0.3)
        ..close();
      canvas.drawPath(feather, _fill(color));
      canvas.drawPath(feather, _stroke(coat.edge, 0.022));
      canvas.restore();
    }
  }

  void leadingEdge(double grow, Color color) {
    const steps = 40;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      // a shoulder without an outline grows out of the body
      if (grow > 0 && joined && t < 0.2) continue;
      canvas.drawCircle(at(t), (0.1 - 0.045 * t) * size + grow, _fill(color));
    }
  }

  row(8, 0.6, 0.2, coat.paw);
  leadingEdge(0.022, coat.edge);
  row(7, 0.36, 0.19, Color.lerp(coat.limb, coat.edge, 0.22)!);
  leadingEdge(0, coat.limb);
}

/// A folded paper crane, the kind Sora makes from fallen leaves for a wish.
void paintPaperCrane(
  Canvas canvas,
  Offset at,
  double size, {
  Color color = const Color(0xFFE9A544),
}) {
  final dark = Color.lerp(color, const Color(0xFF7A4A1C), 0.35)!;
  final light = Color.lerp(color, Colors.white, 0.35)!;
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  for (final (points, c) in [
    (const [Offset(-0.1, 0.1), Offset(-0.75, -0.35), Offset(0, 0.3)], dark),
    (const [Offset(0.1, 0.1), Offset(0.62, -0.42), Offset(0, 0.3)], dark),
    (
      const [Offset(0.62, -0.42), Offset(0.86, -0.28), Offset(0.52, -0.3)],
      color,
    ),
    (const [Offset(-0.26, 0.1), Offset(-0.1, -0.72), Offset(0.16, 0.2)], light),
    (const [Offset(-0.2, 0.12), Offset(0.22, -0.66), Offset(0.28, 0.1)], color),
    (const [Offset(-0.3, 0.06), Offset(0.3, 0.06), Offset(0, 0.36)], light),
  ]) {
    canvas.drawPath(Path()..addPolygon(points, true), _fill(c));
  }
  canvas.restore();
}

/// A friend from the sea, upright on her tail.
void _finned(
  Canvas canvas,
  ForestAnimal animal,
  _Coat coat,
  ForestPose pose, {
  required bool happy,
  void Function(Canvas canvas)? held,
}) {
  final face = _facing(pose);
  // hands as she has them, with her front to the right
  final near = face > 0 ? pose.handL : Offset(-pose.handR.dx, pose.handR.dy);
  final far = face > 0 ? pose.handR : Offset(-pose.handL.dx, pose.handL.dy);
  void flipper(Offset from, Offset to) {
    canvas.save();
    canvas.scale(face, 1);
    final out = to.dx < from.dx ? -0.12 : 0.12;
    _flipper(
      canvas,
      coat,
      from,
      Offset.lerp(from, to, 0.5)! + Offset(out, 0.1),
      to,
    );
    canvas.restore();
  }

  final nearAt = Offset(-0.34, pose.torsoY - 0.26),
      farAt = Offset(0.3, pose.torsoY - 0.28);
  if (held == null) flipper(farAt, far);
  _finnedBody(canvas, coat, pose);
  _head(canvas, animal, pose, special: false, happy: happy);
  if (held != null) {
    held(canvas);
    flipper(farAt, far);
  }
  flipper(nearAt, near);
}

void _finnedBody(Canvas canvas, _Coat coat, ForestPose pose) {
  final face = _facing(pose);
  canvas.save();
  canvas.scale(face, 1);
  // the body leans along with the head
  canvas.skew(-pose.headShift * face / -pose.headY, 0);
  final top = pose.headY;
  void flukes(Offset at, double turn, [double size = 1]) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(turn);
    canvas.scale(size);
    final fin = Path()
      ..moveTo(0, -0.14)
      ..cubicTo(0.2, -0.2, 0.5, -0.14, 0.62, 0.1)
      ..cubicTo(0.4, 0.06, 0.16, 0.08, 0, 0.16)
      ..cubicTo(-0.16, 0.08, -0.4, 0.06, -0.62, 0.1)
      ..cubicTo(-0.5, -0.14, -0.2, -0.2, 0, -0.14)
      ..close();
    canvas.drawPath(fin, _fill(coat.limb));
    canvas.restore();
  }

  // the fin on her back
  canvas.drawPath(
    Path()
      ..moveTo(-0.8, top + 0.62)
      ..cubicTo(-1.0, top + 0.72, -1.2, top + 0.86, -1.3, top + 1.12)
      ..cubicTo(-1.1, top + 1.04, -0.9, top + 1.06, -0.62, top + 1.16)
      ..close(),
    _fill(coat.limb),
  );
  final body = Path();
  if (pose.sitting) {
    flukes(const Offset(0.98, -0.5), 0.9, 0.8);
    body
      ..moveTo(-0.95, top + 0.2)
      ..cubicTo(-1.05, -0.5, -0.75, -0.04, -0.1, -0.04)
      ..cubicTo(0.5, -0.04, 0.85, -0.1, 1.04, -0.46)
      ..lineTo(0.9, -0.56)
      ..cubicTo(0.62, -0.32, 0.5, -0.5, 0.48, top + 0.3)
      ..close();
  } else {
    flukes(const Offset(-0.04, -0.12), 0);
    body
      ..moveTo(-0.95, top + 0.2)
      ..cubicTo(-1.0, -0.95, -0.62, -0.5, -0.2, -0.14)
      ..lineTo(0.1, -0.14)
      ..cubicTo(0.34, -0.55, 0.56, -0.95, 0.46, top + 0.3)
      ..close();
  }
  canvas.drawPath(body, _fill(coat.torso));
  canvas.save();
  canvas.clipPath(body);
  _oval(
    canvas,
    Offset(0.46, pose.sitting ? -0.72 : -1.0),
    0.98,
    pose.sitting ? 1.15 : 1.5,
    coat.belly,
  );
  canvas.restore();
  canvas.restore();
}

/// A flipper: broad at the shoulder, soft at the tip.
void _flipper(Canvas canvas, _Coat coat, Offset from, Offset bend, Offset to) {
  final m =
      (Path()
            ..moveTo(from.dx, from.dy)
            ..quadraticBezierTo(bend.dx, bend.dy, to.dx, to.dy))
          .computeMetrics()
          .first;
  const steps = 40;
  for (final grow in [0.025, 0.0]) {
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      canvas.drawCircle(
        m.getTangentForOffset(m.length * t)!.position,
        0.1 + 0.09 * math.sin(math.pi * (0.2 + 0.75 * t)) + grow,
        _fill(grow > 0 ? coat.edge : coat.limb),
      );
    }
  }
}

/// A scallop shell, fan side up, for Thalassa to bring from the sea.
void paintShell(Canvas canvas, Offset at, double size) {
  const pink = Color(0xFFF4B8A6), line = Color(0xFFDB8F7E);
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(size);
  _oval(canvas, const Offset(0, 0.42), 0.5, 0.26, line);
  final fan = Path()..moveTo(0, 0.5);
  const ribs = 5;
  for (var i = 0; i <= ribs; i++) {
    final a = math.pi + math.pi * i / ribs;
    final p = Offset(math.cos(a) * 0.62, math.sin(a) * 0.58);
    if (i == 0) {
      fan.lineTo(p.dx, p.dy);
    } else {
      fan.arcToPoint(p, radius: const Radius.circular(0.2));
    }
  }
  fan.close();
  canvas.drawPath(fan, _fill(pink));
  for (var i = 1; i < ribs; i++) {
    final a = math.pi + math.pi * i / ribs;
    canvas.drawLine(
      const Offset(0, 0.42),
      Offset(math.cos(a) * 0.5, math.sin(a) * 0.46),
      _stroke(line, 0.04),
    );
  }
  canvas.restore();
}

/// A standing body seen from the side: belly to the front, stripes down the
/// back, one leg just behind the other.
void _sideBody(Canvas canvas, _Coat coat, ForestPose pose) {
  canvas.save();
  canvas.scale(pose.turn, 1); // from here on, the front is to the right
  final thick = coat.leg;
  for (final x in [0.2, -0.14]) {
    final hip = Offset(x * 0.8, -0.52), ankle = Offset(x, -0.2);
    if (coat.feet == _Feet.claws) {
      canvas.drawLine(hip, Offset(x, -0.1), _stroke(coat.pad, 0.12));
      _claw(canvas, coat, Offset(x, -0.1), ahead: 1);
      continue;
    }
    canvas.drawLine(hip, ankle, _stroke(coat.edge, thick + 0.05));
    canvas.drawLine(hip, ankle, _stroke(coat.limb, thick));
    if (coat.socks) canvas.drawCircle(ankle, thick / 2, _fill(coat.paw));
    if (coat.hoofed) {
      _hoof(canvas, coat, Offset(x + 0.03, -0.1));
      continue;
    }
    final foot = Offset(x + 0.08, -0.1);
    _oval(canvas, foot, thick + 0.2, 0.29, coat.edge);
    _oval(canvas, foot, thick + 0.15, 0.24, coat.paw);
    if (coat.nails) {
      for (final dx in [0.1, 0.21]) {
        _oval(
          canvas,
          foot + Offset(dx, 0.04),
          0.09,
          0.08,
          const Color(0xFFEDE6DC),
        );
      }
    }
  }
  _sideTorso(canvas, coat, pose);
  canvas.restore();
}

/// The body alone from the side, the front to the right.
void _sideTorso(
  Canvas canvas,
  _Coat coat,
  ForestPose pose, {
  bool onBack = true,
}) {
  canvas.save();
  canvas.translate(0, pose.torsoY);
  canvas.rotate(-0.1); // leaning back a little under the big head
  if (onBack) _onBack(canvas, coat, pose, side: true);
  _fluff(
    canvas,
    coat,
    Rect.fromCenter(center: Offset.zero, width: coat.width * 0.92, height: 1.2),
  );
  final shape = Path()
    ..addOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: coat.width * 0.92,
        height: 1.2,
      ),
    );
  canvas.drawPath(shape, _fill(coat.torso));
  canvas.clipPath(shape);
  final half = coat.width * 0.46;
  if (coat.marks == _Marks.band) {
    _oval(canvas, const Offset(0, -0.36), 1.6, 0.66, coat.limb);
  } else {
    _oval(canvas, Offset(half - 0.04, 0.13), coat.width / 2, 0.95, coat.belly);
  }
  if (coat.marks == _Marks.stripes) {
    for (final (dy, len) in [(-0.14, 0.2), (0.06, 0.25), (0.26, 0.22)]) {
      canvas.drawLine(
        Offset(-0.56, dy - 0.04),
        Offset(-0.5 + len, dy),
        _stroke(_ink, 0.07),
      );
    }
  } else if (coat.marks == _Marks.dorsal) {
    // the dark line down the back
    canvas.drawArc(
      Rect.fromCenter(
        center: const Offset(0.02, 0),
        width: coat.width * 0.92,
        height: 1.2,
      ),
      math.pi * 0.86,
      math.pi * 0.5,
      false,
      _stroke(coat.tip, 0.1),
    );
  } else if (coat.marks == _Marks.rosettes) {
    for (final (dx, dy) in [
      (0.1, -0.1),
      (0.14, 0.14),
      (0.34, 0.06),
      (0.26, 0.36),
      (0.47, 0.28),
    ]) {
      _rosette(canvas, Offset(dx - half, dy), 0.065, coat.tip);
    }
  }
  canvas.restore();
}

Paint _fill(Color c) => Paint()..color = c;

void _oval(Canvas canvas, Offset at, double w, double h, Color c) =>
    canvas.drawOval(Rect.fromCenter(center: at, width: w, height: h), _fill(c));

Paint _stroke(Color c, double w) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeWidth = w
  ..color = c;

void _torso(Canvas canvas, _Coat coat, double y) {
  if (coat.shines) return _shiningFront(canvas, Offset(0, y), coat.width);
  final shape = Path()
    ..addOval(
      Rect.fromCenter(center: Offset(0, y), width: coat.width, height: 1.18),
    );
  final half = coat.width / 2;
  _fluff(
    canvas,
    coat,
    Rect.fromCenter(center: Offset(0, y), width: coat.width, height: 1.18),
  );
  canvas.drawPath(shape, _fill(coat.torso));
  canvas.save();
  canvas.clipPath(shape);
  if (coat.marks == _Marks.band) {
    // the dark band across the shoulders
    _oval(canvas, Offset(0, y - 0.4), 1.6, 0.6, coat.limb);
  } else {
    _oval(
      canvas,
      Offset(0, y + 0.13),
      coat.width * (coat.flippers ? 0.78 : 0.64),
      0.86,
      coat.belly,
    );
    _chest(canvas, coat, Offset(0, y));
  }
  for (final s in [-1.0, 1.0]) {
    if (coat.marks == _Marks.stripes) {
      for (final (dy, len) in [(-0.02, 0.17), (0.18, 0.19), (0.37, 0.2)]) {
        canvas.drawLine(
          Offset(s * 0.6, y + dy - 0.03),
          Offset(s * (0.56 - len), y + dy),
          _stroke(_ink, 0.07),
        );
      }
    } else if (coat.marks == _Marks.rosettes) {
      for (final (dx, dy) in [(0.1, 0.0), (0.13, 0.24), (0.25, 0.43)]) {
        _rosette(canvas, Offset(s * (half - dx), y + dy), 0.065, coat.tip);
      }
    }
  }
  canvas.restore();
}

/// A woolly edge: a ring of soft curls in two tones.
void _fluff(Canvas canvas, _Coat coat, Rect body) {
  final second = coat.fluff;
  if (second == null) return;
  const curls = 18;
  for (final edge in [true, false]) {
    for (var i = 0; i < curls; i++) {
      final a = i * 2 * math.pi / curls;
      final at =
          body.center +
          Offset(
            math.cos(a) * body.width * 0.47,
            math.sin(a) * body.height * 0.47,
          );
      canvas.drawCircle(
        at,
        edge ? 0.155 : 0.13,
        _fill(
          edge
              ? coat.edge
              : i.isEven
              ? coat.torso
              : second,
        ),
      );
    }
  }
}

/// Wings, humps or a great shoulder, behind the body. With [side], the body is
/// seen from the side, facing right, about its own middle.
void _onBack(Canvas canvas, _Coat coat, ForestPose pose, {bool side = false}) {
  switch (coat.back) {
    case _Back.none:
      break;
    case _Back.wings:
      final up = pose.handR.dy < -1.4 && pose.handL.dy < -1.4;
      for (final s in side ? [-1.0] : [-1.0, 1.0]) {
        for (var k = 3; k >= 0; k--) {
          canvas.save();
          canvas.translate(s * 0.3, side ? -0.3 : pose.torsoY - 0.1 + 0.05 * k);
          canvas.rotate(s * ((up ? 0.75 : 1.05) + 0.3 * k));
          final reach = 1.12 - 0.13 * k;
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
    case _Back.humps:
      // two, one above the other down the back of a camel standing up
      for (final dy in side ? [-0.34, 0.22] : [-0.3, 0.2]) {
        final at = side
            ? Offset(-0.62, dy)
            : Offset((pose.tailLeft ? -1 : 1) * 0.74, pose.torsoY + dy);
        _oval(canvas, at, 0.66, 0.54, coat.edge);
        _oval(canvas, at, 0.57, 0.45, coat.belly);
      }
    case _Back.fan:
      final hub = side
          ? const Offset(-0.3, -0.5)
          : Offset(0, pose.torsoY - 0.62);
      const feathers = 11;
      for (var i = 0; i < feathers; i++) {
        // from the sides inwards, so the middle feather lies on top
        final k = i.isEven ? i ~/ 2 : feathers - 1 - i ~/ 2;
        final a = -math.pi * 1.08 + math.pi * 1.16 * k / (feathers - 1);
        canvas.save();
        canvas.translate(hub.dx, hub.dy);
        canvas.rotate(a);
        _oval(canvas, const Offset(0.8, 0), 1.36, 0.5, const Color(0xFF3FB59A));
        _oval(
          canvas,
          const Offset(0.8, 0),
          1.28,
          0.42,
          const Color(0xFF1F7A6B),
        );
        for (final (d, c) in const [
          (0.28, Color(0xFFE8B84A)),
          (0.19, Color(0xFF2A6FB0)),
          (0.09, Color(0xFF14283A)),
        ]) {
          _oval(canvas, const Offset(1.22, 0), d, d, c);
        }
        canvas.restore();
      }
    case _Back.shoulder:
      if (side)
        _oval(canvas, const Offset(-0.34, -0.34), 0.78, 0.74, coat.limb);
  }
}

/// Scallops or short bars of feather down the front.
void _chest(Canvas canvas, _Coat coat, Offset middle) {
  if (coat.marks != _Marks.scallops && coat.marks != _Marks.bars) return;
  for (final (row, xs) in [
    [-0.2, 0.0, 0.2],
    [-0.1, 0.1],
    [0.0],
  ].indexed) {
    for (final x in xs) {
      final at = middle + Offset(x, 0.02 + row * 0.15);
      if (coat.marks == _Marks.bars) {
        canvas.drawLine(
          at - const Offset(0.05, 0),
          at + const Offset(0.05, 0),
          _stroke(const Color(0xFF8E98A8), 0.045),
        );
      } else {
        canvas.drawArc(
          Rect.fromCenter(center: at, width: 0.17, height: 0.14),
          0.2,
          2.7,
          false,
          _stroke(const Color(0xFFB79F84), 0.03),
        );
      }
    }
  }
}

void _rosette(Canvas canvas, Offset at, double r, Color c) {
  canvas.drawCircle(at, r, _stroke(c, r * 0.5));
  canvas.drawCircle(at, r * 0.28, _fill(c));
}

void _leg(Canvas canvas, _Coat coat, double s, Offset foot) {
  if (coat.shines) return _shiningLeg(canvas, Offset(s * 0.26, -0.46), foot);
  if (coat.feet == _Feet.claws) {
    canvas.drawLine(Offset(s * 0.26, -0.5), foot, _stroke(coat.pad, 0.12));
    return _claw(canvas, coat, foot);
  }
  final thick = coat.leg;
  final hip = Offset(s * 0.28, -0.52);
  final ankle = foot + const Offset(0, -0.1);
  canvas.drawLine(hip, ankle, _stroke(coat.edge, thick + 0.05));
  canvas.drawLine(hip, ankle, _stroke(coat.limb, thick));
  if (coat.socks) canvas.drawCircle(ankle, thick / 2, _fill(coat.paw));
  final at = foot + Offset(s * 0.03, 0);
  if (coat.hoofed) return _hoof(canvas, coat, at);
  _oval(canvas, at, thick + 0.11, 0.29, coat.edge);
  _oval(canvas, at, thick + 0.06, 0.24, coat.paw);
  if (coat.nails) _nails(canvas, at + const Offset(0, 0.05));
}

/// A bird's foot: three toes, with a web between them for a swimmer.
/// [ahead] is 0 from the front, or 1 seen from the side, facing right.
void _claw(Canvas canvas, _Coat coat, Offset at, {double ahead = 0}) {
  if (coat.shines) return _talons(canvas, at, ahead: ahead);
  final toes = [
    for (final x in [-0.16, 0.0, 0.16])
      at + Offset(x + ahead * 0.1, x == 0 ? 0.1 : 0.07),
  ];
  if (coat.flippers) {
    canvas.drawPath(
      Path()..addPolygon([at, ...toes], true),
      _stroke(coat.pad, 0.1)..style = PaintingStyle.fill,
    );
  }
  for (final toe in toes) {
    canvas.drawLine(at, toe, _stroke(coat.pad, 0.1));
  }
}

void _hoof(Canvas canvas, _Coat coat, Offset at) {
  final top = coat.leg / 2 + 0.02, sole = coat.leg / 2 + 0.07;
  canvas.drawPath(
    Path()
      ..moveTo(at.dx - top, at.dy - 0.11)
      ..quadraticBezierTo(at.dx, at.dy - 0.16, at.dx + top, at.dy - 0.11)
      ..lineTo(at.dx + sole, at.dy + 0.07)
      ..quadraticBezierTo(
        at.dx + sole,
        at.dy + 0.12,
        at.dx + sole - 0.06,
        at.dy + 0.12,
      )
      ..lineTo(at.dx - sole + 0.06, at.dy + 0.12)
      ..quadraticBezierTo(
        at.dx - sole,
        at.dy + 0.12,
        at.dx - sole,
        at.dy + 0.07,
      )
      ..close(),
    _fill(coat.paw),
  );
  if (coat.feet == _Feet.cloven) {
    canvas.drawLine(
      at + const Offset(0, -0.02),
      at + const Offset(0, 0.1),
      _stroke(coat.edge, 0.035),
    );
  }
}

void _nails(Canvas canvas, Offset at) {
  for (final x in [-0.14, 0.0, 0.14]) {
    _oval(canvas, at + Offset(x, 0), 0.1, 0.08, const Color(0xFFEDE6DC));
  }
}

/// The underside of a foot, stuck out in front when sitting.
void _sole(Canvas canvas, _Coat coat, double s) {
  final at = Offset(s * 0.46, -0.16);
  if (coat.feet == _Feet.claws) {
    return _claw(canvas, coat, at + Offset(-s * 0.06, 0.04));
  }
  _oval(canvas, at, 0.52, 0.5, coat.edge);
  _oval(
    canvas,
    at,
    0.46,
    0.44,
    coat.socks || coat.plainSoles ? coat.paw : coat.limb,
  );
  if (coat.nails) {
    _nails(canvas, at + const Offset(0, -0.15));
    return;
  }
  if (coat.hoofed) {
    _oval(canvas, at, 0.38, 0.36, coat.paw);
    if (coat.feet == _Feet.cloven) {
      canvas.drawLine(
        at + const Offset(0, -0.14),
        at + const Offset(0, 0.14),
        _stroke(coat.limb, 0.04),
      );
    } else {
      // the underside of a hoof, with its soft V
      canvas.drawPath(
        Path()
          ..moveTo(at.dx - 0.08, at.dy + 0.1)
          ..lineTo(at.dx, at.dy - 0.05)
          ..lineTo(at.dx + 0.08, at.dy + 0.1),
        _stroke(coat.pad, 0.04),
      );
    }
    return;
  }
  if (coat.plainSoles) return;
  _oval(canvas, at + const Offset(0, 0.06), 0.22, 0.17, coat.pad);
  for (final (x, y) in [(-0.12, -0.07), (0.0, -0.12), (0.12, -0.07)]) {
    _oval(canvas, at + Offset(x, y), 0.08, 0.08, coat.pad);
  }
}

/// A leg over the edge the friend sits on: the knee toward us, the shin down
/// from it, the foot coming up a little as it swings.
void _hangingLeg(Canvas canvas, _Coat coat, double s, double swing) {
  final thick = coat.leg - 0.02;
  final knee = Offset(s * 0.38, -0.12);
  final foot = Offset(s * (0.4 + 0.04 * swing), 0.62 - 0.1 * swing);
  final ankle = foot + const Offset(0, -0.1);
  canvas.drawLine(knee, ankle, _stroke(coat.edge, thick + 0.05));
  canvas.drawLine(knee, ankle, _stroke(coat.limb, thick));
  if (coat.marks == _Marks.stripes) {
    for (final y in [0.2, 0.34]) {
      canvas.drawLine(
        Offset(knee.dx - thick * 0.3, y),
        Offset(knee.dx + thick * 0.3, y),
        _stroke(_ink, 0.055),
      );
    }
  }
  // the thigh, end on, with the light on top of the knee
  _oval(canvas, knee, 0.53, 0.47, coat.edge);
  _oval(canvas, knee, 0.48, 0.42, coat.limb);
  _oval(
    canvas,
    knee + const Offset(0, -0.08),
    0.3,
    0.15,
    Color.lerp(coat.limb, Colors.white, 0.22)!,
  );
  if (coat.socks) canvas.drawCircle(ankle, thick / 2, _fill(coat.paw));
  final at = foot + Offset(s * 0.03, 0);
  if (coat.hoofed) return _hoof(canvas, coat, at);
  _oval(canvas, at, thick + 0.13, 0.33, coat.edge);
  _oval(canvas, at, thick + 0.08, 0.28, coat.paw);
  if (coat.nails) _nails(canvas, at + const Offset(0, 0.05));
}

/// Legs folded in front, as in meditation: the knees out to the sides and the
/// shins crossing at the ankles, the right one over the left, each foot turned
/// up a little so its sole shows. A bird simply settles down on its feet.
void _crossedLegs(Canvas canvas, _Coat coat) {
  if (coat.feet == _Feet.claws) return;
  final thick = coat.leg + 0.02, half = coat.width / 2;
  for (final s in [-1.0, 1.0]) {
    final over = s > 0;
    final knee = Offset(s * (half + 0.02), over ? -0.22 : -0.17);
    final foot = Offset(-s * half * 0.22, over ? -0.27 : -0.13);
    final path = Path()
      ..moveTo(knee.dx, knee.dy)
      ..quadraticBezierTo(
        (knee.dx + foot.dx) / 2,
        (knee.dy + foot.dy) / 2 + 0.1,
        foot.dx,
        foot.dy,
      );
    canvas.drawPath(path, _stroke(coat.edge, thick + 0.05));
    canvas.drawPath(path, _stroke(coat.limb, thick));
    final m = path.computeMetrics().first;
    if (coat.marks == _Marks.stripes) {
      for (final t in [0.3, 0.52]) {
        _across(canvas, m, t, thick * 0.3, 0.055, _ink);
      }
    } else if (coat.marks == _Marks.rosettes) {
      for (final t in [0.32, 0.6]) {
        final p = m.getTangentForOffset(m.length * t)!.position;
        _rosette(canvas, p, 0.05, coat.tip);
      }
    }
    // the foot, just past the end of the shin
    final at = foot + Offset(-s * 0.06, -0.03);
    if (coat.hoofed) {
      _oval(canvas, at, thick * 0.7 + 0.05, thick + 0.05, coat.edge);
      _oval(canvas, at, thick * 0.7, thick, coat.paw);
      continue;
    }
    _oval(canvas, at, thick + 0.02, thick + 0.1, coat.edge);
    _oval(
      canvas,
      at,
      thick - 0.03,
      thick + 0.05,
      coat.socks || coat.plainSoles ? coat.paw : coat.limb,
    );
    if (coat.nails || coat.plainSoles) continue;
    _oval(canvas, at + const Offset(0, 0.03), 0.13, 0.15, coat.pad);
    for (final y in [-0.1, -0.02]) {
      _oval(
        canvas,
        at + Offset(-s * 0.1, y * 1.4 + 0.02),
        0.06,
        0.06,
        coat.pad,
      );
    }
  }
}

void _arm(Canvas canvas, _Coat coat, double s, Offset hand, ForestPose pose) {
  final shoulder = Offset(s * 0.42, pose.torsoY - 0.24);
  // the elbow bows outwards
  final elbow = Offset(
    (shoulder.dx + hand.dx) / 2 + s * 0.16,
    (shoulder.dy + hand.dy) / 2 + 0.1,
  );
  _limb(
    canvas,
    coat,
    shoulder,
    (s < 0 ? pose.elbowL : pose.elbowR) ?? elbow,
    hand,
  );
}

void _limb(
  Canvas canvas,
  _Coat coat,
  Offset from,
  Offset bend,
  Offset to, {
  bool joined = false,
}) {
  if (coat.feet == _Feet.fins || coat.flippers) {
    return _flipper(canvas, coat, from, bend, to);
  }
  if (coat.feet == _Feet.claws) {
    return _wing(canvas, coat, from, bend, to, joined: joined);
  }
  final thick = coat.arm;
  final path = Path()
    ..moveTo(from.dx, from.dy)
    ..quadraticBezierTo(bend.dx, bend.dy, to.dx, to.dy);
  canvas.drawPath(path, _stroke(coat.edge, thick + 0.05));
  canvas.drawPath(path, _stroke(coat.limb, thick));
  // no outline round the shoulder, so the arm grows out of the body
  if (joined) canvas.drawCircle(from, thick / 2 + 0.035, _fill(coat.limb));
  final m = path.computeMetrics().first;
  if (coat.marks == _Marks.stripes) {
    for (final t in [0.42, 0.62]) {
      _across(canvas, m, t, thick * 0.3, 0.055, _ink);
    }
  } else if (coat.marks == _Marks.rosettes) {
    for (final t in [0.38, 0.64]) {
      final p = m.getTangentForOffset(m.length * t)!.position;
      _rosette(canvas, p, 0.05, coat.tip);
    }
  }
  if (coat.hoofed) {
    canvas.drawPath(
      m.extractPath(m.length * 0.94, m.length),
      _stroke(coat.paw, thick),
    );
    if (coat.feet == _Feet.cloven) {
      final p = m.getTangentForOffset(m.length)!;
      canvas.drawLine(
        p.position,
        p.position + p.vector * thick * 0.42,
        _stroke(coat.edge, 0.035),
      );
    }
  } else if (coat.socks) {
    canvas.drawPath(
      m.extractPath(m.length * 0.75, m.length),
      _stroke(coat.paw, thick),
    );
  } else if (coat.paw != coat.limb) {
    canvas.drawCircle(to, thick * 0.54, _fill(coat.edge));
    canvas.drawCircle(to, thick * 0.48, _fill(coat.paw));
  }
}

/// A short stripe across a limb or tail, [t] of the way along.
void _across(
  Canvas canvas,
  PathMetric m,
  double t,
  double reach,
  double width,
  Color c,
) {
  final p = m.getTangentForOffset(m.length * t)!;
  final side = Offset(-p.vector.dy, p.vector.dx) * reach;
  canvas.drawLine(p.position - side, p.position + side, _stroke(c, width));
}

void _tail(Canvas canvas, _Coat coat, ForestPose pose) {
  final y = pose.torsoY + 0.36;
  switch (coat.tail) {
    case _Tail.none:
      break;
    case _Tail.striped || _Tail.spotted:
      final path = Path()
        ..moveTo(0.36, y)
        ..cubicTo(1.0, y + 0.22, 1.12, y - 0.3, 0.92, y - 0.58);
      canvas.drawPath(path, _stroke(coat.edge, 0.23));
      canvas.drawPath(path, _stroke(coat.torso, 0.18));
      final m = path.computeMetrics().first;
      canvas.drawPath(
        m.extractPath(m.length * 0.86, m.length),
        _stroke(coat.tip, 0.18),
      );
      for (final t in [0.5, 0.68]) {
        if (coat.tail == _Tail.striped) {
          _across(canvas, m, t, 0.06, 0.06, _ink);
        } else {
          canvas.drawCircle(
            m.getTangentForOffset(m.length * t)!.position,
            0.05,
            _fill(coat.tip),
          );
        }
      }
    case _Tail.feathers when coat.shines:
      _shiningTail(canvas, y);
    case _Tail.feathers:
      for (final turn in [0.95, 0.65, 0.35]) {
        canvas.save();
        canvas.translate(0.3, math.min(y - 0.1, -0.5));
        canvas.rotate(turn);
        _oval(canvas, const Offset(0.28, 0), 0.6, 0.22, coat.edge);
        _oval(canvas, const Offset(0.28, 0), 0.55, 0.17, coat.tip);
        canvas.restore();
      }
    case _Tail.puff:
      for (final grow in [0.025, 0.0]) {
        for (final (dx, dy) in [(0.66, 0.0), (0.76, -0.1), (0.8, 0.04)]) {
          canvas.drawCircle(
            Offset(dx, y + dy),
            0.14 + grow,
            _fill(grow > 0 ? coat.edge : coat.torso),
          );
        }
      }
    case _Tail.flowing:
      for (final (i, (dx, w)) in [
        (0.0, 0.24),
        (0.13, 0.2),
        (0.07, 0.1),
      ].indexed) {
        canvas.drawPath(
          Path()
            ..moveTo(0.4, y - 0.1)
            ..cubicTo(
              0.85 + dx,
              y - 0.28,
              0.8 + dx,
              y + 0.2,
              0.92 + dx,
              math.min(y + 0.4, -0.1),
            ),
          _stroke(
            i != 1
                ? coat.tip
                : _parent == ForestParent.dad
                ? const Color(0xFF8A5230)
                : const Color(0xFFF0D8A6),
            w,
          ),
        );
      }
    case _Tail.thin:
      final end = Offset(0.92, y + 0.06);
      canvas.drawPath(
        Path()
          ..moveTo(0.45, y - 0.1)
          ..quadraticBezierTo(0.84, y - 0.3, end.dx, end.dy),
        _stroke(coat.edge, 0.07),
      );
      _oval(canvas, end + const Offset(0.01, 0.05), 0.15, 0.2, coat.tip);
    case _Tail.bushy || _Tail.ringed:
      // a brush: overlapping rounds, full in the middle and soft at the tip
      final m =
          (Path()
                ..moveTo(0.3, y)
                ..cubicTo(0.95, y + 0.3, 1.2, y - 0.2, 1.02, y - 0.66))
              .computeMetrics()
              .first;
      const steps = 60;
      for (final grow in [0.025, 0.0]) {
        for (var i = 0; i <= steps; i++) {
          final t = i / steps;
          final r = 0.07 + 0.15 * math.sin(math.pi * math.pow(t, 1.3));
          final light = coat.tail == _Tail.ringed
              ? (t * 5.5).floor().isOdd
              : t > 0.72;
          canvas.drawCircle(
            m.getTangentForOffset(m.length * t)!.position,
            r + grow,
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

/// Covers the open eyes with two upturned curves, or with [calm], two soft
/// downturned ones, closed as in meditation.
void _happyEyes(Canvas canvas, _Coat coat, bool special, {bool calm = false}) {
  // Mei's eyes sit a little wider than Bao's
  final eye = special ? const Offset(0.5, 0.03) : coat.eye;
  final w = coat.lashWidth;
  for (final s in coat.sideFace ? [1.0] : [-1.0, 1.0]) {
    final at = Offset(s * eye.dx, eye.dy);
    canvas.drawCircle(at, coat.lidSize, _fill(coat.lid));
    final y = calm ? at.dy - 0.01 : at.dy + 0.04;
    canvas.drawPath(
      Path()
        ..moveTo(at.dx - w, y)
        ..quadraticBezierTo(
          at.dx,
          y + (calm ? 0.13 : -0.18) * w / 0.11,
          at.dx + w,
          y,
        ),
      _stroke(coat.lash, 0.05),
    );
  }
}

/// A single broad leaf, such as Jarrah's eucalyptus or Renard's autumn leaf.
void paintLeaf(
  Canvas canvas,
  Offset base,
  Offset tip, {
  Color color = const Color(0xFF7DB07E),
  Color vein = const Color(0xFFB4D6A8),
}) {
  final mid = Offset.lerp(base, tip, 0.5)!;
  final along = tip - base;
  final bend = Offset(-along.dy, along.dx) * 0.42;
  canvas.drawPath(
    Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(mid.dx + bend.dx, mid.dy + bend.dy, tip.dx, tip.dy)
      ..quadraticBezierTo(mid.dx - bend.dx, mid.dy - bend.dy, base.dx, base.dy),
    _fill(color),
  );
  canvas.drawLine(base, tip, _stroke(vein, along.distance * 0.03));
}
