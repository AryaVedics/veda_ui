// What makes a centrepiece and its buttons on Today one piece, and keeps the
// page still: the picture's own ground carries on behind the buttons at its
// foot, inside one gold frame, and a page that does not fit is drawn smaller
// instead of scrolling.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../veda_ui.dart';

/// Today, never scrolled. [child] needs [least] logical pixels of height with
/// letters of the usual size; where there is less, all of it is drawn smaller.
/// Larger letters count here up to [_most] only, or there would be no picture.
class LockedPage extends StatelessWidget {
  const LockedPage({super.key, required this.least, required this.child});

  final double least;
  final Widget child;

  static const _most = 1.3;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: _most,
    child: LayoutBuilder(
      builder: (context, box) {
        final need =
            least * math.max(1.0, MediaQuery.textScalerOf(context).scale(1));
        if (box.maxHeight >= need || box.maxHeight <= 0) return child;
        return FittedBox(
          child: SizedBox(
            width: box.maxWidth * need / box.maxHeight,
            height: need,
            child: child,
          ),
        );
      },
    ),
  );
}

/// How tall a [FootFade] usually is.
const kFootFade = 26.0;

/// Laid over the lowest part of a picture, so that it runs into [ground], the
/// colour its buttons stand on.
class FootFade extends StatelessWidget {
  const FootFade(this.ground, {super.key, this.height = kFootFade});

  final Color ground;
  final double height;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ground.withValues(alpha: 0), ground],
        ),
      ),
    ),
  );
}

/// The one gold frame round a picture and its foot, laid over both.
class CenterpieceFrame extends StatelessWidget {
  const CenterpieceFrame({
    super.key,
    this.radius = const BorderRadius.vertical(bottom: Radius.circular(16)),
  });

  final BorderRadius radius;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: context.colors.accent.withValues(alpha: 0.7)),
      ),
    ),
  );
}

/// A whole centrepiece for one with no frame of its own: the way into its room
/// along the top if it has one, the scene, and its buttons on the ground below.
class CenterpieceCard extends StatelessWidget {
  const CenterpieceCard({
    super.key,
    this.plate,
    required this.scene,
    required this.foot,
  });

  final Widget? plate;
  final Widget scene, foot;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final edge = BorderRadius.circular(22);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: edge,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.card.withValues(alpha: 0.4),
            colors.canvasDeep.withValues(alpha: 0.65),
          ],
        ),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: edge,
        border: Border.all(color: colors.accent.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?plate,
          Expanded(child: scene),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: foot,
          ),
        ],
      ),
    );
  }
}
