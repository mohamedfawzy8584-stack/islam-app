import 'package:flutter/material.dart';

/// لوحة واحدة لكل الشاشات: أخضر عميق + كريمي + ذهبي.
class AppColors {
  // الوضع الفاتح
  static const ivory = Color(0xFFF6F1E7);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFFBF7EF);
  static const primary = Color(0xFF0B2B26);
  static const primaryMid = Color(0xFF123B33);
  static const primaryDeep = Color(0xFF071E1A);
  static const accent = Color(0xFFD9A441);
  static const accentSoft = Color(0xFFF3E4C2);
  static const text = Color(0xFF12211E);
  static const muted = Color(0xFF77817C);
  static const border = Color(0xFFE8E0D0);
  static const success = Color(0xFF2E7D5B);
  // الوضع الداكن
  static const darkBg = Color(0xFF071E1A);
  static const darkSurface = Color(0xFF0F2A25);
  static const darkBorder = Color(0xFF1E3C35);
  static const darkText = Color(0xFFF3EEE1);
  static const darkMuted = Color(0xFFA3AEA6);

  static const heroGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF16443A), Color(0xFF0B2B26), Color(0xFF071E1A)],
  );
  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE7C173), Color(0xFFD9A441)],
  );
}

/// ألوان حسب الوضع الحالي (فاتح/داكن).
class AppSkin {
  const AppSkin._();

  static bool isDark(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark;
  static Color bg(BuildContext c) =>
      isDark(c) ? AppColors.darkBg : AppColors.ivory;
  static Color surface(BuildContext c) =>
      isDark(c) ? AppColors.darkSurface : AppColors.surface;
  static Color text(BuildContext c) =>
      isDark(c) ? AppColors.darkText : AppColors.text;
  static Color muted(BuildContext c) =>
      isDark(c) ? AppColors.darkMuted : AppColors.muted;
  static Color border(BuildContext c) =>
      isDark(c) ? AppColors.darkBorder : AppColors.border;
  static Color tint(BuildContext c) =>
      isDark(c) ? const Color(0xFF14342D) : AppColors.surfaceAlt;
}

ThemeData buildTheme(Brightness brightness, double fontScale) {
  final isDark = brightness == Brightness.dark;
  final base = isDark ? ThemeData.dark() : ThemeData.light();
  final textColor = isDark ? AppColors.darkText : AppColors.text;
  final muted = isDark ? AppColors.darkMuted : AppColors.muted;
  final surface = isDark ? AppColors.darkSurface : AppColors.surface;
  final border = isDark ? AppColors.darkBorder : AppColors.border;
  final bg = isDark ? AppColors.darkBg : AppColors.ivory;
  final tint = isDark ? const Color(0xFF14342D) : AppColors.surfaceAlt;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    secondary: AppColors.accent,
    onSecondary: AppColors.primaryDeep,
    error: const Color(0xFFB3261E),
    onError: Colors.white,
    surface: surface,
    onSurface: textColor,
  );

  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    canvasColor: bg,
    primaryColor: AppColors.primary,
    dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
    textTheme: base.textTheme
        .apply(bodyColor: textColor, displayColor: textColor)
        .copyWith(
          displayLarge: TextStyle(
              fontSize: 27 * fontScale,
              fontWeight: FontWeight.w700,
              color: textColor,
              fontFamily: 'Cairo',
              height: 1.25),
          displayMedium: TextStyle(
              fontSize: 23 * fontScale,
              fontWeight: FontWeight.w700,
              color: textColor,
              fontFamily: 'Cairo'),
          headlineMedium: TextStyle(
              fontSize: 21 * fontScale,
              fontWeight: FontWeight.w700,
              color: textColor,
              fontFamily: 'Cairo'),
          titleLarge: TextStyle(
              fontSize: 17.5 * fontScale,
              fontWeight: FontWeight.w700,
              color: textColor,
              fontFamily: 'Cairo'),
          titleMedium: TextStyle(
              fontSize: 15.5 * fontScale,
              fontWeight: FontWeight.w600,
              color: textColor,
              fontFamily: 'Cairo'),
          bodyLarge: TextStyle(
              fontSize: 15 * fontScale, color: textColor, fontFamily: 'Cairo'),
          bodyMedium: TextStyle(
              fontSize: 14 * fontScale, color: textColor, fontFamily: 'Cairo'),
          bodySmall: TextStyle(
              fontSize: 12 * fontScale, color: muted, fontFamily: 'Cairo'),
          labelLarge: TextStyle(
              fontSize: 13.5 * fontScale,
              fontWeight: FontWeight.w700,
              color: textColor,
              fontFamily: 'Cairo'),
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      foregroundColor: textColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
          fontSize: 18 * fontScale,
          fontWeight: FontWeight.w700,
          color: textColor,
          fontFamily: 'Cairo'),
    ),
    cardTheme: CardTheme(
      color: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: tint,
      hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      prefixIconColor: muted,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.4),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: tint,
      selectedColor: AppColors.primary,
      side: BorderSide(color: border),
      shape: const StadiumBorder(),
      labelStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 12.5 * fontScale,
          fontWeight: FontWeight.w600,
          color: textColor),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: surface,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: muted,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 15 * fontScale,
            fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: BorderSide(color: border),
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14 * fontScale,
            fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13 * fontScale,
            fontWeight: FontWeight.w700),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : null),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? AppColors.primary : null),
    ),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(color: AppColors.accent),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.primaryDeep,
      contentTextStyle: const TextStyle(
          fontFamily: 'Cairo', color: Colors.white, fontSize: 13),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogTheme(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 17 * fontScale,
          fontWeight: FontWeight.w700,
          color: textColor),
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
