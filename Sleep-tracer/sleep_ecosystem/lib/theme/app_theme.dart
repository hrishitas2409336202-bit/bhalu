import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized design system for the Advanced Health & Sleep Ecosystem.
/// All colors, fonts, paddings, and reusable decorations are defined here.
/// Use [ThemeColors] extension on BuildContext for theme-adaptive colors.
class AppTheme {
  AppTheme._();

  // ─── PRIMARY COLOR TOKENS ─────────────────────────────────────────
  static const Color deepNavy = Color(0xFF0A0F1F);
  static const Color cardDark = Color(0xFF111827);
  static const Color cardDarkElevated = Color(0xFF1A2332);
  static const Color royalBlue = Color(0xFF246BFD);
  static const Color royalBlueGlow = Color(0x40246BFD);
  static const Color brightCyan = Color(0xFF00E5FF);
  static const Color brightCyanGlow = Color(0x4000E5FF);

  // ─── SEMANTIC COLORS ──────────────────────────────────────────────
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color pink = Color(0xFFEC4899);
  static const Color amber = Color(0xFFFFB020);

  static bool isLightModeGlobal = false;

  // ─── TEXT COLORS ──────────────────────────────────────────────────
  static Color get textPrimary => isLightModeGlobal ? lightTextPrimary : const Color(0xFFF3F4F6);
  static Color get textSecondary => isLightModeGlobal ? lightTextSecond : const Color(0xFF9CA3AF);
  static Color get textMuted => isLightModeGlobal ? lightTextMuted : const Color(0xFF6B7280);
  static const Color textDark = Color(0xFF1F2937);

  // ─── SURFACE COLORS ───────────────────────────────────────────────
  static const Color glassBg = Color(0xB30A0F1F);
  static const Color glassBorder = Color(0x0DFFFFFF);
  static const Color dividerColor = Color(0x14FFFFFF);
  static const Color shimmer = Color(0x0AFFFFFF);

  // ─── BORDER RADII ─────────────────────────────────────────────────
  static const double radiusSm = 8.0;
  static const double radiusMd = 16.0;
  static const double radiusLg = 24.0;
  static const double radiusXl = 32.0;
  static const double radiusFull = 100.0;

  // ─── SPACING TOKENS ───────────────────────────────────────────────
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;
  static const double spacing2Xl = 48.0;

