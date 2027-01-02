// The button at the foot of a Today page: a raised, squared plaque with a gold
// edge and its own icon in a medallion, like the ledges under the newer
// centrepieces. It takes its colours from the app's theme.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../veda_ui.dart';

const kPlaqueButtonHeight = 60.0;

class PlaqueButton extends StatefulWidget {
  const PlaqueButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  /// With the feather pen, for logging and noting.
  const PlaqueButton.quill({
    super.key,
    required this.label,
    required this.onPressed,
  }) : icon = null;

  final String label;

  /// Null draws the quill.
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  State<PlaqueButton> createState() => _PlaqueButtonState();
}

class _PlaqueButtonState extends State<PlaqueButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = colors.accent;
    final top = Color.lerp(colors.card, accent, 0.2)!;
    final bottom = Color.lerp(colors.card, colors.canvasDeep, 0.45)!;
    final radius = BorderRadius.circular(18);
    final quick = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 110);
    return Semantics(
      button: true,
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1,
        duration: quick,
        child: AnimatedContainer(
          duration: quick,
          width: double.infinity,
          height: kPlaqueButtonHeight,
          // light from above; pressed in, it falls the other way
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _pressed ? [bottom, top] : [top, bottom],
            ),
            borderRadius: radius,
            border: Border.all(color: accent, width: 1.4),
            boxShadow: [
              BoxShadow(color: accent.withValues(alpha: 0.16), blurRadius: 16),
              BoxShadow(
                color: Colors.black.withValues(alpha: _pressed ? 0.2 : 0.4),
                blurRadius: _pressed ? 2 : 7,
                offset: Offset(0, _pressed ? 1 : 4),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: widget.onPressed == null
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      widget.onPressed!();
                    },
              onHighlightChanged: (on) => setState(() => _pressed = on),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  // grows with the text size, then shrinks to fit the button
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.canvasDeep.withValues(alpha: 0.6),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.75),
                              width: 0.9,
                            ),
                          ),
                          child: widget.icon == null
                              ? CustomPaint(
                                  size: const Size.square(22),
                                  painter: _Quill(colors.accentText, accent),
                                )
                              : Icon(
                                  widget.icon,
                                  size: 21,
                                  color: colors.accentText,
                                ),
                        ),
                        const SizedBox(width: 11),
                        Text(
                          widget.label,
                          style: TextStyle(
                            fontSize: 19,
                            letterSpacing: 0.4,
                            fontFamily: kDisplayFont,
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The family's feather pen, writing a line (as on Allergy's and Cycle's).
class _Quill extends CustomPainter {
  const _Quill(this.from, this.to);

  final Color from, to;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.shortestSide / 24);
    final gold = LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: [from, to],
    ).createShader(const Rect.fromLTWH(3, 2, 18, 20));
    Paint pen(double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = gold;
    canvas.drawPath(_feather, pen(1.1));
    canvas.drawPath(_lines, pen(0.85));
    canvas.restore();
  }

  /// Notched on one side.
  static final _feather = Path()
    ..moveTo(7.6, 16.2)
    ..cubicTo(6.4, 10.4, 11.4, 4.2, 20.6, 2.8)
    ..cubicTo(20.6, 6.2, 19.4, 8.6, 17.4, 10.2)
    ..lineTo(15.4, 10.6)
    ..lineTo(16.4, 11.2)
    ..cubicTo(14.6, 14.4, 11.4, 16.2, 7.6, 16.2)
    ..close();

  /// Its shaft, and the line it writes.
  static final _lines = Path()
    ..moveTo(4.4, 20.4)
    ..cubicTo(6.6, 15.4, 10.6, 9.6, 16.4, 6)
    ..moveTo(8.6, 20.8)
    ..cubicTo(11, 19.4, 13, 22, 15.4, 20.7)
    ..cubicTo(16.8, 20, 17.8, 20.2, 19, 20.6);

  @override
  bool shouldRepaint(_Quill old) => old.from != from || old.to != to;
}
