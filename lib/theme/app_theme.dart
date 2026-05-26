import 'package:flutter/material.dart';

class AppColors {
  // Paleta exacta de Medical Reserva
  static const Color medicalBlue = Color(0xFF0F3A7D);
  static const Color medicalTeal = Color(0xFF00A896);
  static const Color medicalLightBlue = Color(0xFFE3F2FD);
  static const Color medicalGray = Color(0xFFF5F7FA);
  static const Color medicalDark = Color(0xFF1A202C);

  // Variantes hover
  static const Color medicalBlueDark = Color(0xFF0A2856);
  static const Color medicalTealDark = Color(0xFF008577);

  // Utilitarios
  static const Color white = Colors.white;
  static const Color errorBg = Color(0xFFFFEEEE);
  static const Color errorBorder = Color(0xFFF87171);
  static const Color infoBg = Color(0xFFF0F9FF);
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: AppColors.medicalGray,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.medicalBlue,
        primary: AppColors.medicalBlue,
        secondary: AppColors.medicalTeal,
        surface: AppColors.white,
        background: AppColors.medicalGray,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.medicalBlue,
        elevation: 4,
        shadowColor: Colors.black26,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.medicalBlue,
        ),
        iconTheme: IconThemeData(color: AppColors.medicalBlue),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.medicalBlue,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          elevation: 2,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.medicalBlue, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: const TextStyle(color: Color(0xFF6B7280), fontFamily: 'Inter'),
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontFamily: 'Inter'),
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        shadowColor: Colors.black12,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700, color: AppColors.medicalDark),
        displayMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700, color: AppColors.medicalDark),
        headlineLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700, color: AppColors.medicalDark),
        headlineMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: AppColors.medicalDark),
        titleLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: AppColors.medicalDark),
        titleMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w500, color: AppColors.medicalDark),
        bodyLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w400, color: AppColors.medicalDark),
        bodyMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w400, color: Color(0xFF4B5563)),
        labelLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
      ),
    );
  }
}
