import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'carspace_colors.dart';

class CarSpaceTypography {
  static TextTheme textTheme(CarSpaceColors colors) {
    final base = GoogleFonts.manropeTextTheme();
    return base.copyWith(
      displayLarge: GoogleFonts.manrope(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        color: colors.ink,
        letterSpacing: -0.6,
      ),
      headlineLarge: GoogleFonts.manrope(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: colors.ink,
        letterSpacing: -0.5,
      ),
      headlineMedium: GoogleFonts.manrope(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: colors.ink,
        letterSpacing: -0.3,
      ),
      titleLarge: GoogleFonts.manrope(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: colors.ink,
      ),
      titleMedium: GoogleFonts.manrope(
        fontSize: 15.5,
        fontWeight: FontWeight.w700,
        color: colors.ink,
      ),
      titleSmall: GoogleFonts.manrope(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: colors.ink,
      ),
      bodyLarge: GoogleFonts.manrope(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: colors.ink,
      ),
      bodyMedium: GoogleFonts.manrope(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        color: colors.ink,
      ),
      bodySmall: GoogleFonts.manrope(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        color: colors.sub,
      ),
      labelLarge: GoogleFonts.manrope(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: colors.ink,
      ),
      labelMedium: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: colors.sub,
      ),
      labelSmall: GoogleFonts.manrope(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: colors.sub,
      ),
    );
  }

  static TextStyle priceStyle(CarSpaceColors colors, {double size = 28, FontWeight weight = FontWeight.w700}) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      color: colors.ink,
      letterSpacing: -0.5,
    );
  }

  static TextStyle priceLabel(CarSpaceColors colors) {
    return GoogleFonts.spaceGrotesk(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: colors.sub,
    );
  }
}
