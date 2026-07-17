import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF0F0F13);
  static const surface = Color(0xFF1C1C23);
  static const primary = Color(0xFF6C5CE7);
  static const secondary = Color(0xFFA29BFE);
  static const accent = Color(0xFF00CEC9);
  static const error = Color(0xFFFF7675);
  static const textPrimary = Colors.white;
  static const textSecondary = Color(0xFFB2BEC3);
  
  static const gradientPrimary = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
