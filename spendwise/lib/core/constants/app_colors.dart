import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color background = Color(0xFF0A0D1A);
  static const Color surface = Color(0xFF131936);
  static const Color surfaceRaised = Color(0xFF1B2246);
  static const Color line = Color(0x248C96DC);

  static const Color textPrimary = Color(0xFFE8EAF6);
  static const Color textDim = Color(0xFF9AA1C4);
  static const Color textFaint = Color(0xFF666F9C);

  static const Color violet = Color(0xFF7C6CF0);
  static const Color blue = Color(0xFF4C7CFF);
  static const Color cyan = Color(0xFF4FD8E8);
  static const Color green = Color(0xFF5BE07A);
  static const Color red = Color(0xFFEF6461);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [violet, blue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
