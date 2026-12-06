// A jar's contents, drawn as pieces of one ingredient heaped from the bottom:
// a soft mound of powder, or grains, round seeds, beans, pods, leaves or stars. Véda
// Kitchen's region jars and Véda Pantry's shelves both fill their jars with it,
// so the two kitchens' jars look alike.

import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// The shapes the pieces take.
enum JarShape { powder, star, grain, round, pod, bean, leaf }

/// One ingredient's look in a jar.
class JarFill {
  const JarFill(this.shape, this.colour, this.deep, this.size);
  final JarShape shape;

  /// The pieces' colour, and the darker one of their edges and the gaps.
  final Color colour, deep;

  /// A piece's size, as a part of the jar's width.
  final double size;
}

/// Fills [area] (the lower part of a jar) with pieces of [item], heaped from
/// the bottom; [seed] keeps the heap the same from frame to frame.
void paintJarFill(
  Canvas canvas,
  JarFill item,
  Rect area,
  double k, {
  int seed = 0,
}) {
  final r = math.Random(seed);
  final w = area.width;
  final piece = w * item.size;
  final fill = Paint()..color = item.colour;
  final edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.6 * k
    ..color = item.deep;

  if (item.shape == JarShape.powder) {
    // a soft mound, with a little grain in it
    final mound = Path()
      ..moveTo(area.left, area.bottom)
      ..lineTo(area.left, area.top + w * 0.28)
      ..quadraticBezierTo(
        area.center.dx,
        area.top - w * 0.2,
        area.right,
        area.top + w * 0.28,
      )
      ..lineTo(area.right, area.bottom)
      ..close();
    canvas.drawPath(mound, fill);
    for (var i = 0; i < 26; i++) {
      canvas.drawCircle(
        Offset(
          area.left + r.nextDouble() * w,
          area.top + w * 0.2 + r.nextDouble() * (area.height - w * 0.2),
        ),
        0.8 * k,
        Paint()
          ..color = i.isEven
              ? item.deep
              : Color.lerp(item.colour, const Color(0xFFFFFFFF), 0.45)!,
      );
    }
    return;
  }

  // a dark bed behind the pieces, so no gaps show glass among them
  canvas.drawRect(
    Rect.fromLTRB(area.left, area.top + piece * 0.6, area.right, area.bottom),
    Paint()..color = item.deep.withValues(alpha: 0.75),
  );
  // heaped from the bottom up, row upon row, each a little out of line
  final flat = item.shape == JarShape.pod || item.shape == JarShape.leaf;
  final step = piece * (flat ? 0.45 : 0.72);
  var row = 0;
  for (
    var y = area.bottom - piece * 0.35;
    y > area.top + piece * 0.2;
    y -= step, row++
  ) {
    for (
      var x = area.left + (row.isOdd ? 0.0 : step / 2);
      x <= area.right + 0.1;
      x += piece * 0.8
    ) {
      final at = Offset(
        x + (r.nextDouble() - 0.5) * piece * 0.35,
        y + (r.nextDouble() - 0.5) * piece * 0.3,
      );
      final turn = (r.nextDouble() - 0.5) * math.pi;
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(turn);
      switch (item.shape) {
        case JarShape.round:
          canvas.drawCircle(Offset.zero, piece / 2, fill);
          canvas.drawCircle(Offset.zero, piece / 2, edge);
          canvas.drawCircle(
            Offset(-piece * 0.14, -piece * 0.14),
            piece * 0.1,
            Paint()..color = const Color(0x66FFFFFF),
          );
        case JarShape.bean:
          final oval = Rect.fromCenter(
            center: Offset.zero,
            width: piece,
            height: piece * 0.68,
          );
          canvas.drawOval(oval, fill);
          canvas.drawOval(oval, edge);
          canvas.drawCircle(
            Offset(-piece * 0.18, -piece * 0.1),
            piece * 0.08,
            Paint()..color = const Color(0x77FFFFFF),
          );
        case JarShape.grain:
          final oval = Rect.fromCenter(
            center: Offset.zero,
            width: piece,
            height: piece * 0.44,
          );
          canvas.drawOval(oval, fill);
          canvas.drawOval(oval, edge);
        case JarShape.pod:
          final pod = Path()
            ..moveTo(-piece / 2, 0)
            ..quadraticBezierTo(-piece * 0.1, -piece * 0.3, piece / 2, 0)
            ..quadraticBezierTo(-piece * 0.1, piece * 0.14, -piece / 2, 0)
            ..close();
          canvas.drawPath(pod, fill);
          canvas.drawPath(pod, edge);
        case JarShape.leaf:
          // a pointed leaf with its midrib
          final leaf = Path()
            ..moveTo(-piece / 2, 0)
            ..quadraticBezierTo(0, -piece * 0.4, piece / 2, 0)
            ..quadraticBezierTo(0, piece * 0.4, -piece / 2, 0)
            ..close();
          canvas.drawPath(leaf, fill);
          canvas.drawPath(leaf, edge);
          canvas.drawLine(
            Offset(-piece * 0.46, 0),
            Offset(piece * 0.44, 0),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.5 * k
              ..color = Color.lerp(item.colour, item.deep, 0.7)!,
          );
        case JarShape.star:
          for (var p = 0; p < 7; p++) {
            canvas.save();
            canvas.rotate(p * 2 * math.pi / 7);
            final arm = Rect.fromCenter(
              center: Offset(piece * 0.28, 0),
              width: piece * 0.5,
              height: piece * 0.2,
            );
            canvas.drawOval(arm, fill);
            canvas.drawOval(arm, edge);
            canvas.restore();
          }
          canvas.drawCircle(
            Offset.zero,
            piece * 0.1,
            Paint()..color = const Color(0xFFD9A86A),
          );
        case JarShape.powder:
          break;
      }
      canvas.restore();
    }
  }
}
