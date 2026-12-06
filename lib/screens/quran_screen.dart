import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/surahs.dart';
import '../services/quran_repository.dart';
import '../services/settings.dart';
import '../theme.dart';
import '../widgets/common.dart';

class QuranListScreen extends StatefulWidget {
  const QuranListScreen({super.key});

  @override
  State<QuranListScreen> createState() => _QuranListScreenState();
}

class _QuranListScreenState extends State<QuranListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = kSurahs.where((s) {
      if (_query.isEmpty) return true;
      return s.name.contains(_query) || s.number.toString() == _query;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('القرآن الكريم')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              key: const Key('quranSearch'),
              decoration: InputDecoration(
                hintText: 'ابحث عن سورة...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.border),
                ),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(Icons.verified, size: 16, color: AppColors.success),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'النص العثماني الموثق — مشروع تنزيل (CC BY 3.0)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off,
                    title: 'لا توجد سورة بهذا الاسم',
                    subtitle: 'جرّب اسماً آخر أو رقم السورة',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final s = filtered[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppCard(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => QuranReaderScreen(surah: s)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  arabicDigits('${s.number}'),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('سورة ${s.name}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 17)),
                                    Text(
                                      '${arabicDigits('${s.ayahCount}')} آية • ${s.isMeccan ? 'مكية' : 'مدنية'}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_left,
                                  color: AppColors.muted),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class QuranReaderScreen extends StatefulWidget {
  const QuranReaderScreen({super.key, required this.surah});
  final SurahInfo surah;

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  List<String>? _ayahs;
  int _juz = 1;
  double _fontDelta = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final ayahs =
          await QuranRepository.instance.ayahsOf(widget.surah.number);
      final juz =
          await QuranRepository.instance.juzOf(widget.surah.number, 0);
      if (!mounted) return;
      setState(() {
        _ayahs = ayahs;
        _juz = juz;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'تعذر تحميل نص السورة. تحقق من ملفات التطبيق وحاول مجدداً.');
    }
  }

  void _openSurah(SurahInfo s) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => QuranReaderScreen(surah: s)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    final fontSize = (20 + _fontDelta) * settings.fontScale;
    final favs = FavoritesStore.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text('سورة ${widget.surah.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_fields),
            tooltip: 'حجم الخط',
            onPressed: () => setState(() {
              _fontDelta = _fontDelta >= 8 ? -4 : _fontDelta + 4;
            }),
          ),
        ],
      ),
      body: _error != null
          ? EmptyState(icon: Icons.error_outline, title: 'خطأ في التحميل', subtitle: _error)
          : _ayahs == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  children: [
                    AppCard(
                      child: Column(
                        children: [
                          Text(
                            'سورة ${widget.surah.name}',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${arabicDigits('${widget.surah.ayahCount}')} آية • ${widget.surah.isMeccan ? 'مكية' : 'مدنية'} • الجزء ${arabicDigits('$_juz')}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const Divider(height: 20),
                          if (widget.surah.number != 1 && widget.surah.number != 9)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                QuranRepository.instance.basmala,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: fontSize,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          Text.rich(
                            TextSpan(
                              children: [
                                for (var i = 0; i < _ayahs!.length; i++)
                                  TextSpan(
                                    children: [
                                      TextSpan(text: '${_ayahs![i]} '),
                                      WidgetSpan(
                                        alignment: PlaceholderAlignment.middle,
                                        child: InkWell(
                                          onTap: () async {
                                            final messenger =
                                                ScaffoldMessenger.of(context);
                                            await favs.toggleAyah(
                                                widget.surah.number, i + 1);
                                            if (mounted) setState(() {});
                                            if (mounted) {
                                              messenger.showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                      favs.isAyahBookmarked(
                                                              widget.surah.number,
                                                              i + 1)
                                                          ? 'تم حفظ الآية في المفضلة'
                                                          : 'تم حذف الآية من المفضلة'),
                                                  duration: const Duration(seconds: 1),
                                                ),
                                              );
                                            }
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 4, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: favs.isAyahBookmarked(
                                                      widget.surah.number, i + 1)
                                                  ? AppColors.accent.withValues(alpha: 0.35)
                                                  : Colors.transparent,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              '﴿${arabicDigits('${i + 1}')}﴾',
                                              style: TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: fontSize - 2,
                                                color: AppColors.accent,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const TextSpan(text: ' '),
                                    ],
                                  ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: fontSize,
                              height: 2.0,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (widget.surah.number > 1)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _openSurah(kSurahs[widget.surah.number - 2]),
                              child: Text('سورة ${kSurahs[widget.surah.number - 2].name}'),
                            ),
                          ),
                        if (widget.surah.number > 1 && widget.surah.number < 114)
                          const SizedBox(width: 12),
                        if (widget.surah.number < 114)
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _openSurah(kSurahs[widget.surah.number]),
                              child: Text('سورة ${kSurahs[widget.surah.number].name}'),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(
                                text:
                                    'سورة ${widget.surah.name} — النص العثماني الموثق (مشروع تنزيل)'));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('تم النسخ'), duration: Duration(seconds: 1)),
                            );
                          },
                          icon: const Icon(Icons.copy),
                          label: const Text('نسخ مرجع السورة'),
                        ),
                      ],
                    ),
                    Text(
                      'المصدر: مشروع تنزيل — النص العثماني (CC BY 3.0)، tanzil.net. اضغط على رقم الآية لحفظها في المفضلة.',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
    );
  }
}
