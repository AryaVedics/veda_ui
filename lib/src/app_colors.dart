// Design tokens, shared by every Véda app.
//
// Colors are defined once here and referenced everywhere else; never
// hardcode a hex in a widget. That keeps the palette rules enforceable:
//
//   base    canvas, cards, chrome, supporting text, neutral states (each
//           app's own hue: indigo, peacock, nightfall, wine, umber)
//   gold    readings, the primary action, active selection, and anything
//           asking for attention (the same in every app)
//   magenta anything drawn over a camera feed or a photograph
//
// NO COLOR ENCODES VALENCE. A high number and a low number are the same gold;
// color that means "good" or "bad" is a claim made visually, without the
// words that would qualify it.
//
// Each palette is Véda's indigo with the hue turned and the lightness kept,
// so text contrast is the same in every app (checked in
// test/palette_contrast_test.dart: body text at least 4.5:1 on cards).

import 'package:flutter/material.dart';

/// The warm white every chart marks its leading edge with.
const kMarkerWhite = Color(0xFFFFFDF5);

class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.canvasDeep,
    required this.card,
    required this.cardSunken,
    required this.accent,
    required this.accentDim,
    required this.accentText,
    required this.onAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.divider,
    required this.overlay,
    required this.overlayLight,
    this.gleam = false,
    this.light = false,
    this.marble = false,
  });

  final Color canvas;

  /// Darker canvas, for the corners of the backdrop and camera screens.
  final Color canvasDeep;
  final Color card;

  /// Recessed fill: progress tracks, inactive chips, text fields.
  final Color cardSunken;
  final Color accent;

  /// Dim accent: unfilled ring, selected chip background.
  final Color accentDim;

  /// Lighter accent for text (the fill tone fails contrast as text).
  final Color accentText;

  /// Text and icons sitting ON the accent fill.
  final Color onAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color divider;

  /// Magenta. Camera guides and photo overlays only.
  final Color overlay;
  final Color overlayLight;

  /// A polished, metallic base (a copper pot): the backdrop carries a soft
  /// sheen, a bright streak and a bloom of light, as on shiny cookware.
  final bool gleam;

  /// A light palette: dark ink on a pale canvas (the others are dark).
  final bool light;

  /// White marble with gold veins behind the pages (see [CanvasBackdrop]).
  /// Always a [light] palette.
  final bool marble;

  static const _accent = Color(0xFFD9B863);
  static const _accentDim = Color(0xFF544019);
  static const _accentText = Color(0xFFE8C86A);
  static const _onAccent = Color(0xFF3A2E10);
  static const _overlay = Color(0xFFED93B1);
  static const _overlayLight = Color(0xFFF4C0D1);

  /// Véda itself: deep indigo.
  static const midnight = AppColors(
    canvas: Color(0xFF221A4A),
    canvasDeep: Color(0xFF1A1440),
    card: Color(0xFF312666),
    cardSunken: Color(0xFF291F58),
    accent: _accent,
    accentDim: _accentDim,
    accentText: _accentText,
    onAccent: _onAccent,
    textPrimary: Color(0xFFEEEAFC),
    textSecondary: Color(0xFFC9BEF0),
    textMuted: Color(0xFFA99BE0),
    divider: Color(0xFF3B2F7A),
    overlay: _overlay,
    overlayLight: _overlayLight,
  );

  /// Véda Routine: peacock blue.
  static const peacock = AppColors(
    canvas: Color(0xFF163B4E),
    canvasDeep: Color(0xFF113243),
    card: Color(0xFF21526B),
    cardSunken: Color(0xFF1B465C),
    accent: _accent,
    accentDim: _accentDim,
    accentText: _accentText,
    onAccent: _onAccent,
    textPrimary: Color(0xFFE9F6FD),
    textSecondary: Color(0xFFBAE1F4),
    textMuted: Color(0xFF96CBE5),
    divider: Color(0xFF296380),
    overlay: _overlay,
    overlayLight: _overlayLight,
  );

  /// Véda Lifestyle: midnight blue (the night sky behind its stars).
  static const nightfall = AppColors(
    canvas: Color(0xFF0F1D3F),
    canvasDeep: Color(0xFF09122B),
    card: Color(0xFF1A3166),
    cardSunken: Color(0xFF142757),
    accent: _accent,
    accentDim: _accentDim,
    accentText: _accentText,
    onAccent: _onAccent,
    textPrimary: Color(0xFFEAF1FC),
    textSecondary: Color(0xFFC2D2EC),
    textMuted: Color(0xFF96ACD4),
    divider: Color(0xFF2B4580),
    overlay: _overlay,
    overlayLight: _overlayLight,
  );

  /// Véda Cycle: deep wine.
  static const wine = AppColors(
    canvas: Color(0xFF461E33),
    canvasDeep: Color(0xFF3D172B),
    card: Color(0xFF612B48),
    cardSunken: Color(0xFF54233D),
    accent: _accent,
    accentDim: _accentDim,
    accentText: _accentText,
    onAccent: _onAccent,
    textPrimary: Color(0xFFFBEBF4),
    textSecondary: Color(0xFFECC2D8),
    textMuted: Color(0xFFDBA0BF),
    divider: Color(0xFF743557),
    overlay: _overlay,
    overlayLight: _overlayLight,
  );

  /// Véda Sun: warm umber.
  static const umber = AppColors(
    canvas: Color(0xFF45311F),
    canvasDeep: Color(0xFF3C2918),
    card: Color(0xFF60442C),
    cardSunken: Color(0xFF523A25),
    accent: _accent,
    accentDim: _accentDim,
    accentText: _accentText,
    onAccent: _onAccent,
    textPrimary: Color(0xFFFAF3EC),
    textSecondary: Color(0xFFEBD6C3),
    textMuted: Color(0xFFD9BCA2),
    divider: Color(0xFF735337),
    overlay: _overlay,
    overlayLight: _overlayLight,
  );

  /// Chilli, a spice red. Not used by an app yet; kept for the next one. Clearly red (hue about 5°), so it is
  /// never mistaken for Cycle's wine (about 330°) or Sun's umber (about 28°).
  static const chilli = AppColors(
    canvas: Color(0xFF5A1A14),
    canvasDeep: Color(0xFF4C140F),
    card: Color(0xFF78281F),
    cardSunken: Color(0xFF69211A),
    accent: _accent,
    accentDim: _accentDim,
    accentText: _accentText,
    onAccent: _onAccent,
    textPrimary: Color(0xFFFDEEEA),
    textSecondary: Color(0xFFF3CABF),
    textMuted: Color(0xFFE6A99B),
    divider: Color(0xFF8E3528),
    overlay: _overlay,
    overlayLight: _overlayLight,
  );

  /// Véda Hair: henna, a red-orange like hennaed hair (a chilli leaning toward
  /// orange: hue about 12 degrees where the chilli is about 5), clear of
  /// Kitchen's copper, Sun's umber and Cycle's wine.
  static const henna = AppColors(
    canvas: Color(0xFF6B2A14),
    canvasDeep: Color(0xFF5A210F),
    card: Color(0xFF8A3A1E),
    cardSunken: Color(0xFF77311A),
    accent: _accent,
    accentDim: _accentDim,
    accentText: _accentText,
    onAccent: _onAccent,
    textPrimary: Color(0xFFFEF0E6),
    textSecondary: Color(0xFFF6D2BE),
    textMuted: Color(0xFFEDBEAA),
    divider: Color(0xFFA0462A),
    overlay: _overlay,
    overlayLight: _overlayLight,
  );

  /// Véda Kitchen: bright copper, like a polished pot or kettle, with a gleam
  /// (see [gleam]). The cards sit a step deeper than the canvas, so cream text
  /// on them keeps its contrast on a mid-tone base.
  static const copper = AppColors(
    canvas: Color(0xFF904C25),
    canvasDeep: Color(0xFF7A3E1C),
    card: Color(0xFF7C411E),
    cardSunken: Color(0xFF6C3517),
    accent: Color(0xFFF2D58A),
    accentDim: Color(0xFF7E5A30),
    accentText: Color(0xFFFFE6A0),
    onAccent: Color(0xFF3A2410),
    textPrimary: Color(0xFFFFF7EE),
    textSecondary: Color(0xFFFAE8D6),
    textMuted: Color(0xFFF0D4BB),
    divider: Color(0xFFB8703F),
    overlay: Color(0xFFF2C79C),
    overlayLight: Color(0xFFFAE0C4),
    gleam: true,
  );

  /// Véda Allergy: moss, a deep olive green (hue about 85°), so it is never
  /// mistaken for Routine's peacock blue-green (about 200°) or Sun's umber.
  /// Provisional until the owner confirms the colour.
  static const moss = AppColors(
    canvas: Color(0xFF2F3B1E),
    canvasDeep: Color(0xFF27321A),
    card: Color(0xFF45542C),
    cardSunken: Color(0xFF3A4825),
    accent: _accent,
    accentDim: _accentDim,
    accentText: _accentText,
    onAccent: _onAccent,
    textPrimary: Color(0xFFF4F6EA),
    textSecondary: Color(0xFFDDE3C6),
    textMuted: Color(0xFFC2CBA3),
    divider: Color(0xFF5A6B3A),
    overlay: _overlay,
    overlayLight: _overlayLight,
  );

  /// White marble shot through with gold: a warm white canvas, white cards, deep
  /// plum ink, and a gold deep enough to read as text on white (the family's
  /// bright gold fails contrast there).
  static const marbleWhite = AppColors(
    canvas: Color(0xFFF8F6F1),
    canvasDeep: Color(0xFFE8E4DB),
    card: Color(0xFFFFFFFF),
    cardSunken: Color(0xFFF0E9DF),
    accent: Color(0xFFC9A24B),
    accentDim: Color(0xFFEBDAB0),
    accentText: Color(0xFF7A5A12),
    onAccent: Color(0xFF3A1530),
    textPrimary: Color(0xFF2E1226),
    textSecondary: Color(0xFF5C3950),
    textMuted: Color(0xFF7F6074),
    divider: Color(0xFFE2D2AE),
    overlay: _overlay,
    overlayLight: _overlayLight,
    light: true,
    marble: true,
  );

  static const all = {
    'midnight': midnight,
    'peacock': peacock,
    'nightfall': nightfall,
    'wine': wine,
    'umber': umber,
    'chilli': chilli,
    'henna': henna,
    'copper': copper,
    'moss': moss,
    'marble': marbleWhite,
  };

  @override
  AppColors copyWith({
    Color? canvas,
    Color? canvasDeep,
    Color? card,
    Color? cardSunken,
    Color? accent,
    Color? accentDim,
    Color? accentText,
    Color? onAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? divider,
    Color? overlay,
    Color? overlayLight,
    bool? gleam,
    bool? light,
    bool? marble,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      canvasDeep: canvasDeep ?? this.canvasDeep,
      card: card ?? this.card,
      cardSunken: cardSunken ?? this.cardSunken,
      accent: accent ?? this.accent,
      accentDim: accentDim ?? this.accentDim,
      accentText: accentText ?? this.accentText,
      onAccent: onAccent ?? this.onAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      divider: divider ?? this.divider,
      overlay: overlay ?? this.overlay,
      overlayLight: overlayLight ?? this.overlayLight,
      gleam: gleam ?? this.gleam,
      light: light ?? this.light,
      marble: marble ?? this.marble,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      canvas: l(canvas, other.canvas),
      canvasDeep: l(canvasDeep, other.canvasDeep),
      card: l(card, other.card),
      cardSunken: l(cardSunken, other.cardSunken),
      accent: l(accent, other.accent),
      accentDim: l(accentDim, other.accentDim),
      accentText: l(accentText, other.accentText),
      onAccent: l(onAccent, other.onAccent),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      divider: l(divider, other.divider),
      overlay: l(overlay, other.overlay),
      overlayLight: l(overlayLight, other.overlayLight),
      gleam: t < 0.5 ? gleam : other.gleam,
      light: t < 0.5 ? light : other.light,
      marble: t < 0.5 ? marble : other.marble,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
