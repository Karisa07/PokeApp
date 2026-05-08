import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF4D85EF);
  static const Color background = Color(0xFF4D85EF);
  static const Color surface = Color(0xFF4A148C);
  static const Color cardBg = Color(0xFF121212);
  static const Color textLight = Color(0xFFF5F5F5);
  static const Color textMuted = Color(0xFFB0BEC5);

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: primary,
          surface: surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: textLight,
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            color: textLight,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
          headlineMedium: TextStyle(
            color: textLight,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          titleLarge: TextStyle(
            color: textLight,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(color: textLight, fontSize: 16),
          bodyMedium: TextStyle(color: textMuted, fontSize: 14),
        ),
        cardTheme: CardThemeData(
          color: cardBg,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
}

// Colores por tipo de Pokémon
const Map<String, Color> typeColors = {
  'fire': Color(0xFFFF6B35),
  'water': Color(0xFF4FC3F7),
  'grass': Color(0xFF81C784),
  'electric': Color(0xFFFFD54F),
  'psychic': Color(0xFFF06292),
  'ice': Color(0xFF80DEEA),
  'dragon': Color(0xFF7986CB),
  'dark': Color(0xFF78909C),
  'fairy': Color(0xFFF48FB1),
  'fighting': Color(0xFFFF8A65),
  'poison': Color(0xFFBA68C8),
  'ground': Color(0xFFD7CCC8),
  'flying': Color(0xFF90CAF9),
  'bug': Color(0xFFAED581),
  'rock': Color(0xFFBCAAA4),
  'ghost': Color(0xFF9575CD),
  'steel': Color(0xFFB0BEC5),
  'normal': Color(0xFFEEEEEE),
};

Color getTypeColor(String type) =>
    typeColors[type.toLowerCase()] ?? const Color(0xFF9E9E9E);