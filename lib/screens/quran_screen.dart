import 'package:flutter/gestures.dart';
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
  String _filter = 'الكل';

  @override
  Widget build(BuildContext context) {
    final filtered = kSurahs.where((s) {
      final okFilter = _filter == 'الكل' ||
          (_filter == 'مكية' && s.isMeccan) ||
          (_filter == 'مدنية' && !s.isMeccan);
      if (!okFilter) return false;
      if (_query.isEmpty) return true;
      return s.name.contains(_query) || s.number.toString() == _query;
    }).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
              child: Row(
                children: [
                  Text('القرآن الكريم',
                      style: Theme.of(context).textTheme.displayMedium),
                  const Spacer(),
                  const ChipPill(
                    text: 'نص عثماني موثق',
                    color: AppColors.primary,
                    icon: Icons.verified_rounded,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
              child: TextField(
                key: const Key('quranSearch'),
                decoration: const InputDecoration(
                  hintText: 'ابحث عن سورة...',
                  prefixIcon: Icon(Icons.search_rounded, size: 20),
                ),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                children: [
                  for (final f in ['الكل', 'مكية', 'مدنية'])
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(f),
                        selected: _filter == f,
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: _filter == f
                              ? Colors.white
                              : AppSkin.text(context),
                        ),
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: filtered.isEmpty
                  ? const EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'لا توجد سورة بهذا الاسم',
                      subtitle: 'جرّب اسماً آخر أو رقم السورة',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(18, 6, 18, 20),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final s = filtered[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _SurahRow(
                            surah: s,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => QuranReaderScreen(surah: s),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SurahRow extends StatelessWidget {
  const _SurahRow({required this.surah, required this.onTap});
  final SurahInfo surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          _NumberBadge(number: surah.number),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'سورة ${surah.name}',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${surah.isMeccan ? 'مكية' : 'مدنية'} • ${arabicDigits('${surah.ayahCount}')} آية',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_left_rounded, color: AppSkin.muted(context)),
        ],
      ),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.number});
  final int number;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.785398, // مربع مائل (معين) كما في المصحف
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.accentSoft.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.6)),
        ),
        alignment: Alignment.center,
        child: Transform.rotate(
          angle: -0.785398,
          child: Text(
            arabicDigits('$number'),
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppSettings.instance.setLastRead(widget.surah.number, 1);
    });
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
      setState(() =>
          _error = 'تعذر تحميل نص السورة. تحقق من ملفات التطبيق وحاول مجدداً.');
    }
  }

  void _openSurah(SurahInfo s) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => QuranReaderScreen(surah: s)),
    );
  }

  Future<void> _toggleAyah(int number) async {
    final messenger = ScaffoldMessenger.of(context);
    final favs = FavoritesStore.instance;
    await favs.toggleAyah(widget.surah.number, number);
    if (!mounted) return;
    setState(() {});
    messenger.showSnackBar(
      SnackBar(
        content: Text(favs.isAyahBookmarked(widget.surah.number, number)
            ? 'تم حفظ الآية في المفضلة'
            : 'تم حذف الآية من المفضلة'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _copyReference() {
    Clipboard.setData(ClipboardData(
        text: 'سورة ${widget.surah.name} — النص العثماني الموثق (مشروع تنزيل)'));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم النسخ'), duration: Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    final fontSize = (20 + _fontDelta) * settings.fontScale;
    final favs = FavoritesStore.instance;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const SizedBox.shrink(),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_fields_rounded),
            tooltip: 'حجم الخط',
            onPressed: () => setState(() {
              _fontDelta = _fontDelta >= 8 ? -4 : _fontDelta + 4;
            }),
          ),
        ],
      ),
      body: _error != null
          ? EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'خطأ في التحميل',
              subtitle: _error)
          : _ayahs == null
              ? const SizedBox.shrink()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        gradient: AppColors.heroGradient,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'سورة ${widget.surah.name}',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${arabicDigits('${widget.surah.ayahCount}')} آية • ${widget.surah.isMeccan ? 'مكية' : 'مدنية'} • الجزء ${arabicDigits('$_juz')}',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                          if (widget.surah.number != 1 &&
                              widget.surah.number != 9) ...[
                            const SizedBox(height: 10),
                            Text(
                              QuranRepository.instance.basmala,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: fontSize,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            for (var i = 0; i < _ayahs!.length; i++)
                              TextSpan(
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () => _toggleAyah(i + 1),
                                children: [
                                  TextSpan(text: '${_ayahs![i]} '),
                                  TextSpan(
                                    text: '\uFD3F${arabicDigits('${i + 1}')}\uFD3E',
                                    style: TextStyle(
                                      fontSize: fontSize * 0.76,
                                      fontWeight: FontWeight.w700,
                                      color: favs.isAyahBookmarked(
                                              widget.surah.number, i + 1)
                                          ? AppColors.accent
                                          : AppColors.accent
                                              .withValues(alpha: 0.7),
                                    ),
                                  ),
                                  const TextSpan(text: '   '),
                                ],
                              ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: fontSize,
                          height: 1.95,
                          color: AppSkin.text(context),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (widget.surah.number < 114)
                      _SurahNavCard(
                        label: 'السورة التالية',
                        surah: kSurahs[widget.surah.number],
                        onTap: () =>
                            _openSurah(kSurahs[widget.surah.number]),
                      ),
                    if (widget.surah.number > 1) ...[
                      const SizedBox(height: 6),
                      Center(
                        child: TextButton(
                          onPressed: () => _openSurah(
                              kSurahs[widget.surah.number - 2]),
                          child: Text(
                              'السورة السابقة: ${kSurahs[widget.surah.number - 2].name}'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Text(
                      'المصدر: مشروع تنزيل — النص العثماني (CC BY 3.0)، tanzil.net. اضغط على الآية لحفظها في المفضلة.',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppSkin.surface(context),
          border: Border(top: BorderSide(color: AppSkin.border(context))),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ReaderBarButton(
                  icon: Icons.text_decrease_rounded,
                  label: 'أصغر',
                  onTap: () => setState(() {
                    _fontDelta = (_fontDelta - 2).clamp(-6, 12);
                  }),
                ),
                _ReaderBarButton(
                  icon: Icons.text_increase_rounded,
                  label: 'أكبر',
                  onTap: () => setState(() {
                    _fontDelta = (_fontDelta + 2).clamp(-6, 12);
                  }),
                ),
                _ReaderBarButton(
                  icon: Icons.copy_rounded,
                  label: 'نسخ',
                  onTap: _copyReference,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReaderBarButton extends StatelessWidget {
  const _ReaderBarButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// بطاقة الانتقال للسورة التالية، بنفس لغة بطاقة "واصل قراءتك" في الرئيسية.
class _SurahNavCard extends StatelessWidget {
  const _SurahNavCard({
    required this.label,
    required this.surah,
    required this.onTap,
  });

  final String label;
  final SurahInfo surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_rounded,
                size: 18, color: AppColors.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.5,
                    color: AppSkin.muted(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'سورة ${surah.name}',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppSkin.text(context),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_left_rounded,
              size: 20, color: AppSkin.muted(context)),
        ],
      ),
    );
  }
}
