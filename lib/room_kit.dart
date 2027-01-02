// What the rooms behind Today's centrepieces are made of (the Forest Kitchen, the
// Dressing Room, the Play Meadow, the Glasshouse): the room's measures, pictures
// painted once and kept, the Vedafolk who come and go, the plate that leads
// inside, and the page with its title, its close and the one bar at the foot.
//
// Not part of veda_ui.dart: an app with a room imports this file by itself.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'chotu.dart';
import 'veda_ui.dart';

export 'chotu.dart';

// ------------------------------------------------------------ measures, light

enum RoomLight {
  day,
  evening,
  night;

  static RoomLight at(DateTime now) => switch (now.hour) {
    >= 6 && < 16 => day,
    >= 16 && < 19 => evening,
    _ => night,
  };

  /// One of three, for the light it is.
  T pick<T>(T day, T evening, T night) => switch (this) {
    RoomLight.day => day,
    RoomLight.evening => evening,
    RoomLight.night => night,
  };
}

/// Where the bar begins, in a room's own measures.
const kRoomFront = 770.0;

/// A room's measures on one screen. It is 412 wide at least and always stands on
/// the bar; a wider screen shows more at the sides, a taller one more above.
class RoomPlan {
  RoomPlan(this.size, {required this.foot})
    : k = math.max(0.2, math.min(size.width / 412, (size.height - foot) / 705));

  final Size size;

  /// The bar and the space under it.
  final double foot;
  final double k;

  double get x0 => 206 - size.width / 2 / k;
  double get x1 => 206 + size.width / 2 / k;
  double get y0 => kRoomFront - (size.height - foot) / k;
  double get y1 => kRoomFront + foot / k;
  Rect get world => Rect.fromLTRB(x0, y0, x1, y1);

  Offset toRoom(Offset at) => at / k + Offset(x0, y0);

  /// Where a piece of the room is on the screen.
  Rect onScreen(Rect r) => Rect.fromLTRB(
    (r.left - x0) * k,
    (r.top - y0) * k,
    (r.right - x0) * k,
    (r.bottom - y0) * k,
  );

  void enter(Canvas c) {
    c.scale(k);
    c.translate(-x0, -y0);
  }

  @override
  bool operator ==(Object other) =>
      other is RoomPlan && other.size == size && other.foot == foot;
  @override
  int get hashCode => Object.hash(size, foot);
}

// ------------------------------------------------------------------- drawing

/// The colour 0xRRGGBB, [a] opaque.
Color rgb(int v, [double a = 1]) => Color(0xFF000000 | v).withValues(alpha: a);

Paint downPaint(Rect r, List<Color> colors, [List<double>? stops]) =>
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
        stops: stops,
      ).createShader(r);

Paint acrossPaint(Rect r, List<Color> colors) =>
    Paint()..shader = LinearGradient(colors: colors).createShader(r);

/// A soft light round [at], with no blur, so it may be drawn every frame.
void glowSpot(Canvas c, Offset at, double r, Color col, double a) =>
    c.drawCircle(
      at,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            col.withValues(alpha: a),
            col.withValues(alpha: a * 0.4),
            col.withValues(alpha: 0),
          ],
          stops: const [0, 0.42, 1],
        ).createShader(Rect.fromCircle(center: at, radius: r)),
    );

RRect boxAt(double x, double y, double w, double h, double r) =>
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

/// A cloud of leaves about [at], the first of [cols] at the top.
void paintLeaves(
  Canvas c,
  Offset at,
  double w,
  double h,
  List<int> cols,
  int seed, [
  double size = 1,
]) {
  final q = math.Random(seed);
  for (var i = 0; i < w * h / 24 / size; i++) {
    final a = q.nextDouble() * math.pi * 2, r = math.sqrt(q.nextDouble());
    final p = at + Offset(math.cos(a) * r * w / 2, math.sin(a) * r * h / 2);
    final d = ((p.dy - at.dy) / h + 0.5 + q.nextDouble() * 0.35).clamp(
      0.0,
      0.99,
    );
    final l = 5.6 * size;
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(q.nextDouble() * 6.3);
    c.drawPath(
      Path()
        ..moveTo(-l, 0)
        ..quadraticBezierTo(0, -l * 0.72, l, 0)
        ..quadraticBezierTo(0, l * 0.72, -l, 0),
      fillOf(rgb(cols[(d * cols.length).floor()])),
    );
    c.restore();
  }
}

