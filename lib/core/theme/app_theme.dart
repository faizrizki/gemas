import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Membangun tema terang/gelap. Saat [largeFont] aktif, font diganti ke
/// Atkinson Hyperlegible; pembesaran ukurannya diatur di `app.dart`.
ThemeData buildTheme({required bool dark, required bool largeFont}) {
  final brightness = dark ? Brightness.dark : Brightness.light;
  final primary = dark ? AppColors.darkPrimary : AppColors.primary;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: brightness,
      ).copyWith(
        primary: primary,
        onPrimary: dark ? AppColors.darkBg : Colors.white,
        surface: dark ? AppColors.darkSurface : Colors.white,
        error: AppColors.danger,
      );
  final base = ThemeData(
    brightness: brightness,
    useMaterial3: true,
    fontFamily: largeFont ? 'Atkinson Hyperlegible' : 'Poppins',
  );
  // Desain memakai Poppins untuk judul dan Open Sans untuk teks isi.
  TextStyle? body(TextStyle? s) =>
      largeFont ? s : s?.copyWith(fontFamily: 'Open Sans', letterSpacing: 0);
  final textTheme = base.textTheme.copyWith(
    bodySmall: body(base.textTheme.bodySmall),
  );
  final bodyColor = dark ? Colors.white : AppColors.text;

  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? AppColors.darkBg : AppColors.bg,
    textTheme: textTheme.apply(bodyColor: bodyColor, displayColor: bodyColor),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black26,
      backgroundColor: dark ? AppColors.darkSurface : Colors.white,
      foregroundColor: bodyColor,
      elevation: 0,
      scrolledUnderElevation: 1,
      titleTextStyle: textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: bodyColor,
      ),
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: dark ? 0 : 3,
      shadowColor: const Color(0x332396FE),
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: dark ? const BorderSide(color: Colors.white12) : BorderSide.none,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        foregroundColor: primary,
        side: BorderSide(color: primary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? Colors.white10 : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: dark ? Colors.white24 : AppColors.text),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: dark ? Colors.white24 : AppColors.text),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: dark ? AppColors.darkSurface : Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}
