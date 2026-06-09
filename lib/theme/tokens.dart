import 'package:flutter/material.dart';

/// Cabaret-noir + gold design tokens — matches the Paris Paradis pitch deck.
class PP {
  PP._();

  // ── Core palette ────────────────────────────────────────────────
  static const noir = Color(0xFF0A0607);
  static const noir2 = Color(0xFF130A0D);
  static const wine = Color(0xFF2A0A12);
  static const oxblood = Color(0xFF4A0E1C);
  static const burgundy = Color(0xFF6E1224);
  static const gold = Color(0xFFC9A24B);
  static const goldBright = Color(0xFFE7C87E);
  static const champagne = Color(0xFFF3E9D4);
  static const ink = Color(0xFFECE2D2);
  static const rose = Color(0xFFC98EA0); // the "Rouge" show
  static const teal = Color(0xFF5FA0A6); // live / system

  // ── Derived / utility ───────────────────────────────────────────
  static const muted = Color(0xFFB6A587);
  static const dim = Color(0xFF8A7C66);

  static Color goldLine([double o = .22]) => gold.withValues(alpha: o);
  static Color get hairline => gold.withValues(alpha: .16);
  static Color get hairlineStrong => gold.withValues(alpha: .32);

  /// Panel gradient used on frosted surfaces.
  static const panelGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x524A0E1C), Color(0x80130A0D)],
  );

  /// Dark background mesh for the whole app.
  static const bgMesh = [
    Color(0xFF0C0708),
    Color(0xFF0A0607),
    Color(0xFF080406),
  ];

  // ── Spacing / radii ─────────────────────────────────────────────
  static const r = 14.0; // default radius
  static const rLg = 22.0;
  static const gap = 16.0;

  // ── Show accents ────────────────────────────────────────────────
  static Color showColor(bool isRouge) => isRouge ? rose : goldBright;
}

/// Background gradient mesh painter helper (radial spotlight + base wash).
BoxDecoration ppBackground() => const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(0, -0.85),
        radius: 1.4,
        colors: [Color(0xFF1A0A10), Color(0xFF0A0607), Color(0xFF060304)],
        stops: [0.0, 0.55, 1.0],
      ),
    );
