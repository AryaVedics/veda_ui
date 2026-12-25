// The charts the companion apps draw from Véda's readings and their own
// entries. Charts live here, in the apps, never in Véda itself.
//
// Descriptive only: an average on days with both a reading and an entry, with
// how many days it rests on. Every chart says it shows a difference and not a
// cause, because a handful of days can look like a pattern and prove nothing.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'brand.dart';
import 'common.dart';
import 'logo_menu.dart' show SocialLinksRow;
import 'theme.dart';
import 'scaled_box.dart';
import 'chart_gradient.dart';
import 'chart_carousel.dart';

/// "A difference, not proof of a cause."
class ChartCaveat extends StatelessWidget {
  const ChartCaveat(this.extra, {super.key, this.difference = true});

  /// Whether the chart compares things. A plain reading has no difference to
  /// explain, so it says only [extra].
  final bool difference;

  /// What the figures rest on, e.g. "Days with both a Véda reading and a check-in."
  final String extra;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 10, 2, 0),
    child: Text(
      difference ? '$extra A difference, not proof of a cause.' : extra,
      style: TextStyle(
        fontSize: 11.5,
        height: 1.4,
        color: context.colors.textMuted,
      ),
    ),
  );
}

/// One day on the trend chart.
/// A coloured mark under a day: a dot, or a diamond for something of a
/// different kind. An app uses one colour for each thing it marks, so the marks
/// can be told apart.
class TrendMark {
  const TrendMark(this.color, {this.diamond = false});

  final Color color;
  final bool diamond;
}

class TrendDay {
  const TrendDay(
    this.day, {
    this.score,
    this.bar,
    this.marked = false,
    this.marks = const [],
  });

  final DateTime day;

  /// The day's average Skin Score.
  final double? score;

  /// A second series drawn as bars (UV peak).
  final double? bar;

  /// A dot under the day (sunscreen on).
  final bool marked;

  /// Coloured marks under the day, side by side (up to three are drawn). They
  /// take the place of the plain dot.
  final List<TrendMark> marks;
}

/// The Skin Score as a gold line over bars and dots from the app's own data.
class TrendChart extends StatelessWidget {
  const TrendChart({
    super.key,
    required this.days,
    this.barLabel,
    this.markLabel,
    this.scoreLabel = 'Skin Score',
  });

  final List<TrendDay> days;

  /// What the line is called in the key: the Skin Score, or one measurement.
  final String scoreLabel;

  /// What the bars are, and what the dots are; null leaves that out of the key.
  final String? barLabel;
  final String? markLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget key(Widget swatch, String t) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        swatch,
        const SizedBox(width: 6),
        Text(t, style: TextStyle(fontSize: 12, color: colors.textSecondary)),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ScaledBox(
          designWidth: 350,
          designHeight: 170,
          child: CustomPaint(painter: _TrendPainter(days, colors)),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            key(
              Container(width: 20, height: 3, color: colors.accent),
              scoreLabel,
            ),
            if (barLabel != null)
              key(
                Container(
                  width: 12,
                  height: 11,
                  decoration: BoxDecoration(
                    color: colors.textMuted.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                barLabel!,
              ),
            if (markLabel != null)
              key(
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: colors.accentText,
                    shape: BoxShape.circle,
                  ),
                ),
                markLabel!,
              ),
          ],
        ),
      ],
    );
  }
}

// The dots on a trend line, kept small so the line is what the eye follows:
// one for every reading, and a slightly larger ringed one for the latest.
// Véda's own Trends chart (flutter_app/lib/widgets/trend_chart.dart) draws the
// same sizes; change both together.
const double _readingDot = 2.5;
const double _latestDot = 4;
const double _latestRing = 6.5;

class _TrendPainter extends CustomPainter {
  _TrendPainter(this.days, this.colors);

  final List<TrendDay> days;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;
    final n = days.length;
    final w = size.width / n;
    final plotH = size.height - 22; // room for the dots underneath

    // Faint guides at 0, 50 and 100, as Véda's own Trends chart has.
    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = colors.divider;
    for (final v in const [0.0, 50.0, 100.0]) {
      final gy = _scoreY(v, plotH);
      canvas.drawLine(Offset(0, gy), Offset(size.width, gy), grid);
    }
    final maxBar = days
        .map((d) => d.bar ?? 0)
        .fold<double>(0, (a, b) => a > b ? a : b);

