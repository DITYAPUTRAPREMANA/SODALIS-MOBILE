import 'package:flutter/material.dart';

/// Palet warna Sodalis, diambil dari desain Figma.
class AppColors {
  AppColors._();

  // Latar & permukaan
  static const background = Color(0xFFF8F9FF);
  static const surface = Colors.white;
  static const surfaceLow = Color(0xFFF2F3FF);
  static const surfaceMid = Color(0xFFEAEDFF);
  static const surfaceHigh = Color(0xFFE2E7FF);
  static const divider = Color(0xFFE8EBF5);
  static const outline = Color(0xFFC7CEDD);

  // Brand
  static const primary = Color(0xFF005FAF);
  static const primaryContainer = Color(0xFFD4E3FF);
  static const navy = Color(0xFF00263F);
  static const brand = Color(0xFF0B3C5D);
  static const brightBlue = Color(0xFF2563EB);

  // Teks
  static const text = Color(0xFF131B2E);
  static const textMuted = Color(0xFF42474E);
  static const textSubtle = Color(0xFF72777E);
  static const textOnDark = Color(0xB3FFFFFF);
  static const navInactive = Color(0xFF94A3B8);

  // Status
  static const success = Color(0xFF10B981);
  static const successText = Color(0xFF047857);
  static const successBg = Color(0xFFD1FAE5);
  static const successDark = Color(0xFF00422B);
  static const mint = Color(0xFF6FFBBE);
  static const warning = Color(0xFFF59E0B);
  static const warningBg = Color(0xFFFEF3C7);
  static const warningText = Color(0xFF92400E);
  static const error = Color(0xFFBA1A1A);
  static const errorBg = Color(0xFFFFE4E1);

  static const darkCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B3C5D), navy],
  );
}
