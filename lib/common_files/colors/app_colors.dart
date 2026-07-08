import 'package:flutter/material.dart';

class AppColors {
  // Primary colors from Android colors.xml
  static const Color primary = Color(0xFF2952BC);
  static const Color primaryDark = Color(0xFF2952BC);
  static const Color accent = Color(0xFFCCCBCB);

  // Blue theme (dominant colors used across the app)
  static const Color newBlue = Color(0xFF0D4973);
  static const Color newStartBlue = Color(0xFF156296);
  static const Color newEndBlue = Color(0xFF053351);
  static const Color iconColor = Color(0xFF0033A6);

  // Accents
  static const Color goldish = Color(0xFFF2C224);
  static const Color blueish = Color(0xFF2952BC);
  static const Color bluishLite = Color(0xFF6C81CF);
  static const Color editextColor = Color(0xFF9CAADF);

  // Neutrals
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color appColor = Color(0xFF545454);
  static const Color red = Color(0xFFFF0000);
  static const Color gray = Color(0xFF9F9F9F);
  static const Color custom = Color(0xFFEFEFEF);
  static const Color viewBg = Color(0xFFF8F8F8);
  static const Color lblValue = Color(0xFF222222);

  // Background gradient (used everywhere)
  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [newStartBlue, newBlue, newEndBlue],
  );
}

class AppTheme {
  static ThemeData get themeData => ThemeData(
        primaryColor: AppColors.newBlue,
        scaffoldBackgroundColor: AppColors.newBlue,
        fontFamily: 'Poppins',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.newBlue,
          primary: AppColors.newBlue,
          secondary: AppColors.goldish,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.newBlue,
          foregroundColor: AppColors.white,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins',
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: AppColors.white, fontFamily: 'Poppins'),
          bodyMedium: TextStyle(color: AppColors.white, fontFamily: 'Poppins'),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withOpacity(0.15),
          hintStyle: const TextStyle(color: Colors.white70),
          labelStyle: const TextStyle(color: Colors.white),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.editextColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.editextColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.goldish, width: 2),
          ),
        ),
        useMaterial3: true,
      );
}