    // Bars first, so the line sits on top.
    final barPaint = Paint()..color = colors.textMuted.withValues(alpha: 0.55);
    for (var i = 0; i < n; i++) {
      final b = days[i].bar;
      if (b == null || maxBar == 0) continue;
      final h = (b / maxBar) * plotH * 0.55;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * w + 1.5, plotH - h, w - 3, h),
          const Radius.circular(2),
        ),
        barPaint,
      );
    }

    // The score line, on the same fixed 0-100 range as Véda's own chart, so a
    // few points either way read as the small change they are.
    final scores = [
      for (final d in days)
        if (d.score != null) d.score!,
    ];
    if (scores.isNotEmpty) {
      double y(double s) => _scoreY(s, plotH);
      final line = Paint()
        ..color = colors.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;
      final points = <Offset>[];
      for (var i = 0; i < n; i++) {
        final s = days[i].score;
        if (s == null) continue;
        points.add(Offset(i * w + w / 2, y(s)));
      }
      final last = points.isEmpty ? null : points.last;
      if (points.isNotEmpty && points.first.dx > w) {
        _drawDashedLine(
          canvas,
          Offset(0, points.first.dy),
          Offset(points.first.dx, points.first.dy),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = colors.accent.withValues(alpha: 0.4),
        );
      }
      final path = _smoothPath(points);
      // The line fades from faint at the oldest reading to full at the latest.
      final x0 = points.isEmpty ? 0.0 : points.first.dx;
      final x1 = points.isEmpty ? 1.0 : points.last.dx;
      if (x1 - x0 > 1) {
        line.shader = fadeAcross(colors.accent)
            .createShader(Rect.fromLTRB(x0, 0, x1, size.height));
      }
      canvas.drawPath(path, line);
      // a dot on every reading and a ringed marker on the latest, as Véda's
      // own Trends chart draws them, each as strong as the line beside it
      for (final p in points.take(points.length - 1)) {
        final t = x1 - x0 > 1 ? ((p.dx - x0) / (x1 - x0)).clamp(0.0, 1.0) : 1.0;
        canvas.drawCircle(
          p,
          _readingDot,
          Paint()
            ..color = Color.lerp(fadeStart(colors.accent), colors.accent, t)!,
        );
      }
      if (last != null) {
        canvas.drawCircle(last, _latestDot, Paint()..color = kMarkerWhite);
        canvas.drawCircle(
          last,
          _latestRing,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3
            ..color = kMarkerWhite.withValues(alpha: 0.7),
        );
      }
    }

    // Marks under the days that have one: coloured ones where an app gave them,
    // else the plain dot.
    final dot = Paint()..color = colors.accentText;
    for (var i = 0; i < n; i++) {
      final marks = days[i].marks.take(3).toList();
      final cx = i * w + w / 2;
      final cy = size.height - 6;
      if (marks.isNotEmpty) {
        const gap = 8.0;
        final start = cx - gap * (marks.length - 1) / 2;
        for (var k = 0; k < marks.length; k++) {
          final m = marks[k];
          final c = Offset(start + k * gap, cy);
          final paint = Paint()..color = m.color;
          if (m.diamond) {
            canvas.drawPath(
              Path()
                ..moveTo(c.dx, c.dy - 4.2)
                ..lineTo(c.dx + 4.2, c.dy)
                ..lineTo(c.dx, c.dy + 4.2)
                ..lineTo(c.dx - 4.2, c.dy)
                ..close(),
              paint,
            );
          } else {
            canvas.drawCircle(c, 3.4, paint);
          }
        }
      } else if (days[i].marked) {
        canvas.drawCircle(Offset(cx, cy), 3, dot);
      }
    }
  }

  /// Where a score sits: 0 at the bottom and 100 at the top of the plot, with
  /// a little room above and below (as Véda's Trends chart).
  static double _scoreY(double score, double plotH) =>
      12 + (plotH - 24) * (1 - (score / 100).clamp(0.0, 1.0));

  /// A dashed line, for the stretch before the first reading.
  void _drawDashedLine(Canvas canvas, Offset from, Offset to, Paint paint) {
    const dash = 5.0, gap = 4.0;
    final total = (to - from).distance;
    if (total <= 0) return;
    final dir = (to - from) / total;
    var covered = 0.0;
    while (covered < total) {
      final end = covered + dash < total ? covered + dash : total;
      canvas.drawLine(from + dir * covered, from + dir * end, paint);
      covered = end + gap;
    }
  }

  Path _smoothPath(List<Offset> points) => softLinePath(points);

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.days != days || old.colors != colors;
}

