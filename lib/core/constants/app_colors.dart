import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color tealPrimary = Color(0xFF008B94);
  static const Color tealDeep = Color(0xFF005F6B);
  static const Color tealGlow = Color(0xFF19B5C2);
  static const Color skyLight = Color(0xFF42C7D6);

  static const Color charBlue = Color(0xFF4AA3FF);
  static const Color charPurple = Color(0xFF9B5DE5);
  static const Color charOrange = Color(0xFFFF8C42);

  static const Color lightBg = Color(0xFFF3FAFA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF0F2A2E);
  static const Color lightMuted = Color(0xFF567479);

  static const Color darkBg = Color(0xFF081417);
  static const Color darkSurface = Color(0xFF102328);
  static const Color darkText = Color(0xFFEAF7F8);
  static const Color darkMuted = Color(0xFF8FB0B5);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [tealDeep, tealPrimary, tealGlow],
  );
}
