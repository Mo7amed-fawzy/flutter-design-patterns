import 'package:flutter/material.dart';

const appBackground = Color(0xFFEEF2FF);
const appSurface = Color(0xFFFFFFFF);
const appPrimary = Color(0xFF4F46E5);
const appPrimarySoft = Color(0xFF818CF8);
const appAccent = Color(0xFFEA580C);
const appForeground = Color(0xFF1E1B4B);
const appMutedForeground = Color(0xFF475569);
const appBorder = Color(0xFFC7D2FE);
const appSoftSurface = Color(0xFFE0E7FF);
const appShadow = Color(0x1A312E81);

final lightTheme =
    ThemeData.from(
      colorScheme: const ColorScheme.light(
        primary: appPrimary,
        secondary: appPrimarySoft,
        onSecondary: appForeground,
        onSurface: appForeground,
        error: Color(0xFFDC2626),
        outline: appBorder,
      ),
    ).copyWith(
      scaffoldBackgroundColor: appBackground,
      typography: Typography.material2021(),
      splashFactory: InkSparkle.splashFactory,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 34,
          fontWeight: FontWeight.w700,
          color: appForeground,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: appForeground,
        ),
        titleLarge: TextStyle(fontFamily: 'Tajawal', fontSize: 20, fontWeight: FontWeight.w700, color: appForeground),
        titleMedium: TextStyle(fontFamily: 'Tajawal', fontSize: 16, fontWeight: FontWeight.w700, color: appForeground),
        titleSmall: TextStyle(fontFamily: 'Tajawal', fontSize: 14, fontWeight: FontWeight.w700, color: appForeground),
        bodyLarge: TextStyle(fontFamily: 'Tajawal', fontSize: 16, fontWeight: FontWeight.w500, color: appForeground),
        bodyMedium: TextStyle(fontFamily: 'Tajawal', fontSize: 14, fontWeight: FontWeight.w500, color: appForeground),
        bodySmall: TextStyle(fontFamily: 'Tajawal', fontSize: 13, color: appMutedForeground),
        labelLarge: TextStyle(fontFamily: 'Tajawal', fontSize: 15, fontWeight: FontWeight.w700),
        labelMedium: TextStyle(fontFamily: 'Tajawal', fontSize: 13, fontWeight: FontWeight.w700),
        labelSmall: TextStyle(fontFamily: 'Tajawal', fontSize: 12, fontWeight: FontWeight.w700),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: appSurface,
        foregroundColor: appForeground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: appForeground,
        ),
        iconTheme: IconThemeData(color: appPrimary, size: 24),
      ),
      cardTheme: CardThemeData(
        color: appSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: appBorder, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: appPrimary,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontFamily: 'Tajawal', fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: appPrimary,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontFamily: 'Tajawal', fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: appPrimary,
          minimumSize: const Size(64, 48),
          side: const BorderSide(color: appBorder, width: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontFamily: 'Tajawal', fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: appPrimary,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontFamily: 'Tajawal', fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: appSurface,
        selectedItemColor: appPrimary,
        unselectedItemColor: appMutedForeground,
        selectedLabelStyle: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w700, fontSize: 13),
        unselectedLabelStyle: TextStyle(fontFamily: 'Tajawal', fontSize: 13),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(color: appBorder, thickness: 1, space: 1),
      iconTheme: const IconThemeData(color: appPrimary, size: 24),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: appPrimary, linearTrackColor: appSoftSurface),
    );
