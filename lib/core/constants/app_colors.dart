import 'package:flutter/material.dart';

class AppColors {
  //  PRIMARY (Fintech Blue)
  static const primary = Color(0xFF3A7BD5);
  static const secondary = Color(0xFF00D2FF);

  //  GRADIENT (Main Card Gradient)
  static const primaryGradient = LinearGradient(
    colors: [
      Color(0xFF3A7BD5),
      Color(0xFF00D2FF),
    ],
    begin: Alignment.bottomRight,
    end: Alignment.topLeft,
  );

  //  STATUS COLORS
  static const success = Colors.white; // green
  static const warning = Color(0xFFF59E0B); // orange
  static const danger = Color(0xFFEF4444);  // red

  //  BACKGROUND
  static const background = Color(0xFFF5F7FA);

  //  TEXT COLORS
  static const textPrimary = Colors.black;
  static const textSecondary = Color(0xFF6B7280);
  static const textWhite = Colors.white;

  //  CARD
  static const card = Colors.white;
  static const darkCard = Colors.black12;

  // BOX SHADOW
  static final shadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.02),
      blurRadius: 24,
      offset: const Offset(0, 12),
    ),
  ];
}