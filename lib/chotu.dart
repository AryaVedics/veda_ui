// Chotu the Puppy, up and about, for the rooms. The same puppy as in Véda
// Sleep's Starlight Room (chotu.dart) and Véda Music's room, kept the same so
// Chotu looks alike in every app.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

Paint fillOf(Color c) => Paint()..color = c;
Paint lineOf(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
Paint glowOf(Color c, double blur) => Paint()
  ..color = c
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
void ovalAt(Canvas c, Offset at, double w, double h, Paint p) =>
    c.drawOval(Rect.fromCenter(center: at, width: w, height: h), p);

const _gold = Color(0xFFE2B26E);
const _goldFar = Color(0xFFC4934F);
const _cream = Color(0xFFFFF1D6);
const _brown = Color(0xFFA9683A);
const _dark = Color(0xFF3A2414);

/// How he is holding himself. Everything runs from 0 (not at all) to 1.
class PuppyPose {
  const PuppyPose({
    this.stride = 0,
    this.step = 0,
    this.hop = 0,
    this.sit = 0,
    this.bow = 0,
    this.lie = 0,
    this.reach = 0,
    this.tilt = 0,
    this.wag = 0,
    this.shut = 0,
    this.yawn = 0,
    this.panting = false,
  });

  /// How long his steps are, and where in a step he is, in radians.
  final double stride, step;

  /// How far off the ground he is, in his own size.
  final double hop;
  final double sit, bow, lie;

  /// The head stretched forward, as when he nuzzles.
  final double reach;

  /// The head tipped, and the tail's swing, in radians.
  final double tilt, wag;

  /// The eyes closed, and the mouth open.
  final double shut, yawn;
  final bool panting;
}

Offset _mix(Offset a, Offset b, double u) => Offset.lerp(a, b, u)!;

/// The puppy up and about, his feet on the ground at [at], [way] -1 to look
/// left and 1 to look right.
void paintPuppyAwake(
  Canvas c,
  Offset at,
  double k,
  double way,
  PuppyPose p, {
  bool shadow = true,
}) {
  c.save();
  c.translate(at.dx, at.dy);
  c.scale(k);
  if (shadow) {
    ovalAt(c, Offset.zero, 44, 7, glowOf(const Color(0x66000000), 1.6));
  }
  c.scale(way, 1);
  c.translate(0, -p.hop);

  var body = _mix(const Offset(0, -17), const Offset(-3, -15.5), p.sit);
  body = _mix(body, const Offset(-1, -15), p.bow);
  body = _mix(body, const Offset(-6, -9.5), p.lie);
  body += Offset(0, -p.stride * 0.9 * math.sin(p.step * 2).abs());
  final lean = -0.62 * p.sit * (1 - p.lie) + 0.34 * p.bow * (1 - p.lie);
  var head = _mix(const Offset(15, -29), const Offset(9, -34), p.sit);
  head = _mix(head, const Offset(19, -17), p.bow);
  head = _mix(head, const Offset(13, -12), p.lie);
  head += Offset(p.reach * 5, p.reach * 1.5);
  head += Offset(0, -p.stride * 1.1 * math.sin(p.step * 2 + 0.6).abs());

  // the tail, behind everything
  final rump = _mix(
    body + Offset(-16 * math.cos(lean), -16 * math.sin(lean) - 3),
    const Offset(-25, -11),
    p.lie,
  );
  c.save();
  c.translate(rump.dx, rump.dy);
  c.rotate((0.75 - 0.5 * p.sit) * (1 - p.lie) + p.wag);
  ovalAt(c, const Offset(-4.5, 0), 13, 6.4, fillOf(_gold));
  ovalAt(c, const Offset(-8.6, 0), 5.4, 4.4, fillOf(_cream));
  c.restore();

  // a leg from the body to a foot, with a pale paw
  void leg(Offset hip, Offset foot, Color color) {
    c.drawLine(hip, foot - const Offset(0, 2.6), lineOf(color, 6.4));
    ovalAt(
      c,
      foot + const Offset(1, -2.2),
      8.6,
      4.8,
      fillOf(color == _gold ? _cream : const Color(0xFFE6D2AE)),
    );
  }

  Offset foot(double x, double own) {
    final a = p.step + own;
    final up = p.stride * 3.2 * math.max(0, math.cos(a));
    return Offset(
      x + p.stride * 4.6 * math.sin(a),
      p.hop > 0.5 ? -up * 0.5 : -up,
    );
  }

  final legs = 1 - p.lie;
  if (legs > 0.05) {
    final tuck = Offset(0, 5 * p.lie);
    // the front legs go out before him when he bows
    Offset fore(double x, double own) =>
        _mix(foot(x, own), Offset(x + 11, 0), p.bow);
    final shoulder = _shoulder(body, p) + const Offset(1, 0);
    leg(shoulder + const Offset(3, 0) + tuck, fore(13.5, math.pi), _goldFar);
    if (p.sit < 0.9) {
      final hip = body + Offset(-9, 3 + 3 * p.sit) + tuck;
      leg(hip, foot(-7.5 + p.sit * 4, 0), _goldFar);
    }
  }

  // the body, a pale chest and tummy, and the brown saddle
  c.save();
  c.translate(body.dx, body.dy);
  c.rotate(lean);
  final long = ui.lerpDouble(35, 40, p.lie)!;
  final deep = ui.lerpDouble(18, 20, p.lie)!;
  ovalAt(c, Offset.zero, long, deep, fillOf(_gold));
  c.save();
  c.clipPath(
    Path()..addOval(
      Rect.fromCenter(center: Offset.zero, width: long, height: deep),
    ),
  );
  ovalAt(c, const Offset(4, 8), 28, 10, fillOf(_cream));
  ovalAt(c, const Offset(-5, -7.5), 17, 10, fillOf(_brown));
  c.restore();
  c.restore();

  if (legs > 0.05) {
    final tuck = Offset(0, 5 * p.lie);
    if (p.sit > 0.1) {
      // the haunch he sits on, and the foot before it
      ovalAt(
        c,
        Offset(-8, -8.5 * p.sit),
        17 * p.sit,
        15 * p.sit,
        fillOf(_gold),
      );
      ovalAt(
        c,
        Offset(-11 + 9 * p.sit, -2.2),
        10 * p.sit,
        4.8 * p.sit,
        fillOf(_cream),
      );
    }
    if (p.sit < 0.9) {
      final hip = body + Offset(-12, 3 + 3 * p.sit) + tuck;
      leg(hip, foot(-12 + p.sit * 4, math.pi), _gold);
    }
    final shoulder = _shoulder(body, p);
    leg(shoulder + tuck, _mix(foot(9, 0), const Offset(19, 0), p.bow), _gold);
  }

  _face(c, head, p, way);
  // lying down, his chin is on his paws, as when he sleeps
  final paws = ((p.lie - 0.6) / 0.4).clamp(0.0, 1.0);
  if (paws > 0) {
    for (final dx in const [-4.0, 5.0]) {
      final at = head + Offset(dx, 13);
      ovalAt(c, at, 8 * paws, 5.4 * paws, fillOf(_cream));
      c.drawLine(
        at - Offset(0, 1.6 * paws),
        at + Offset(0, 1.4 * paws),
        lineOf(_brown.withValues(alpha: 0.2 * paws), 0.5),
      );
    }
  }
  c.restore();
}

/// Where the front legs join him: low on the chest when he stands, and well up
/// it when he sits, for his chest rises with his head.
Offset _shoulder(Offset body, PuppyPose p) {
  final standing = body + const Offset(9, 3);
  final sitting = body + const Offset(8, -6);
  return _mix(_mix(standing, sitting, p.sit), body + const Offset(9, 6), p.bow);
}

/// The head: turned a little the way he is going.
void _face(Canvas c, Offset at, PuppyPose p, double way) {
  c.save();
  c.translate(at.dx, at.dy);
  c.rotate(p.tilt);
  final flap =
      0.22 * p.stride * math.sin(p.step * 2) + 0.03 * p.hop.clamp(0, 12);
  for (final sx in const [-1.0, 1.0]) {
    c.save();
    c.translate(sx * 9.6, -6);
    c.rotate(sx * (-0.32 - flap));
    ovalAt(c, const Offset(0, 6), 9, 16, fillOf(_brown));
    c.restore();
  }
  c.drawCircle(Offset.zero, 12.5, fillOf(_gold));
  // everything on the face sits towards the way he looks
  c.translate(1.8 * (1 - p.lie), 0);
  ovalAt(c, const Offset(0, -6.5), 5, 10, fillOf(_cream));
  ovalAt(c, const Offset(0, 5.4), 15, 10.5, fillOf(_cream));
  // his patch is always round the eye on our left, though the rest of him is
  // drawn mirrored when he looks that way
  ovalAt(c, Offset(-5.2 * way, -1.6), 8.8, 8.6, fillOf(_brown));
  for (final sx in const [-1.0, 1.0]) {
    final e = Offset(sx * 5, -1.4);
    if (p.shut > 0.5) {
      // happily shut while awake, drooping when he sleeps
      final sleepy = p.lie > 0.5;
      c.drawArc(
        Rect.fromCenter(center: e, width: 5.4, height: 4),
        sleepy ? 0.15 : math.pi + 0.15,
        2.8,
        false,
        lineOf(_dark, 1.1),
      );
    } else {
      ovalAt(c, e, 4.5, 5.4 * (1 - p.shut), fillOf(const Color(0xFF2A1A14)));
      c.drawCircle(e + const Offset(0.9, -1.2), 1, fillOf(Colors.white));
      c.drawCircle(
        e + const Offset(-0.7, 1.1),
        0.5,
        fillOf(const Color(0xB3FFFFFF)),
      );
    }
    c.drawCircle(Offset(sx * 8.6, 3.6), 2.2, fillOf(const Color(0x66F08A8A)));
  }
  // the mouth: a smile, a pink tongue, or a yawn
  if (p.yawn > 0.05) {
    ovalAt(
      c,
      Offset(0, 7.4 + p.yawn),
      5.6,
      7 * p.yawn,
      fillOf(const Color(0xFF6E2A2E)),
    );
    ovalAt(
      c,
      Offset(0, 8.8 + p.yawn * 1.4),
      3.6,
      3.4 * p.yawn,
      fillOf(const Color(0xFFF08A98)),
    );
  } else {
    if (p.panting) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-1.7, 7, 3.6, 5),
          const Radius.circular(1.8),
        ),
        fillOf(const Color(0xFFF08A98)),
      );
    }
    for (final sx in const [-1.0, 1.0]) {
      c.drawArc(
        Rect.fromCenter(center: Offset(sx * 1.9, 6), width: 3.8, height: 3.2),
        0.1,
        2.9,
        false,
        lineOf(_dark, 0.8),
      );
    }
  }
  ovalAt(c, const Offset(0, 3.3), 5.2, 3.7, fillOf(const Color(0xFF2A1A14)));
  ovalAt(c, const Offset(-0.9, 2.6), 1.6, 0.9, fillOf(const Color(0x88FFFFFF)));
  c.restore();
}
