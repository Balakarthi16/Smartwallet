import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF4F46E5); // Indigo
  static const Color primaryLight = Color(0xFF6366F1);
  static const Color primaryDark = Color(0xFF3730A3);

  // Financial Semantics
  static const Color income = Color(0xFF10B981); // Emerald Green
  static const Color expense = Color(0xFFEF4444); // Crimson Red
  static const Color warning = Color(0xFFF59E0B); // Amber Warning
  static const Color info = Color(0xFF3B82F6); // Sky Blue

  // Light Theme Neutrals
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightDivider = Color(0xFFE2E8F0);
  static const Color lightBorder = Color(0xFFCBD5E1);

  // Dark Theme Neutrals
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkDivider = Color(0xFF334155);
  static const Color darkBorder = Color(0xFF475569);

  // Marketing Palette
  static const Color marketingPurple = Color(0xFF9333EA);
  static const Color marketingCyan = Color(0xFF06B6D4);
  static const Color marketingRose = Color(0xFFF43F5E);
  static const Color marketingOrange = Color(0xFFEA580C);

  // Accent Colors (previously hardcoded across screens)
  static const Color royalBlue = Color(0xFF2563EB);
  static const Color skyBlue = Color(0xFF38BDF8);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color amber = Color(0xFFF59E0B);
  static const Color orange = Color(0xFFF97316);
  static const Color pink = Color(0xFFEC4899);

  // Sidebar Colors
  static const Color sidebarBackground = Color(0xFF0F172A);
  static const Color sidebarBorder = Color(0xFF1E293B);

  // Balance Card Gradient
  static const List<Color> balanceGradient = [
    Color(0xFF3730A3),
    Color(0xFF4F46E5),
    Color(0xFF6366F1),
  ];

  // Splash / Onboarding Gradient
  static const List<Color> splashGradient = [
    Color(0xFF0F172A),
    Color(0xFF1E1B4B),
    Color(0xFF312E81),
  ];
}

