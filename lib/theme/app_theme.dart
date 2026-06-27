import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract class AppTheme {
  // ─── Color Palette ─────────────────────────────────────────────────────────
  static const Color bgDeep = Color(0xFF060B18);
  static const Color bgCard = Color(0xFF0D1628);
  static const Color bgCardBorder = Color(0xFF1B3354);
  static const Color bgSurface = Color(0xFF111E35);

  static const Color accentCyan = Color(0xFF00E5FF);
  static const Color accentBlue = Color(0xFF2979FF);
  static const Color accentGreen = Color(0xFF00E676);
  static const Color accentAmber = Color(0xFFFFB300);
  static const Color accentRed = Color(0xFFFF4D4D);
  static const Color accentPurple = Color(0xFFCE93D8);

  static const Color textPrimary = Color(0xFFE8F4FD);
  static const Color textSecondary = Color(0xFF7B9CC4);
  static const Color textMuted = Color(0xFF3D5A7A);

  // ─── Resource Icon Colors ───────────────────────────────────────────────────
  static const Color colorCredits = Color(0xFFFFD700);
  static const Color colorAlloys = Color(0xFF78909C);
  static const Color colorFuel = Color(0xFF40C4FF);

  // ─── ThemeData ─────────────────────────────────────────────────────────────
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);

    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentCyan,
        brightness: Brightness.dark,
        surface: bgDeep,
        surfaceContainer: bgCard,
        primary: accentCyan,
        secondary: accentBlue,
        tertiary: accentGreen,
        error: accentRed,
      ),
      scaffoldBackgroundColor: bgDeep,
      textTheme: _buildTextTheme(base.textTheme),
      cardTheme: CardThemeData(
        color: bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: bgCardBorder, width: 1),
        ),
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: bgCardBorder,
        thickness: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: bgCard,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        indicatorColor: accentCyan.withValues(alpha: 0.15),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return GoogleFonts.exo(
            color: isSelected ? accentCyan : textSecondary,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            letterSpacing: 0.5,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? accentCyan
                : textSecondary,
            size: 22,
          );
        }),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bgCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.orbitron(
          color: accentCyan,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
        iconTheme: const IconThemeData(color: textSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentCyan,
          foregroundColor: bgDeep,
          textStyle: GoogleFonts.exo(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            letterSpacing: 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentCyan,
          side: const BorderSide(color: accentCyan, width: 1.5),
          textStyle: GoogleFonts.exo(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            letterSpacing: 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accentCyan,
        inactiveTrackColor: bgCardBorder,
        thumbColor: accentCyan,
        overlayColor: accentCyan.withValues(alpha: 0.15),
        valueIndicatorColor: bgCard,
        valueIndicatorTextStyle: GoogleFonts.exo(
          color: accentCyan,
          fontWeight: FontWeight.bold,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: bgSurface,
        side: const BorderSide(color: bgCardBorder),
        labelStyle: GoogleFonts.exo(color: textPrimary, fontSize: 12),
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: accentCyan,
        linearTrackColor: bgCardBorder,
        linearMinHeight: 6,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: bgCard,
        contentTextStyle: GoogleFonts.exo(color: textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: bgCardBorder),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static TextTheme _buildTextTheme(TextTheme base) {
    return base.copyWith(
      displayLarge: GoogleFonts.orbitron(
          color: accentCyan, fontSize: 32, letterSpacing: 2),
      displayMedium: GoogleFonts.orbitron(
          color: accentCyan, fontSize: 28, letterSpacing: 2),
      headlineLarge: GoogleFonts.orbitron(
          color: accentCyan, fontSize: 24, letterSpacing: 2),
      headlineMedium: GoogleFonts.orbitron(
          color: accentCyan, fontSize: 20, letterSpacing: 1.5),
      headlineSmall: GoogleFonts.orbitron(
          color: accentCyan, fontSize: 16, letterSpacing: 1.5),
      titleLarge: GoogleFonts.exo(
          color: textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
      titleMedium: GoogleFonts.exo(
          color: textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
      titleSmall: GoogleFonts.exo(
          color: textSecondary, fontSize: 14, fontWeight: FontWeight.w600),
      bodyLarge: GoogleFonts.exo(color: textPrimary, fontSize: 16),
      bodyMedium: GoogleFonts.exo(color: textPrimary, fontSize: 14),
      bodySmall: GoogleFonts.exo(color: textSecondary, fontSize: 12),
      labelLarge: GoogleFonts.exo(
          color: textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8),
      labelMedium: GoogleFonts.exo(
          color: textSecondary, fontSize: 12, letterSpacing: 0.5),
      labelSmall: GoogleFonts.exo(
          color: textMuted, fontSize: 11, letterSpacing: 0.5),
    );
  }

  // ─── Reusable Decorations ──────────────────────────────────────────────────

  static BoxDecoration get cardDecoration => BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: bgCardBorder, width: 1),
      );

  static BoxDecoration glowBorderDecoration(Color color) => BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      );

  static LinearGradient get cyanGradient => const LinearGradient(
        colors: [Color(0xFF00B8D4), Color(0xFF00E5FF)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );

  static LinearGradient get greenGradient => const LinearGradient(
        colors: [Color(0xFF00BFA5), Color(0xFF00E676)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );

  static LinearGradient get amberGradient => const LinearGradient(
        colors: [Color(0xFFFF8F00), Color(0xFFFFB300)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
}
