import 'package:flutter/material.dart';

/// نظام التصميم — design/design_tokens.json
class AppColors {
  static const ivory = Color(0xFFF7F5EF);
  static const surface = Color(0xFFFFFFFF);
  static const primary = Color(0xFF123C35);
  static const primaryDeep = Color(0xFF0B2925);
  static const accent = Color(0xFFC6A66A);
  static const text = Color(0xFF1F2926);
  static const muted = Color(0xFF7B827D);
  static const border = Color(0xFFE7E3D9);
  static const success = Color(0xFF4D8068);
  // داكن
  static const darkBg = Color(0xFF0F1F1C);
  static const darkSurface = Color(0xFF1A2E29);
  static const darkBorder = Color(0xFF2C423C);
  static const darkText = Color(0xFFF1EFE6);
  static const darkMuted = Color(0xFFA8B0A6);
}

ThemeData buildTheme(Brightness brightness, double fontScale) {
  final isDark = brightness == Brightness.dark;
  final base = isDark ? ThemeData.dark() : ThemeData.light();
  final scheme = ColorScheme(
    brightness: brightness,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    secondary: AppColors.accent,
    onSecondary: AppColors.primaryDeep,
    error: const Color(0xFFB3261E),
    onError: Colors.white,
    surface: isDark ? AppColors.darkSurface : AppColors.surface,
    onSurface: isDark ? AppColors.darkText : AppColors.text,
  );
  final textColor = isDark ? AppColors.darkText : AppColors.text;
  final muted = isDark ? AppColors.darkMuted : AppColors.muted;
  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor:
        isDark ? AppColors.darkBg : AppColors.ivory,
    primaryColor: AppColors.primary,
    textTheme: base.textTheme.apply(
      bodyColor: textColor,
      displayColor: textColor,
    ).copyWith(
      displayLarge: TextStyle(fontSize: 28 * fontScale, fontWeight: FontWeight.w700, color: textColor, fontFamily: 'Cairo'),
      headlineMedium: TextStyle(fontSize: 23 * fontScale, fontWeight: FontWeight.w700, color: textColor, fontFamily: 'Cairo'),
      titleLarge: TextStyle(fontSize: 18 * fontScale, fontWeight: FontWeight.w700, color: textColor, fontFamily: 'Cairo'),
      titleMedium: TextStyle(fontSize: 16 * fontScale, fontWeight: FontWeight.w600, color: textColor, fontFamily: 'Cairo'),
      bodyLarge: TextStyle(fontSize: 15 * fontScale, color: textColor, fontFamily: 'Cairo'),
      bodyMedium: TextStyle(fontSize: 15 * fontScale, color: textColor, fontFamily: 'Cairo'),
      bodySmall: TextStyle(fontSize: 12 * fontScale, color: muted, fontFamily: 'Cairo'),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.ivory,
      foregroundColor: textColor,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(fontSize: 18 * fontScale, fontWeight: FontWeight.w700, color: textColor, fontFamily: 'Cairo'),
    ),
    cardTheme: CardTheme(
      color: isDark ? AppColors.darkSurface : AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: muted,
      selectedLabelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12 * fontScale, fontWeight: FontWeight.w700),
      unselectedLabelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12 * fontScale),
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: TextStyle(fontFamily: 'Cairo', fontSize: 16 * fontScale, fontWeight: FontWeight.w700),
      ),
    ),
    dialogTheme: DialogTheme(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}

/// تنسيق الوقت بصيغة 12 ساعة مع ص/م.
String formatTime(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  final period = t.hour < 12 ? 'ص' : 'م';
  return '$h:$m $period';
}

/// أرقام عربية مشرقية للعرض.
String arabicDigits(String input) {
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  var out = input;
  for (var i = 0; i < 10; i++) {
    out = out.replaceAll(en[i], ar[i]);
  }
  return out;
}
