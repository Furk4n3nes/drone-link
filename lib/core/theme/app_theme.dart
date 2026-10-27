import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color background = Color(0xFF111315);
  static const Color secondaryBackground = Color(0xFF181B1F);
  static const Color card = Color(0xFF202428);
  static const Color elevatedCard = Color(0xFF262B30);
  
  static const Color primaryText = Color(0xFFF5F7F8);
  static const Color secondaryText = Color(0xFFAEB5BA);
  static const Color mutedText = Color(0xFF737B82);
  
  static const Color primaryAccent = Color(0xFFFFFFFF);
  
  static const Color success = Color(0xFF3DDC84);
  static const Color warning = Color(0xFFFFB020);
  static const Color danger = Color(0xFFFF4D4F);
  static const Color info = Color(0xFF4DA3FF);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primaryAccent,
      
      textTheme: GoogleFonts.interTextTheme(
        ThemeData(brightness: Brightness.dark).textTheme,
      ).copyWith(
        displayLarge: GoogleFonts.inter(color: AppColors.primaryText, fontWeight: FontWeight.bold),
        displayMedium: GoogleFonts.inter(color: AppColors.primaryText, fontWeight: FontWeight.bold),
        displaySmall: GoogleFonts.inter(color: AppColors.primaryText, fontWeight: FontWeight.w600),
        headlineMedium: GoogleFonts.inter(color: AppColors.primaryText, fontWeight: FontWeight.w600),
        headlineSmall: GoogleFonts.inter(color: AppColors.primaryText, fontWeight: FontWeight.w600),
        titleLarge: GoogleFonts.inter(color: AppColors.primaryText, fontWeight: FontWeight.w600),
        titleMedium: GoogleFonts.inter(color: AppColors.primaryText, fontWeight: FontWeight.w500),
        titleSmall: GoogleFonts.inter(color: AppColors.secondaryText, fontWeight: FontWeight.w500),
        bodyLarge: GoogleFonts.inter(color: AppColors.primaryText, fontWeight: FontWeight.normal),
        bodyMedium: GoogleFonts.inter(color: AppColors.secondaryText, fontWeight: FontWeight.normal),
        bodySmall: GoogleFonts.inter(color: AppColors.mutedText, fontWeight: FontWeight.normal),
        labelLarge: GoogleFonts.inter(color: AppColors.primaryAccent, fontWeight: FontWeight.w600),
      ),
      
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryAccent,
        secondary: AppColors.info,
        surface: AppColors.card,
        error: AppColors.danger,
        onPrimary: AppColors.background,
        onSecondary: AppColors.primaryText,
        onSurface: AppColors.primaryText,
        onError: AppColors.primaryText,
      ),
      
      cardTheme: const CardThemeData(
        color: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryAccent,
          foregroundColor: AppColors.background,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryAccent,
          textStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