/// A frond: a stem from [a], curving to [b], with leaflets of length [l].
void paintFrond(
  Canvas c,
  Offset a,
  Offset b,
  double bend,
  double l,
  Color col,
) {
  final m = Offset.lerp(a, b, 0.5)! + Offset(-(b - a).dy, (b - a).dx) * bend;
  Offset at(double t) =>
      a * ((1 - t) * (1 - t)) + m * (2 * t * (1 - t)) + b * (t * t);
  c.drawPath(
    Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(m.dx, m.dy, b.dx, b.dy),
    lineOf(Color.lerp(col, Colors.black, 0.2)!, 1.4),
  );
  for (var i = 1; i <= 15; i++) {
    final t = i / 15, p = at(t);
    final way = (at(math.min(1, t + 0.02)) - at(t - 0.02)).direction;
    final n = l * math.sin(math.pi * (0.14 + t * 0.84));
    for (final s in const [-1.0, 1.0]) {
      c.save();
      c.translate(p.dx, p.dy);
      c.rotate(way + s * 1.05);
      c.drawPath(
        Path()
          ..quadraticBezierTo(n * 0.5, -n * 0.17, n, 0)
          ..quadraticBezierTo(n * 0.5, n * 0.17, 0, 0),
        fillOf(s < 0 ? col : Color.lerp(col, Colors.black, 0.16)!),
      );
      c.restore();
    }
  }
}

void paintFern(Canvas c, Offset at, double s, Color col) {
  for (final (x, y, b) in const [
    (-0.95, -0.5, 0.22),
    (0.95, -0.5, -0.22),
    (-0.62, -0.9, 0.16),
    (0.62, -0.9, -0.16),
    (-0.2, -1.15, 0.08),
    (0.24, -1.12, -0.08),
  ]) {
    paintFrond(c, at, at + Offset(x, y) * s, b, s * 0.24, col);
  }
}

/// Five round petals about a heart.
void paintBlossom(
  Canvas c,
  Offset at,
  double r,
  int col, [
  int mid = 0xFFC85A,
]) {
  for (var i = 0; i < 5; i++) {
    c.drawCircle(
      at + Offset.fromDirection(i * 1.2566, r * 0.62),
      r * 0.52,
      fillOf(rgb(col)),
    );
  }
  c.drawCircle(at, r * 0.36, fillOf(rgb(mid)));
}

/// Darkens the edges and the top, where the title is.
void paintRoomShade(
  Canvas c,
  Rect w,
  int col, {
  double edge = 0.45,
  double top = 0.7,
}) {
  c.drawRect(
    w,
    Paint()
      ..shader = RadialGradient(
        center: Alignment(0, (420 - w.center.dy) / (w.height / 2)),
        radius: 1.15,
        colors: [rgb(col, 0), rgb(col, 0), rgb(col, edge)],
        stops: const [0, 0.5, 1],
      ).createShader(w),
  );
  final up = Rect.fromLTRB(w.left, w.top, w.right, w.top + 150);
  c.drawRect(up, downPaint(up, [rgb(col, top), rgb(col, 0)]));
}

/// Lays [tint] over what [paint] drew, and over nothing else.
void paintTinted(
  Canvas c,
  Rect area,
  Color? tint,
  void Function(Canvas c) paint,
) {
  if (tint == null) return paint(c);
  c.saveLayer(area, Paint());
  paint(c);
  c.drawRect(
    area,
    Paint()
      ..color = tint
      ..blendMode = BlendMode.srcATop,
  );
  c.restore();
}

/// One picture of something that never moves, and the image made of it.
class RoomSheet {
  RoomSheet(this.area, void Function(Canvas c) paint) {
    final rec = ui.PictureRecorder();
    paint(Canvas(rec));
    _picture = rec.endRecording();
  }

