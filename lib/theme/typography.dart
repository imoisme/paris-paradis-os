import 'package:flutter/material.dart';
import 'tokens.dart';

/// Typography for Paris Paradis OS. Variable fonts driven via [FontVariation]
/// so weights render crisply from the single bundled TTF per family.
class T {
  T._();

  static TextStyle _v(
    String family,
    double size,
    double weight, {
    Color color = PP.ink,
    double height = 1.2,
    double spacing = 0,
    FontStyle style = FontStyle.normal,
  }) =>
      TextStyle(
        fontFamily: family,
        fontSize: size,
        height: height,
        letterSpacing: spacing,
        color: color,
        fontStyle: style,
        fontVariations: [FontVariation('wght', weight)],
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  // ── Display (Playfair) ─────────────────────────────────────────
  static TextStyle display(double s, {Color c = PP.champagne, double w = 800}) =>
      _v('PlayfairDisplay', s, w, color: c, height: 1.02);

  static TextStyle get hero => display(64, w: 900);
  static TextStyle get h1 => display(40);
  static TextStyle get h2 => display(28);
  static TextStyle get stat => _v('PlayfairDisplay', 38, 800,
      color: PP.goldBright, height: 1.0); // big numbers

  // ── ALLCAPS labels / nav (Cinzel) ──────────────────────────────
  static TextStyle caps(double s,
          {Color c = PP.goldBright, double w = 600, double spacing = 0.2}) =>
      _v('Cinzel', s, w, color: c, spacing: s * spacing, height: 1.1);

  static TextStyle get eyebrow =>
      caps(12, c: PP.goldBright, spacing: 0.36);
  static TextStyle get navLabel => caps(12.5, c: PP.ink, w: 600, spacing: 0.18);
  static TextStyle get label =>
      caps(10.5, c: PP.muted, w: 600, spacing: 0.18);

  // ── Body (Jost) ────────────────────────────────────────────────
  static TextStyle body(double s, {Color c = PP.ink, double w = 300}) =>
      _v('Jost', s, w, color: c, height: 1.5);

  static TextStyle get bodyM => body(14.5);
  static TextStyle get bodyS => body(13, c: PP.muted);
  static TextStyle get bodyXs => body(11.5, c: PP.dim);
  static TextStyle num(double s, {Color c = PP.goldBright, double w = 400}) =>
      _v('Jost', s, w, color: c, height: 1.05);

  // ── Accent quote (Cormorant italic) ────────────────────────────
  static TextStyle quote(double s, {Color c = PP.goldBright}) =>
      _v('Cormorant', s, 500,
          color: c, style: FontStyle.italic, height: 1.3);
}
