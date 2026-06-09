import 'package:flutter/material.dart';
import 'tokens.dart';
import 'typography.dart';

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: PP.noir,
    colorScheme: const ColorScheme.dark(
      surface: PP.noir2,
      primary: PP.gold,
      secondary: PP.teal,
      tertiary: PP.rose,
      onPrimary: PP.noir,
      onSurface: PP.ink,
      error: PP.burgundy,
    ),
    textTheme: TextTheme(
      displayLarge: T.h1,
      headlineMedium: T.h2,
      titleMedium: T.navLabel,
      bodyMedium: T.bodyM,
      bodySmall: T.bodyS,
      labelSmall: T.label,
    ),
    splashColor: PP.gold.withValues(alpha: .06),
    highlightColor: PP.gold.withValues(alpha: .04),
    dividerColor: PP.hairline,
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: PP.noir2,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: PP.hairlineStrong),
      ),
      textStyle: T.bodyXs.copyWith(color: PP.ink),
    ),
    iconTheme: const IconThemeData(color: PP.muted, size: 20),
  );
}
