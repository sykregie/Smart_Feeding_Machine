import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Gradients
  static const List<Color> primaryGradient = [
    Color(0xFF4F46E5), // indigo-600
    Color(0xFF7C3AED), // violet-600
  ];

  static const Color primary = Color(0xFF4F46E5);
  static const Color secondary = Color(0xFF7C3AED);
  static const Color background = Color(0xFFE2E8F0); // body bg
  static const Color cardBackground = Color(0xFFF8FAFC); // app container bg
  
  static const Color textMain = Color(0xFF1E293B); // slate-800
  static const Color textSecondary = Color(0xFF475569); // slate-600
  static const Color textMuted = Color(0xFF94A3B8); // slate-400
  
  static const Color glassBackground = Color(0xB3FFFFFF); // white 70%
  static const Color glassBorder = Color(0x99FFFFFF); // white 60%
  
  static const Color success = Color(0xFF10B981); // emerald-500
  static const Color emerald = Color(0xFF10B981); // emerald-500
  static const Color warning = Color(0xFFF59E0B); // amber-500
  static const Color danger = Color(0xFFEF4444); // red-500

  // Slate Shades
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);
}

class AppTextStyles {
  static TextStyle get base => GoogleFonts.plusJakartaSans();

  static TextStyle h1 = base.copyWith(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
    color: Colors.white,
  );

  static TextStyle h2 = base.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppColors.textMain,
  );

  static TextStyle subtitle = base.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    color: const Color(0xFFC7D2FE), // indigo-200
  );

  static TextStyle bodyBold = base.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: AppColors.textMain,
  );

  static TextStyle bodyMedium = base.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static TextStyle caption = base.copyWith(
    fontSize: 10,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.0,
    color: AppColors.textMain,
  );

  static TextStyle telemetryValue = base.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: AppColors.textMain,
  );
}
