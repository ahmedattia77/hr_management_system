import 'package:flutter/material.dart';

abstract final class AppColors {
  // colon colors
  static const Color wihte = Colors.white;
  // Primary Brand Colors (Steel Blue / Teal-Blue from UI)
  static const Color primary = Color(0xFF4382A5);
  static const Color primaryDark = Color(0xFF2F6380);
  static const Color primaryLight = Color(0xFFE8F2F8);

  // Neutral / Background Colors
  static const Color scaffoldBackground = Color(0xFFF4F7F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0F4F7);

  // Text Colors
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textHint = Color(0xFF94A3B8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Border & Divider Colors
  static const Color border = Color(0xFFD9E2EC);
  static const Color divider = Color(0xFFE2E8F0);

  // Semantic / Status Colors (Attendance & Actions)
  static const Color success = Color(0xFF16A34A);
  static const Color successLight = Color(0xFFDCFCE7);

  static const Color error = Color(0xFFDC2626);
  static const Color errorLight = Color(0xFFFEE2E2);

  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFEF3C7);

  static const Color info = Color(0xFF0284C7);
  static const Color infoLight = Color(0xFFE0F2FE);
}
