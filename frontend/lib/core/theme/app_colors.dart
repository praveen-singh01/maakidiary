import 'package:flutter/material.dart';

/// Maaki Diary design tokens from PRD UI reference.
class AppColors {
  static const primary = Color(0xFF6C63FF);
  static const primaryDark = Color(0xFF5B54E6);
  static const lavenderBg = Color(0xFFF5F3FF);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF1F1A33);
  static const textSecondary = Color(0xFF6B6580);
  static const coral = Color(0xFFFF8A65);
  static const mint = Color(0xFF4ECDC4);
  static const softYellow = Color(0xFFFFD54F);
  static const pink = Color(0xFFFF8FB1);
  static const success = Color(0xFF43A047);
  static const danger = Color(0xFFE53935);
  static const cardShadow = Color(0x1A6C63FF);

  static Color category(String category) {
    switch (category) {
      case 'feeding':
        return coral;
      case 'brain':
        return primary;
      case 'play':
        return softYellow;
      case 'sleep':
        return const Color(0xFF7E57C2);
      case 'health':
        return mint;
      case 'bonding':
        return pink;
      default:
        return primary;
    }
  }
}
