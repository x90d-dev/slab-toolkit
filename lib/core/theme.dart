import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SlabColors {
  static const Color canvas = Color(0xFFF6F5F1);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFECEAE3);
  static const Color ink = Color(0xFF141414);
  static const Color inkSecondary = Color(0xFF5A5954);
  static const Color hairline = Color(0xFFD6D3C9);
  static const Color hairlineStrong = Color(0xFF1F1F1D);
  static const Color signal = Color(0xFF1E6B52);
  static const Color warn = Color(0xFFB45309);
}

class SlabTheme {
  static ThemeData get light {
    final baseText = GoogleFonts.spaceGroteskTextTheme();
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: SlabColors.canvas,
      colorScheme: const ColorScheme.light(
        primary: SlabColors.ink,
        onPrimary: SlabColors.surface,
        surface: SlabColors.surface,
        onSurface: SlabColors.ink,
      ),
      textTheme: baseText.apply(
        bodyColor: SlabColors.ink,
        displayColor: SlabColors.ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: SlabColors.canvas,
        foregroundColor: SlabColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      dividerColor: SlabColors.hairline,
    );
  }

  static TextStyle mono({
    double size = 11,
    FontWeight weight = FontWeight.w600,
    Color color = SlabColors.ink,
    double letterSpacing = 0.2,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle heading({
    double size = 20,
    FontWeight weight = FontWeight.w700,
    Color color = SlabColors.ink,
    double letterSpacing = -0.4,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }
}