/// The card around a chart, with its title and a quiet explainer, and the
/// gentle empty state when there is nothing to chart yet.
class ChartCard extends StatelessWidget {
  const ChartCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.empty,
  });

  final String title;
  final String subtitle;
  final Widget child;

  /// Shown instead of [child] when there is nothing to chart yet.
  final String? empty;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // In a carousel the carousel shows the title as its dropdown instead.
    final titleHere = !ChartCarouselScope.titleInHeaderOf(context);
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (titleHere) ...[
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontFamily: kDisplayFont,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 3),
          ],
          Text(
            subtitle,
            style: TextStyle(fontSize: 12.5, color: colors.textMuted),
          ),
          const SizedBox(height: 12),
          if (empty != null)
            Text(
              empty!,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: colors.textSecondary,
              ),
            )
          else
            child,
        ],
      ),
    );
  }
}

/// The app's own mark, wordmark and the meaning of the name, at the bottom of
/// Profile, as in Véda (profile_screen.dart): a quiet footer, not tappable.
class BrandFooter extends StatelessWidget {
  const BrandFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brand = VedaBrandScope.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 8),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // the accounts, in gold above the mark, as at the foot of Véda's Profile
            const SocialLinksRow(gold: true),
            const SizedBox(height: 18),
            Image.asset(brand.markAsset, width: 140, height: 140),
            const SizedBox(height: 8),
            Text(
              'VÉDA ${brand.word}',
              style: TextStyle(
                fontSize: 20,
                fontFamily: kDisplayFont,
                letterSpacing: 2.5,
                color: colors.textPrimary,
                height: 1,
              ),
            ),
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                style: TextStyle(
                  fontSize: 11,
                  fontFamily: kDisplayFont,
                  color: colors.textMuted,
                ),
                children: const [
                  TextSpan(
                    text: '/VAY-duh/ ',
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                  TextSpan(text: '· noun'),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Sanskrit: sacred knowledge; wisdom.',
              style: TextStyle(
                fontSize: 10.5,
                fontFamily: kDisplayFont,
                letterSpacing: 0.2,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One cubic piece of a soft line: from the previous point, steered by [c1]
/// and [c2], to [to].
typedef SoftSegment = ({Offset c1, Offset c2, Offset to});

/// Véda's trend curve: a soft line that passes exactly through every point,
/// with no corners and no overshoot (it never swells above a high reading or
/// below a low one). A monotone cubic (Fritsch-Carlson): each point's slope is
/// the average of the slopes either side, flattened at a peak or dip and
/// limited so the curve cannot bulge. The points must run left to right.
/// Mirrors Véda's trend_chart.dart; change both together. Every companion
/// app's trend line, and Routine's PDF, use this.
List<SoftSegment> softLineSegments(List<Offset> points) {
  final n = points.length;
  if (n < 2) return const [];
  final h = [for (var i = 0; i < n - 1; i++) points[i + 1].dx - points[i].dx];
  final d = [
    for (var i = 0; i < n - 1; i++)
      h[i] == 0 ? 0.0 : (points[i + 1].dy - points[i].dy) / h[i],
  ];
  final m = List<double>.filled(n, 0);
  m[0] = d[0];
  m[n - 1] = d[n - 2];
  for (var i = 1; i < n - 1; i++) {
    m[i] = d[i - 1] * d[i] <= 0 ? 0 : (d[i - 1] + d[i]) / 2;
  }
  for (var i = 0; i < n - 1; i++) {
    if (d[i] == 0) {
      m[i] = 0;
      m[i + 1] = 0;
      continue;
    }
    final a = m[i] / d[i];
    final b = m[i + 1] / d[i];
    final s = a * a + b * b;
    if (s > 9) {
      final t = 3 / math.sqrt(s);
      m[i] = t * a * d[i];
      m[i + 1] = t * b * d[i];
    }
  }
  return [
    for (var i = 0; i < n - 1; i++)
      (
        c1: Offset(points[i].dx + h[i] / 3, points[i].dy + m[i] * h[i] / 3),
        c2: Offset(
          points[i + 1].dx - h[i] / 3,
          points[i + 1].dy - m[i + 1] * h[i] / 3,
        ),
        to: points[i + 1],
      ),
  ];
}

/// The soft line through [points] as a Path (see [softLineSegments]).
Path softLinePath(List<Offset> points) {
  final path = Path();
  if (points.isEmpty) return path;
  path.moveTo(points.first.dx, points.first.dy);
  for (final s in softLineSegments(points)) {
    path.cubicTo(s.c1.dx, s.c1.dy, s.c2.dx, s.c2.dy, s.to.dx, s.to.dy);
  }
  return path;
}
