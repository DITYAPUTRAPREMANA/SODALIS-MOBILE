import 'package:flutter/material.dart';

import 'package:myapp/core/theme/app_colors.dart';

/// Gaya teks standar. Font (Plus Jakarta Sans) diatur di AppTheme,
/// jadi di sini cukup ukuran, ketebalan, dan warna.
class AppText {
  AppText._();

  static const h1 = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.text,
    height: 1.2,
    letterSpacing: -0.5,
  );
  static const h2 = TextStyle(
    fontSize: 21,
    fontWeight: FontWeight.w800,
    color: AppColors.text,
    height: 1.25,
    letterSpacing: -0.3,
  );
  static const h3 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
    height: 1.3,
  );
  static const body = TextStyle(
    fontSize: 13.5,
    color: AppColors.textMuted,
    height: 1.45,
  );
  static const bodySm = TextStyle(
    fontSize: 12,
    color: AppColors.textMuted,
    height: 1.4,
  );
  static const caption = TextStyle(
    fontSize: 11.5,
    color: AppColors.textSubtle,
    height: 1.35,
  );
  static const label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textMuted,
    letterSpacing: 0.8,
  );
  static const value = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    color: AppColors.text,
  );
  static const link = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );
}
