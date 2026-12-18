import 'package:flutter/material.dart';

/// Light and dark themes (ADR-0001: Material 3, one color seed).
///
/// Phase 0.9 replaces the seed and spacing with the design system; keeping
/// both themes wired now means the dark-mode path is tested from day one.
ThemeData get lightTheme => _build(Brightness.light);

ThemeData get darkTheme => _build(Brightness.dark);

ThemeData _build(Brightness brightness) => ThemeData(
  useMaterial3: true,
  brightness: brightness,
  colorSchemeSeed: const Color(0xFF3F51B5),
);