  // ─── GRADIENTS ────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [royalBlue, brightCyan],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cardDark, Color(0xFF0D1525)],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0F1629), deepNavy],
  );

  static const LinearGradient scoreGradient = LinearGradient(
    colors: [royalBlue, brightCyan],
  );

  // ─── BOX SHADOWS ──────────────────────────────────────────────────
  static List<BoxShadow> glowShadow(Color color, {double blur = 20}) => [
        BoxShadow(
          color: color.withOpacity(0.3),
          blurRadius: blur,
          spreadRadius: 0,
        ),
      ];

  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x5E000000),
      blurRadius: 32,
      offset: Offset(0, 8),
    ),
  ];

  // ─── GLASS DECORATION ─────────────────────────────────────────────
  static BoxDecoration get glassDecoration => BoxDecoration(
        color: cardDark.withOpacity(0.65),
        borderRadius: BorderRadius.circular(radiusMd),
        border: Border.all(color: glassBorder),
        boxShadow: cardShadow,
      );

  static BoxDecoration glassDecorationWithGlow(Color glowColor) =>
      BoxDecoration(
        color: cardDark.withOpacity(0.65),
        borderRadius: BorderRadius.circular(radiusMd),
        border: Border.all(color: glowColor.withOpacity(0.15)),
        boxShadow: [
          ...cardShadow,
          BoxShadow(
            color: glowColor.withOpacity(0.08),
            blurRadius: 24,
            spreadRadius: -4,
          ),
        ],
      );

  // ─── TYPOGRAPHY ───────────────────────────────────────────────────
  static TextStyle get displayLarge => GoogleFonts.tinos(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        color: textPrimary,
        letterSpacing: -0.5,
      );

  static TextStyle get headlineMedium => GoogleFonts.tinos(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      );

  static TextStyle get headlineSmall => GoogleFonts.tinos(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      );

  static TextStyle get titleLarge => GoogleFonts.tinos(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      );

  static TextStyle get titleMedium => GoogleFonts.tinos(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      );

  static TextStyle get bodyLarge => GoogleFonts.tinos(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textPrimary,
        height: 1.6,
      );

  static TextStyle get bodyMedium => GoogleFonts.tinos(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: textSecondary,
        height: 1.5,
      );

  static TextStyle get bodySmall => GoogleFonts.tinos(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: textMuted,
      );

  static TextStyle get labelBold => GoogleFonts.tinos(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: brightCyan,
        letterSpacing: 1.2,
      );

  static TextStyle get scoreText => GoogleFonts.tinos(
        fontSize: 48,
        fontWeight: FontWeight.w800,
        color: textPrimary,
      );

  static TextStyle get metricValue => GoogleFonts.tinos(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      );

  // ─── LIGHT MODE COLOR TOKENS ──────────────────────────────────────
  static const Color lightBackground  = Color(0xFFF0F4FF);
  static const Color lightCard        = Color(0xFFFFFFFF);
  static const Color lightCardElevated= Color(0xFFE8EEF8);
  static const Color lightTextPrimary = Color(0xFF0D1B3E);
  static const Color lightTextSecond  = Color(0xFF4A5568);
  static const Color lightTextMuted   = Color(0xFF718096);
  static const Color lightBorder      = Color(0xFFCDD5E0);
  static const Color lightDivider     = Color(0xFFE2E8F0);

  // ─── THEME DATA ───────────────────────────────────────────────────
  static ThemeData get darkTheme => _buildTheme(Brightness.dark);
  static ThemeData get lightTheme => _buildTheme(Brightness.light);

  static ThemeData _buildTheme(Brightness brightness) {
    isLightModeGlobal = (brightness == Brightness.light);
    final isDark = brightness == Brightness.dark;
    final bgColor     = isDark ? deepNavy        : lightBackground;
    final cardColor   = isDark ? cardDark         : lightCard;
    final textPrimClr = isDark ? textPrimary      : lightTextPrimary;
    final textSecClr  = isDark ? textSecondary    : lightTextSecond;
    final textMutClr  = isDark ? textMuted        : lightTextMuted;
    final borderClr   = isDark ? glassBorder      : lightBorder;
    final divClr      = isDark ? dividerColor     : lightDivider;

    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: bgColor,
      primaryColor: royalBlue,
      cardColor: cardColor,
      dividerColor: divClr,
      fontFamily: GoogleFonts.tinos().fontFamily,
      textTheme: GoogleFonts.tinosTextTheme(
        isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
      ).copyWith(
        displayLarge: displayLarge.copyWith(color: textPrimClr),
        headlineMedium: headlineMedium.copyWith(color: textPrimClr),
        headlineSmall: headlineSmall.copyWith(color: textPrimClr),
        titleLarge: titleLarge.copyWith(color: textPrimClr),
        titleMedium: titleMedium.copyWith(color: textPrimClr),
        bodyLarge: bodyLarge.copyWith(color: textPrimClr),
        bodyMedium: bodyMedium.copyWith(color: textSecClr),
        bodySmall: bodySmall.copyWith(color: textMutClr),
      ),
      colorScheme: isDark
          ? ColorScheme.dark(
              primary: royalBlue,
              secondary: brightCyan,
              surface: cardDark,
              error: danger,
              onPrimary: textPrimary,
              onSecondary: deepNavy,
              onSurface: textPrimary,
              onError: textPrimary,
            )
          : ColorScheme.light(
              primary: royalBlue,
              secondary: brightCyan,
              surface: lightCard,
              error: danger,
              onPrimary: Colors.white,
              onSecondary: lightBackground,
              onSurface: lightTextPrimary,
              onError: Colors.white,
            ),
      appBarTheme: AppBarTheme(
        backgroundColor: bgColor,
        elevation: 0,
        titleTextStyle: headlineSmall.copyWith(color: textPrimClr),
        iconTheme: IconThemeData(color: textPrimClr),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: cardColor,
        selectedItemColor: royalBlue,
        unselectedItemColor: textMutClr,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: royalBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusFull),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor.withOpacity(0.9),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: borderClr),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: borderClr),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: royalBlue, width: 1.5),
        ),
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: textMutClr,
        ),
        labelStyle: GoogleFonts.inter(color: textMutClr),
      ),
    );
  }
}

// ─── THEME-ADAPTIVE COLOR EXTENSION ─────────────────────────────────────────
/// Access theme-adaptive colors via `context.colors.background` etc.
extension ThemeColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get background     => isDark ? AppTheme.deepNavy        : AppTheme.lightBackground;
  Color get surface        => isDark ? AppTheme.cardDark         : AppTheme.lightCard;
  Color get surfaceElevated=> isDark ? AppTheme.cardDarkElevated : AppTheme.lightCardElevated;
  Color get textPrimary    => isDark ? AppTheme.textPrimary      : AppTheme.lightTextPrimary;
  Color get textSecondary  => isDark ? AppTheme.textSecondary    : AppTheme.lightTextSecond;
  Color get textMuted      => isDark ? AppTheme.textMuted        : AppTheme.lightTextMuted;
  Color get border         => isDark ? AppTheme.glassBorder      : AppTheme.lightBorder;
  Color get divider        => isDark ? AppTheme.dividerColor     : AppTheme.lightDivider;
  Color get cardOverlay    => isDark ? AppTheme.cardDark.withOpacity(0.55) : AppTheme.lightCard.withOpacity(0.85);

  // Theme-adaptive text styles
  TextStyle get displayLarge => AppTheme.displayLarge.copyWith(color: textPrimary);
  TextStyle get headlineMedium => AppTheme.headlineMedium.copyWith(color: textPrimary);
  TextStyle get headlineSmall => AppTheme.headlineSmall.copyWith(color: textPrimary);
  TextStyle get titleLarge => AppTheme.titleLarge.copyWith(color: textPrimary);
  TextStyle get titleMedium => AppTheme.titleMedium.copyWith(color: textPrimary);
  TextStyle get bodyLarge => AppTheme.bodyLarge.copyWith(color: textPrimary);
  TextStyle get bodyMedium => AppTheme.bodyMedium.copyWith(color: textSecondary);
  TextStyle get bodySmall => AppTheme.bodySmall.copyWith(color: textMuted);
  TextStyle get labelBold => AppTheme.labelBold;
}

