import 'dart:convert';

import 'package:flutter/services.dart';

/// تحميل النص القرآني العثماني الموثق (مشروع تنزيل — CC BY 3.0)
/// من الأصول المحلية. لا يوجد أي نص مولد أو مخترع.
class QuranRepository {
  QuranRepository._();
  static final QuranRepository instance = QuranRepository._();

  Map<String, dynamic>? _data;
  bool _loading = false;

  Future<void> _ensureLoaded() async {
    if (_data != null) return;
    if (_loading) {
      while (_data == null) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      return;
    }
    _loading = true;
    try {
      final raw =
          await rootBundle.loadString('assets/quran/quran_uthmani.json');
      _data = jsonDecode(raw) as Map<String, dynamic>;
    } finally {
      _loading = false;
    }
  }

  /// آيات السورة (1..114) كنصوص عثمانية.
  Future<List<String>> ayahsOf(int surahNumber) async {
    await _ensureLoaded();
    final surahs = _data!['surahs'] as List<dynamic>;
    final surah = surahs[surahNumber - 1] as Map<String, dynamic>;
    return (surah['ayahs'] as List<dynamic>)
        .map((e) => (e as String).replaceAll('\uFEFF', ''))
        .toList();
  }

  /// الجزء الذي تقع فيه الآية.
  Future<int> juzOf(int surahNumber, int ayahIndex) async {
    await _ensureLoaded();
    final surahs = _data!['surahs'] as List<dynamic>;
    final surah = surahs[surahNumber - 1] as Map<String, dynamic>;
    final juz = surah['juz'] as List<dynamic>;
    if (ayahIndex < 0 || ayahIndex >= juz.length) return 1;
    return juz[ayahIndex] as int;
  }

  /// البسملة كما وردت في بداية السورة (للسور ما عدا 1 و9).
  String get basmala => 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';
}
