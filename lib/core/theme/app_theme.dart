import 'package:flutter/material.dart';

class AppTheme {
  // Definisi Warna Monokrom (Sesuai Request)
  static const Color primaryBlack = Color(0xFF121212);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color backgroundGray = Color(0xFFF5F5F5); // Abu-abu sangat terang untuk background dasar
  static const Color textDarkGray = Color(0xFF333333);
  static const Color borderLightGray = Color(0xFFE0E0E0);

  
  static ThemeData get lightTheme {
    return ThemeData(
      scaffoldBackgroundColor: backgroundGray,
      primaryColor: primaryBlack,
      colorScheme: const ColorScheme.light(
        primary: primaryBlack,
        secondary: textDarkGray,
        surface: pureWhite,
      ),
      
      
      appBarTheme: const AppBarTheme(
        backgroundColor: pureWhite,
        foregroundColor: primaryBlack, 
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primaryBlack),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlack,
          foregroundColor: pureWhite, // Warna teks di dalam tombol
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8), // Sudut tombol sedikit membulat
          ),
        ),
      ),

      textTheme: const TextTheme(
        displayLarge: TextStyle(color: primaryBlack, fontSize: 32, fontWeight: FontWeight.bold),
        titleLarge: TextStyle(color: primaryBlack, fontSize: 20, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: textDarkGray, fontSize: 16),
        bodyMedium: TextStyle(color: textDarkGray, fontSize: 14),
      ),

    
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: pureWhite,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: borderLightGray),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: borderLightGray),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryBlack, width: 2), // Garis hitam tebal saat diklik
        ),
        labelStyle: const TextStyle(color: textDarkGray),
      ),
    );
  }
}