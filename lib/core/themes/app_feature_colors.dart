import 'package:flutter/material.dart';

/// A stable semantic pair of colors for a feature shortcut.
class AppFeatureColor {
  const AppFeatureColor({
    required this.lightBackground,
    required this.lightForeground,
    required this.darkBackground,
    required this.darkForeground,
  });

  final Color lightBackground;
  final Color lightForeground;
  final Color darkBackground;
  final Color darkForeground;

  Color backgroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkBackground : lightBackground;

  Color foregroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkForeground : lightForeground;
}

/// Shared, deterministic palette for feature-oriented UI elements.
///
/// The palette intentionally contains varied hues. Use [at] with a stable
/// item index to distribute colors consistently; do not derive colors from
/// runtime randomness or object hash codes.
class AppFeatureColors {
  AppFeatureColors._();

  static const List<AppFeatureColor> palette = [
    purple,
    blue,
    teal,
    green,
    orange,
    pink,
    cyan,
    indigo,
  ];

  static const AppFeatureColor purple = AppFeatureColor(
    lightBackground: Color(0xFFF1EAFE),
    lightForeground: Color(0xFF7541C8),
    darkBackground: Color(0xFF35264F),
    darkForeground: Color(0xFFD0B7FF),
  );

  static const AppFeatureColor blue = AppFeatureColor(
    lightBackground: Color(0xFFE7F0FF),
    lightForeground: Color(0xFF3269C8),
    darkBackground: Color(0xFF203653),
    darkForeground: Color(0xFFA9C8FF),
  );

  static const AppFeatureColor teal = AppFeatureColor(
    lightBackground: Color(0xFFE1F6F3),
    lightForeground: Color(0xFF16877D),
    darkBackground: Color(0xFF1D4542),
    darkForeground: Color(0xFF8FE0D5),
  );

  static const AppFeatureColor green = AppFeatureColor(
    lightBackground: Color(0xFFE5F5E9),
    lightForeground: Color(0xFF27834A),
    darkBackground: Color(0xFF244431),
    darkForeground: Color(0xFF9DDEB0),
  );

  static const AppFeatureColor orange = AppFeatureColor(
    lightBackground: Color(0xFFFFF0E2),
    lightForeground: Color(0xFFC66A1B),
    darkBackground: Color(0xFF50351F),
    darkForeground: Color(0xFFFFC28F),
  );

  static const AppFeatureColor pink = AppFeatureColor(
    lightBackground: Color(0xFFFFEAF1),
    lightForeground: Color(0xFFC34E7B),
    darkBackground: Color(0xFF4D2939),
    darkForeground: Color(0xFFFFB3CD),
  );

  static const AppFeatureColor cyan = AppFeatureColor(
    lightBackground: Color(0xFFE3F5FC),
    lightForeground: Color(0xFF197FA5),
    darkBackground: Color(0xFF1D3F4D),
    darkForeground: Color(0xFF98DDF5),
  );

  static const AppFeatureColor indigo = AppFeatureColor(
    lightBackground: Color(0xFFEBEDFF),
    lightForeground: Color(0xFF555EB8),
    darkBackground: Color(0xFF2C3157),
    darkForeground: Color(0xFFB9BEFF),
  );

  /// Returns a stable palette entry for any positive or negative index.
  static AppFeatureColor at(int index) =>
      palette[index.abs() % palette.length];
}
