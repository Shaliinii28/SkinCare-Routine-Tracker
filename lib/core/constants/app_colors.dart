import 'package:flutter/material.dart';

/// App-wide color definitions with cute pastel theme
class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primaryPink = Color(0xFFFFB4C4);
  static const Color secondaryLavender = Color(0xFFE8D4F8);
  static const Color accentMint = Color(0xFFB8E6D5);
  
  // Background Colors
  static const Color backgroundCream = Color(0xFFFFF9F0);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF3A3A3A);
  static const Color textSecondary = Color(0xFF8A8A8A);
  static const Color textHint = Color(0xFFB0B0B0);
  
  // Status Colors
  static const Color success = Color(0xFFB8E6D5);
  static const Color warning = Color(0xFFFFF4C4);
  static const Color error = Color(0xFFFFB8B8);
  
  // Additional Pastels
  static const Color softPeach = Color(0xFFFFD4C4);
  static const Color skyBlue = Color(0xFFA7D7F0);
  static const Color lemonYellow = Color(0xFFFFC857); // Darker yellow for better visibility
  
  // Skin Condition Colors
  static const Color conditionClear = Color(0xFFB8E6D5);
  static const Color conditionAcne = Color(0xFFFFB8B8);
  static const Color conditionDry = Color(0xFFFFD98E); // Darker than before
  static const Color conditionOily = Color(0xFFA7D7F0);
  static const Color conditionSensitive = Color(0xFFFFD4C4);
  static const Color conditionRed = Color(0xFFFFB8B8);
  static const Color conditionGlow = Color(0xFFFFC857); // Darker yellow
  static const Color conditionTexture = Color(0xFFE8D4F8);
  
  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryPink, secondaryLavender],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentMint, skyBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Shadow Colors
  static const Color shadowLight = Color(0x10000000);
  static const Color shadowMedium = Color(0x20000000);
  
  // Avatar Colors
  static const List<Color> avatarSkinTones = [
    Color(0xFFFFDFC4),
    Color(0xFFF0C9A0),
    Color(0xFFDEA57A),
    Color(0xFFC88654),
    Color(0xFF9B6640),
    Color(0xFF6B4423),
    Color(0xFF4A2F1A),
    Color(0xFF2D1B10),
  ];
  
  static const List<Color> avatarHairColors = [
    Color(0xFF1A1A1A), // Black
    Color(0xFF4A3A2A), // Dark Brown
    Color(0xFF8B6F47), // Light Brown
    Color(0xFFD4A574), // Blonde
    Color(0xFFB84C4C), // Red
    Color(0xFFC4A0D4), // Purple
    Color(0xFFB4C4D4), // Blue
    Color(0xFFB8E6D5), // Mint
    Color(0xFFFFB4C4), // Pink
    Color(0xFFE0E0E0), // Gray/White
  ];
}