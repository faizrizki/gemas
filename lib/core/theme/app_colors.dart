import 'package:flutter/material.dart';

/// Palet warna Gemas (mengacu pada desain Figma OryzaSativa).
/// Warna teks dipilih agar kontras minimal WCAG AA terhadap latarnya.
class AppColors {
  AppColors._();

  static const primary = Color(0xFF0164E5);

  /// Biru muda tombol kecil pada desain; hanya untuk hiasan dan isian tombol.
  static const accentBlue = Color(0xFF1B7FE0);
  static const primaryDark = Color(0xFF0B4DB0);
  static const primarySoft = Color(0xFFE3EFFF);
  static const accentPink = Color(0xFFD6197F);
  static const pinkSoft = Color(0xFFFCE4F3);

  static const bg = Color(0xFFFEFDFF);
  static const text = Color(0xFF272727);
  static const textMuted = Color(0xFF666666);
  static const divider = Color(0xFFD9D9D9);
  static const star = Color(0xFFFFC107);

  static const success = Color(0xFF15803D);
  static const danger = Color(0xFFD1124A);
  static const warning = Color(0xFFB45309);

  static const darkBg = Color(0xFF161618);
  static const darkSurface = Color(0xFF242427);
  static const darkPrimary = Color(0xFF7DB2FF);
}
