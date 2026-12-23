import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class FuntaColors {
  static const Color primary = Color(0xFF483EE5);
  static const Color primaryContainer = Color(0xFF625BFF);
  static const Color primaryFixed = Color(0xFFE2DFFF);
  static const Color primaryFixedDim = Color(0xFFC3C0FF);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFFFEFAFF);
  static const Color onPrimaryFixedVariant = Color(0xFF311ED2);

  static const Color secondary = Color(0xFF584BC8);
  static const Color tertiaryContainer = Color(0xFF9F6800);
  static const Color tertiaryFixed = Color(0xFFFFDDB4);
  static const Color tertiaryFixedDim = Color(0xFFFFB955);
  static const Color onTertiaryFixed = Color(0xFF291800);

  static const Color surface = Color(0xFFFCF8FF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF5F2FF);
  static const Color surfaceContainer = Color(0xFFEFECFF);
  static const Color surfaceVariant = Color(0xFFE2E0FA);

  static const Color onSurface = Color(0xFF1A1A2C);
  static const Color onSurfaceVariant = Color(0xFF464555);
  static const Color outline = Color(0xFF777587);
  static const Color outlineVariant = Color(0xFFC7C4D8);
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
}

class FuntaTheme {
  static ThemeData light() {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme();
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: FuntaColors.surfaceContainerLowest,
      colorScheme: const ColorScheme.light(
        primary: FuntaColors.primaryContainer,
        onPrimary: FuntaColors.onPrimary,
        primaryContainer: FuntaColors.primaryFixed,
        onPrimaryContainer: FuntaColors.primary,
        secondary: FuntaColors.secondary,
        tertiary: FuntaColors.tertiaryContainer,
        surface: FuntaColors.surface,
        onSurface: FuntaColors.onSurface,
        onSurfaceVariant: FuntaColors.onSurfaceVariant,
        outline: FuntaColors.outline,
        outlineVariant: FuntaColors.outlineVariant,
        error: FuntaColors.error,
      ),
      textTheme: baseTextTheme.copyWith(
        headlineLarge: baseTextTheme.headlineLarge?.copyWith(
          fontSize: 32,
          height: 1.25,
          letterSpacing: -0.64,
          fontWeight: FontWeight.w800,
          color: FuntaColors.onSurface,
        ),
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(
          fontSize: 24,
          height: 1.33,
          letterSpacing: -0.36,
          fontWeight: FontWeight.w700,
          color: FuntaColors.onSurface,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          fontSize: 18,
          height: 1.33,
          fontWeight: FontWeight.w700,
          color: FuntaColors.onSurface,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          fontSize: 16,
          height: 1.375,
          fontWeight: FontWeight.w600,
          color: FuntaColors.onSurface,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          fontSize: 15,
          height: 1.47,
          fontWeight: FontWeight.w400,
          color: FuntaColors.onSurfaceVariant,
        ),
        bodySmall: baseTextTheme.bodySmall?.copyWith(
          fontSize: 13,
          height: 1.38,
          fontWeight: FontWeight.w500,
          color: FuntaColors.onSurfaceVariant,
        ),
      ),
    );
  }
}
