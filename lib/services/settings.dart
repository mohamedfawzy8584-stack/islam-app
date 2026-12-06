import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/cities.dart';

/// إعدادات التطبيق المحفوظة محلياً.
class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  ThemeMode themeMode = ThemeMode.system;
  double fontScale = 1.0; // 0.85 صغير، 1.0 متوسط، 1.15 كبير
  String cityName = 'القاهرة';
  PrayerMethod method = PrayerMethod.egyptian;
  bool notificationsEnabled = false;
  /// آخر سورة وآية فتحها المستخدم (لمتابعة القراءة).
  int lastSurah = 0;
  int lastAyah = 0;
  bool _loaded = false;

  bool get loaded => _loaded;

  CityInfo get city =>
      kCities.firstWhere((c) => c.name == cityName, orElse: () => kCities.first);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString('themeMode') ?? 'system';
    themeMode = switch (theme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    fontScale = prefs.getDouble('fontScale') ?? 1.0;
    cityName = prefs.getString('cityName') ?? 'القاهرة';
    final m = prefs.getString('method') ?? 'egyptian';
    method = PrayerMethod.values.firstWhere((e) => e.key == m,
        orElse: () => PrayerMethod.egyptian);
    notificationsEnabled = prefs.getBool('notifications') ?? false;
    lastSurah = prefs.getInt('lastSurah') ?? 0;
    lastAyah = prefs.getInt('lastAyah') ?? 0;
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'themeMode',
        themeMode == ThemeMode.light
            ? 'light'
            : themeMode == ThemeMode.dark
                ? 'dark'
                : 'system');
    await prefs.setDouble('fontScale', fontScale);
    await prefs.setString('cityName', cityName);
    await prefs.setString('method', method.key);
    await prefs.setBool('notifications', notificationsEnabled);
    await prefs.setInt('lastSurah', lastSurah);
    await prefs.setInt('lastAyah', lastAyah);
  }

  /// تسجيل آخر موضع قراءة.
  Future<void> setLastRead(int surah, int ayah) async {
    if (lastSurah == surah && lastAyah == ayah) return;
    lastSurah = surah;
    lastAyah = ayah;
    notifyListeners();
    await _save();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    await _save();
  }

  Future<void> setFontScale(double scale) async {
    fontScale = scale;
    notifyListeners();
    await _save();
  }

  Future<void> setCity(String name) async {
    cityName = name;
    notifyListeners();
    await _save();
  }

  Future<void> setMethod(PrayerMethod m) async {
    method = m;
    notifyListeners();
    await _save();
  }

  Future<void> setNotifications(bool value) async {
    notificationsEnabled = value;
    notifyListeners();
    await _save();
  }
}

/// العلامات المرجعية والمفضلة المحفوظة محلياً.
class FavoritesStore extends ChangeNotifier {
  FavoritesStore._();
  static final FavoritesStore instance = FavoritesStore._();

  /// مفاتيح الآيات المرجعية بصيغة "surah:ayah".
  final Set<String> ayahBookmarks = {};
  final Set<String> dhikrFavorites = {};
  final Set<String> hadithFavorites = {};
  bool _loaded = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    ayahBookmarks
        .addAll(prefs.getStringList('ayahBookmarks') ?? const []);
    dhikrFavorites
        .addAll(prefs.getStringList('dhikrFavorites') ?? const []);
    hadithFavorites
        .addAll(prefs.getStringList('hadithFavorites') ?? const []);
    _loaded = true;
    notifyListeners();
  }

  bool get loaded => _loaded;

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('ayahBookmarks', ayahBookmarks.toList());
    await prefs.setStringList('dhikrFavorites', dhikrFavorites.toList());
    await prefs.setStringList('hadithFavorites', hadithFavorites.toList());
  }

  bool isAyahBookmarked(int surah, int ayah) =>
      ayahBookmarks.contains('$surah:$ayah');

  Future<void> toggleAyah(int surah, int ayah) async {
    final key = '$surah:$ayah';
    if (ayahBookmarks.contains(key)) {
      ayahBookmarks.remove(key);
    } else {
      ayahBookmarks.add(key);
    }
    notifyListeners();
    await _save();
  }

  Future<void> toggleDhikr(String id) async {
    if (dhikrFavorites.contains(id)) {
      dhikrFavorites.remove(id);
    } else {
      dhikrFavorites.add(id);
    }
    notifyListeners();
    await _save();
  }

  Future<void> toggleHadith(String id) async {
    if (hadithFavorites.contains(id)) {
      hadithFavorites.remove(id);
    } else {
      hadithFavorites.add(id);
    }
    notifyListeners();
    await _save();
  }

  Future<void> removeAyah(String key) async {
    ayahBookmarks.remove(key);
    notifyListeners();
    await _save();
  }
}