  final Rect area;
  late final ui.Picture _picture;
  ui.Image? _image;
  bool _gone = false;

  Future<void> bake(double scale) async {
    if (_gone) return;
    final rec = ui.PictureRecorder();
    Canvas(rec)
      ..scale(scale)
      ..translate(-area.left, -area.top)
      ..drawPicture(_picture);
    final p = rec.endRecording();
    final image = await p.toImage(
      math.max(1, (area.width * scale).ceil()),
      math.max(1, (area.height * scale).ceil()),
    );
    p.dispose();
    if (_gone) {
      image.dispose();
    } else {
      _image = image;
    }
  }

  void draw(Canvas c) {
    final i = _image;
    if (i == null) {
      c.drawPicture(_picture);
      return;
    }
    c.drawImageRect(
      i,
      Offset.zero & Size(i.width.toDouble(), i.height.toDouble()),
      area,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  void dispose() {
    if (_gone) return;
    _gone = true;
    _picture.dispose();
    _image?.dispose();
    _image = null;
  }
}

// --------------------------------------------------------------- the Vedafolk

/// The ones drawn from the side, who hold nothing well.
const kSideOnFriends = {
  ForestAnimal.crane,
  ForestAnimal.stork,
  ForestAnimal.dolphin,
  ForestAnimal.monal,
};

/// A place in a room where one of the Vedafolk at a time is busy for a while.
class RoomPlace {
  const RoomPlace(
    this.at, {
    required this.size,
    required this.fromLeft,
    required this.first,
    this.stay = (55, 90),
    this.floor,
    this.can,
  });

  /// Where their feet are, and how large they are.
  final Offset at;
  final double size;

  /// The side they come in from and go out to.
  final bool fromLeft;

  /// Who is there when the room is entered.
  final ForestAnimal first;

  /// How long they stay, in seconds: at least, and at most.
  final (double, double) stay;

  /// The line they walk along, when their place is up on something.
  final double? floor;

  /// Who can do what is done here; null for everyone.
  final bool Function(ForestAnimal a)? can;
}

enum RoomStep { arriving, here, leaving }

class RoomFriend {
  RoomFriend(this.animal, this.place, this._off, this._stay) : x = _off;

  final ForestAnimal animal;
  final RoomPlace place;

  /// Where they come from and go to, out of the picture.
  final double _off;
  final double _stay;

  RoomStep step = RoomStep.arriving;
  double x;
  double since = 0;

  /// How far they have walked, for their feet.
  double walked = 0;

  bool get here => step == RoomStep.here;
  bool get rightward => place.fromLeft == (step == RoomStep.arriving);

  /// Where their feet are: along the floor, and up onto their place.
  Offset get foot {
    final floor = place.floor;
    if (floor == null) return Offset(x, place.at.dy);
    final near = (1 - (x - place.at.dx).abs() / 44).clamp(0.0, 1.0);
    return Offset(
      x,
      floor + (place.at.dy - floor) * near - 16 * math.sin(near * math.pi),
    );
  }

  Rect get body => Rect.fromLTRB(
    foot.dx - place.size,
    foot.dy - place.size * 2.7,
    foot.dx + place.size,
    foot.dy,
  );

  bool _move(double by) {
    since += by;
    if (here) return false;
    final to = step == RoomStep.arriving ? place.at.dx : _off;
    final d = to - x, go = 40 * by;
    walked += math.min(go, d.abs());
    x = d.abs() <= go ? to : x + d.sign * go;
    if (x != to) return false;
    if (step == RoomStep.leaving) return true;
    step = RoomStep.here;
    since = 0;
    return false;
  }
}

/// Who is at each of a room's places, and when. Nobody is in two places, and
/// nobody comes back until everyone who can has had a turn.
class RoomTurns {
  RoomTurns(
    this.places, {
    required int seed,
    required this.left,
    required this.right,
  }) : _q = math.Random(seed) {
    final firsts = [for (final p in places) p.first];
    _line = [...kForestRotation.where((a) => !firsts.contains(a))]..shuffle(_q);
    _wait = List.filled(places.length, 0);
    for (final (i, p) in places.indexed) {
      // they do not all go at once
      friends.add(
        _friend(p.first, p, 1 + i * 0.55)
          ..x = p.at.dx
          ..step = RoomStep.here,
      );
    }
    _line.addAll(firsts);
  }

  final List<RoomPlace> places;

  /// The edges of what can be seen.
  final double left, right;
  final math.Random _q;
  late final List<ForestAnimal> _line;
  late final List<double> _wait;

  /// Who is at each place, or null while it is empty.
  final List<RoomFriend?> friends = [];

  RoomFriend _friend(ForestAnimal a, RoomPlace p, [double more = 1]) =>
      RoomFriend(
        a,
        p,
        p.fromLeft ? left - 60 : right + 60,
        (p.stay.$1 + _q.nextDouble() * (p.stay.$2 - p.stay.$1)) * more,
      );

  void advance(double by) {
    for (final (i, p) in places.indexed) {
      final f = friends[i];
      if (f == null) {
        _wait[i] -= by;
        if (_wait[i] > 0) continue;
        final busy = {for (final g in friends) g?.animal};
        final at = _line.indexWhere(
          (a) => !busy.contains(a) && (p.can?.call(a) ?? true),
        );
        final who = _line.removeAt(at);
        _line.add(who);
        friends[i] = _friend(who, p);
      } else if (f._move(by)) {
        friends[i] = null;
        _wait[i] = 3 + _q.nextDouble() * 5;
      } else if (f.here && f.since > f._stay) {
        f
          ..step = RoomStep.leaving
          ..since = 0;
      }
    }
  }

  /// Who is at [at], if anyone: the nearest in front first.
  ForestAnimal? at(Offset at) {
    final found = [
      for (final f in friends)
        if (f != null && f.body.contains(at)) f,
    ]..sort((a, b) => b.foot.dy.compareTo(a.foot.dy));
    return found.firstOrNull?.animal;
  }
}

/// Paints [f] on the way in or out.
void paintWalking(
  Canvas c,
  RoomFriend f, {
  void Function(Canvas c, ForestPose pose)? held,
}) {
  final pose = ForestPose.stride(f.walked / (f.place.size * 1.9));
  c.save();
  c.translate(f.foot.dx, f.foot.dy);
  if (!f.rightward) c.scale(-1, 1);
  paintForestFriend(
    c,
    f.animal,
    Offset.zero,
    f.place.size,
    pose: pose,
    held: held == null ? null : (c) => held(c, pose),
  );
  c.restore();
}

// ------------------------------------------------------------------ the stage

/// A room's picture: what never moves, in [sheets], and what does.
abstract class RoomScene<T> {
  RoomScene(this.plan, this.light);

  final RoomPlan plan;
  final RoomLight light;

  /// Everything painted once. Made the first time it is asked for.
  late final List<RoomSheet> sheets = makeSheets();
  List<RoomSheet> makeSheets();

  /// One frame, [t] seconds after the room was entered (0 when nothing may
  /// move), with the room as [look] says.
  void paint(Canvas c, double t, RoomTurns turns, T look);

  Future<void> bake(double dpr) async {
    for (final s in sheets) {
      await s.bake(plan.k * dpr);
    }
  }

  void dispose() {
    for (final s in sheets) {
      s.dispose();
    }
  }
}

class RoomStage<T> extends StatefulWidget {
  const RoomStage({
    super.key,
    required this.light,
    required this.seed,
    required this.foot,
    required this.look,
    required this.places,
    required this.scene,
    required this.label,
    this.onTap,
  });

  final RoomLight light;

  /// Who comes, and in what order.
  final int seed;

  /// How much of the screen's foot the bar takes.
  final double foot;
  final T look;
  final List<RoomPlace> places;
  final RoomScene<T> Function(RoomPlan plan, RoomLight light) scene;

  /// The picture in words.
  final String label;

  /// A tap in the room's own measures; true if that is dealt with. Otherwise a
  /// friend who is there tells about themself.
  final bool Function(Offset at)? onTap;

  @override
  State<RoomStage<T>> createState() => RoomStageState<T>();
}

class RoomStageState<T> extends State<RoomStage<T>>
    with SingleTickerProviderStateMixin {
  final _frame = ValueNotifier<int>(0);
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  double _time = 0, _dpr = 1;
  RoomScene<T>? _scene;
  RoomTurns? _turns;

  @visibleForTesting
  RoomTurns get turns => _turns!;
  @visibleForTesting
  RoomScene<T> get scene => _scene!;

  void _tick(Duration now) {
    // a pause, such as a sheet over the room, is not caught up with
    final by = math.min((now - _last).inMicroseconds / 1e6, 0.1);
    _last = now;
    _time += by;
    _turns?.advance(by);
    _frame.value++;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void didUpdateWidget(RoomStage<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // with no motion, the picture still keeps up with what is done
    if (!_ticker.isActive && oldWidget.look != widget.look) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _frame.value++;
      });
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    _scene?.dispose();
    super.dispose();
  }

  RoomScene<T> _sceneFor(RoomPlan plan, double dpr) {
    final was = _scene;
    if (was != null &&
        was.plan == plan &&
        was.light == widget.light &&
        _dpr == dpr) {
      return was;
    }
    _dpr = dpr;
    final now = _scene = widget.scene(plan, widget.light);
    // the old one may still be on the screen until this frame is drawn
    if (was != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => was.dispose());
    }
    unawaited(
      now.bake(dpr).then((_) {
        if (mounted) _frame.value++;
      }),
    );
    return now;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final plan = RoomPlan(box.biggest, foot: widget.foot);
      final scene = _sceneFor(plan, MediaQuery.devicePixelRatioOf(context));
      final turns = _turns ??= RoomTurns(
        widget.places,
        seed: widget.seed,
        left: plan.x0,
        right: plan.x1,
      );
      return Semantics(
        label: widget.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapUp: (d) {
            final at = plan.toRoom(d.localPosition);
            if (widget.onTap?.call(at) ?? false) return;
            final who = turns.at(at);
            final f = kForestFriends.where((f) => f.animal == who);
            if (f.isNotEmpty) showForestFriendSheet(context, f.first);
          },
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: _StagePainter<T>(
                scene,
                turns,
                () => _time,
                () => widget.look,
                _frame,
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _StagePainter<T> extends CustomPainter {
  _StagePainter(this.scene, this.turns, this.clock, this.look, Listenable frame)
    : super(repaint: frame);

  final RoomScene<T> scene;
  final RoomTurns turns;
  final double Function() clock;
  final T Function() look;

  @override
  void paint(Canvas c, Size size) {
    c.save();
    scene.plan.enter(c);
    scene.paint(c, clock(), turns, look());
    c.restore();
  }

  @override
  bool shouldRepaint(_StagePainter<T> old) =>
      old.scene != scene || old.turns != turns;
}

// ------------------------------------------------------------------- the page

/// Opens the room called [name], unless it is in front already.
void openRoom(BuildContext context, String name, WidgetBuilder builder) {
  final navigator = Navigator.of(context);
  Route<void>? top;
  navigator.popUntil((r) {
    top = r;
    return true;
  });
  if (top?.settings.name == name) return;
  navigator.push(
    PageRouteBuilder<void>(
      settings: RouteSettings(name: name),
      pageBuilder: (context, _, _) => builder(context),
      transitionsBuilder: (_, a, _, child) =>
          FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 600),
    ),
  );
}

/// The bar's height and the space under it.
const kRoomBarSpace = 142.0;

/// A room's page: the picture to its edges, the title and the close above, and
/// one bar at the foot that sits back when it is left alone.
class RoomPage extends StatelessWidget {
  const RoomPage({
    super.key,
    required this.title,
    required this.deep,
    required this.stage,
    required this.bar,
    this.over,
  });

  final String title;

  /// Behind everything.
  final Color deep;
  final Widget Function(double foot) stage;
  final Widget bar;

  /// What lies over the picture, by the room's measures.
  final List<Widget> Function(RoomPlan plan)? over;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final foot = safe.bottom + kRoomBarSpace;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: deep,
        body: IdleFade(
          child: LayoutBuilder(
            builder: (context, box) => Stack(
              fit: StackFit.expand,
              children: [
                stage(foot),
                ...?over?.call(RoomPlan(box.biggest, foot: foot)),
                Positioned(
                  top: safe.top + 4,
                  left: 6,
                  right: 6,
                  child: Row(
                    children: [
                      SitsBack(
                        child: IconButton(
                          key: const Key('closeRoom'),
                          tooltip: 'Close',
                          icon: const Icon(
                            PhosphorIconsThin.x,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          textScaler: TextScaler.noScaling,
                          style: const TextStyle(
                            fontFamily: kDisplayFont,
                            fontSize: 20,
                            color: Colors.white,
                            shadows: [
                              Shadow(color: Color(0x88000000), blurRadius: 8),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: safe.bottom + 14,
                  child: Center(child: SitsBack(child: bar)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A button of the bar. Without [onTap] it is there, but pale.
class RoomIcon extends StatelessWidget {
  const RoomIcon(
    this.name,
    this.tip,
    this.icon,
    this.onTap, {
    super.key,
    this.color = const Color(0xFFFFF6E8),
  });

  /// Its key.
  final String name;
  final String tip;
  final IconData icon;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
    key: Key(name),
    tooltip: tip,
    icon: Icon(icon, color: color.withValues(alpha: onTap == null ? 0.3 : 1)),
    onPressed: onTap,
  );
}

/// The bar: two buttons, words and two buttons above; one button, the gold one
/// and one button below, all balanced so that the middle is the middle.
class RoomBar extends StatelessWidget {
  const RoomBar({
    super.key,
    required this.color,
    required this.words,
    required this.top,
    required this.left,
    required this.right,
    required this.label,
    required this.onMain,
    this.onWords,
  });

  final Color color;
  final String words;

  /// Four: two on each side of the words.
  final List<Widget> top;
  final Widget left, right;

  /// On the gold button.
  final String label;
  final VoidCallback? onMain;
  final VoidCallback? onWords;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 460),
    padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: const Color(0x44FFF6E8)),
    ),
    child: Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ...top.take(2),
              Expanded(child: RoomBarName(words, onTap: onWords)),
              ...top.skip(2),
            ],
          ),
          const Divider(
            height: 9,
            thickness: 1,
            indent: 12,
            endIndent: 12,
            color: Color(0x22FFF6E8),
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Align(alignment: Alignment.centerLeft, child: left),
              ),
              Expanded(
                flex: 5,
                child: GoldButton(
                  key: const Key('roomMain'),
                  quiet: false,
                  label: label,
                  onPressed: onMain,
                ),
              ),
              Expanded(
                flex: 3,
                child: Align(alignment: Alignment.centerRight, child: right),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// The name in the middle of a bar's top row. Where it names a sound, it has a
/// small caret and opens the list of them all, as in Véda Routine.
class RoomBarName extends StatelessWidget {
  const RoomBarName(
    this.words, {
    super.key,
    this.onTap,
    this.color = const Color(0xFFFFF6E8),
  });

  final String words;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    hint: onTap == null ? null : 'Choose a sound',
    child: InkWell(
      key: onTap == null ? null : const Key('roomSounds'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 48,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  words,
                  key: const Key('barTitle'),
                  maxLines: 1,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.3),
                  style: TextStyle(
                    fontFamily: kDisplayFont,
                    fontSize: 16,
                    letterSpacing: 0.3,
                    color: color,
                  ),
                ),
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 3),
              Icon(
                PhosphorIconsThin.caretUp,
                size: 13,
                color: color.withValues(alpha: 0.65),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// The four buttons of the bar's top row when it is about the room's sounds;
/// the list of them opens from the name between.
List<Widget> soundButtons(SoundPlayer<Object> sound) => [
  RoomIcon(
    'roomMute',
    sound.muted ? 'Sound on' : 'Mute',
    sound.muted
        ? PhosphorIconsThin.speakerSlash
        : PhosphorIconsThin.speakerHigh,
    () => sound.setMuted(!sound.muted),
  ),
  RoomIcon(
    'roomPrev',
    'Previous sound',
    PhosphorIconsThin.skipBack,
    sound.previous,
  ),
  RoomIcon('roomNext', 'Next sound', PhosphorIconsThin.skipForward, sound.next),
  RoomIcon(
    'roomPause',
    sound.paused ? 'Play' : 'Pause',
    sound.paused ? PhosphorIconsThin.play : PhosphorIconsThin.pause,
    sound.togglePlay,
  ),
];

/// Words that fit [child]'s place whatever the letter size: as wide as the
/// letters are large, so that larger ones do not end up smaller.
class RoomWords extends StatelessWidget {
  const RoomWords({super.key, required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth:
            width * math.max(1.0, MediaQuery.textScalerOf(context).scale(1)),
      ),
      child: child,
    ),
  );
}

/// Words that scroll when they are too long for their place, in the middle of it
/// when they are not, with the bar to be seen in [color].
class RoomScroll extends StatefulWidget {
  const RoomScroll({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  State<RoomScroll> createState() => _RoomScrollState();
}

class _RoomScrollState extends State<RoomScroll> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawScrollbar(
    controller: _scroll,
    thumbVisibility: true,
    thumbColor: widget.color,
    thickness: 3,
    radius: const Radius.circular(2),
    child: LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Center(child: widget.child),
        ),
      ),
    ),
  );
}

/// Where a room's step-by-step was left, so that coming back goes on from there.
/// It is forgotten after half a day: yesterday's is over.
class RoomBookmark {
  const RoomBookmark(this.room);

  final String room;

  static const _good = Duration(hours: 12);

  /// What was under way and at which step, or null.
  Future<(String, int)?> read(DateTime now) async {
    final p = await SharedPreferences.getInstance();
    final id = p.getString('$room.id'), at = p.getInt('$room.at');
    if (id == null || at == null) return null;
    final age = now.difference(DateTime.fromMillisecondsSinceEpoch(at));
    if (age.isNegative || age > _good) return null;
    return (id, p.getInt('$room.step') ?? 0);
  }

  Future<void> keep(String id, int step, DateTime now) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('$room.id', id);
    await p.setInt('$room.step', step);
    await p.setInt('$room.at', now.millisecondsSinceEpoch);
  }

  Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('$room.id');
    await p.remove('$room.step');
    await p.remove('$room.at');
  }
}

/// [n] of the Vedafolk who are about on [day], others each day.
List<ForestAnimal> friendsOfDay(DateTime day, int n) {
  final d =
      DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  return [
    for (var i = 0; i < n; i++)
      kForestRotation[(d * n + i) % kForestRotation.length],
  ];
}

// ------------------------------------------------------------------ the plate

const kRoomPlateHeight = 45.0;

/// The plate along the top of Today's centrepiece that leads inside. [name] is
/// the room's, as in "the Forest Kitchen".
class RoomPlate extends StatelessWidget {
  const RoomPlate({
    super.key,
    required this.name,
    required this.onEnter,
    this.radius = const BorderRadius.vertical(top: Radius.circular(18)),
  });

  final String name;
  final VoidCallback onEnter;

  /// Round at the top where it lies on the picture's own frame.
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget gem() => Transform.rotate(
      angle: math.pi / 4,
      child: Container(width: 5, height: 5, color: colors.accent),
    );
    return Semantics(
      button: true,
      label: 'Enter $name',
      excludeSemantics: true,
      onTap: onEnter,
      child: GestureDetector(
        key: const Key('enterRoom'),
        behavior: HitTestBehavior.opaque,
        onTap: onEnter,
        child: Container(
          height: kRoomPlateHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: radius,
            border: Border.all(color: colors.accent.withValues(alpha: 0.55)),
          ),
          child: FractionallySizedBox(
            widthFactor: 0.88,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  gem(),
                  const SizedBox(width: 12),
                  Text(
                    'ENTER ${name.toUpperCase()}',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontSize: 14,
                      letterSpacing: 2.8,
                      fontFamily: kDisplayFont,
                      color: colors.accentText,
                    ),
                  ),
                  const SizedBox(width: 12),
                  gem(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
