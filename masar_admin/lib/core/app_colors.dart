import 'package:flutter/material.dart';

class AppColors {
  // ===== Palette (Light) =====
  static const primary        = Color(0xFFF25C3D); // من البالِت
  static const primaryLight   = Color(0xFFFF9175);
  static const background     = Color(0xFFF2F0ED);
  static const textDark       = Color(0xFF333333);
  static const textLight      = Color(0xFF666666);
  static const success        = Color(0xFF2ECC71);
  static const accentBlue     = Color(0xFF3282B8);
  static const grayBorder     = Color(0xFFDDDDDD);

  // ===== Palette (Dark suggestions) =====
  static const dBackground    = Color(0xFF0E0F11);
  static const dSurface       = Color(0xFF15181B);
  static const dOnBackground  = Color(0xFFE9EAEC);
  static const dOnSurface     = Color(0xFFE5E7EB);
  static const dPrimary       = Color(0xFFFF9175); // تخفيف للداكن
  static const dOnPrimary     = Colors.black;
  static const dSecondary     = accentBlue;
  static const dOnSecondary   = Colors.white;

  // Gradient بسيط للهيدر
  static const gradientFrom   = primary;
  static const gradientTo     = accentBlue;
}
