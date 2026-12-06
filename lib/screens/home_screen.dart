import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/surahs.dart';
import '../services/prayer_service.dart';
import '../services/quran_repository.dart';
import '../services/settings.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'favorites_screen.dart';
import 'hadith_screen.dart';
import 'kids_screen.dart';
import 'qibla_screen.dart';
import 'quran_screen.dart';
import 'ramadan_screen.dart';
import 'settings_screen.dart';

/// آية اليوم — مراجع ثابتة (سورة، آية) والنص يُقرأ من ملف القرآن الموثق.
const List<List<int>> _dailyRefs = [
  [94, 5],
  [13, 28],
  [3, 139],
  [2, 152],
  [91, 9],
  [55, 13],
  [103, 3],
  [94, 6],
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigate});
  final void Function(int tab) onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;
  late Future<String> _verse;

  @override
  void initState() {
    super.initState();
    _verse = _loadVerse();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<int> get _todayRef => _dailyRefs[DateTime.now().day % _dailyRefs.length];

  Future<String> _loadVerse() async {
    final ref = _todayRef;
    try {
      final ayahs = await QuranRepository.instance.ayahsOf(ref[0]);
      final i = (ref[1] - 1).clamp(0, ayahs.length - 1);
      return ayahs[i];
    } catch (_) {
      return '';
    }
  }

  void _push(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    final result =
        calculatePrayerTimes(city: settings.city, method: settings.method);
    final next = result.nextPrayer();
    final now = DateTime.now();
    final remaining = next.value.difference(now);
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;
    final hour = now.hour;
    final greeting = hour < 12
        ? 'صباح الخير'
        : hour < 17
            ? 'نهارك سعيد'
            : hour < 20
                ? 'مساء الخير'
                : 'ليلة هادئة';
    final gregorian = DateFormat('EEEE، d MMMM yyyy', 'ar').format(now);
    final hijri = hijriDateString();

    final features = <({IconData icon, String label, VoidCallback onTap})>[
      (
        icon: Icons.menu_book_rounded,
        label: 'القرآن',
        onTap: () => widget.onNavigate(2)
      ),
      (
        icon: Icons.access_time_rounded,
        label: 'الصلاة',
        onTap: () => widget.onNavigate(1)
      ),
      (
        icon: Icons.explore_rounded,
        label: 'القبلة',
        onTap: () => _push(const QiblaScreen())
      ),
      (
        icon: Icons.volunteer_activism_rounded,
        label: 'الأذكار',
        onTap: () => widget.onNavigate(3)
      ),
      (
        icon: Icons.auto_stories_rounded,
        label: 'الحديث',
        onTap: () => _push(const HadithScreen())
      ),
      (
        icon: Icons.child_care_rounded,
        label: 'الأطفال',
        onTap: () => _push(const KidsScreen())
      ),
      (
        icon: Icons.nightlight_round,
        label: 'رمضان',
        onTap: () => _push(const RamadanScreen())
      ),
      (
        icon: Icons.favorite_rounded,
        label: 'المفضلة',
        onTap: () => _push(const FavoritesScreen())
      ),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 26),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'الإسلام',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(greeting,
                          style: Theme.of(context).textTheme.displayLarge),
                      const SizedBox(height: 2),
                      Text('السلام عليكم ورحمة الله وبركاته',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                _RoundIconButton(
                  icon: Icons.settings_outlined,
                  tooltip: 'الإعدادات',
                  onTap: () => _push(const SettingsScreen()),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _NextPrayerCard(
              hijri: hijri,
              gregorian: gregorian,
              city: settings.city.name,
              nextName: next.key,
              nextTime: next.value,
              hours: hours,
              minutes: minutes,
              fajr: result.fajr,
              dhuhr: result.dhuhr,
              asr: result.asr,
              maghrib: result.maghrib,
              isha: result.isha,
              onTap: () => widget.onNavigate(1),
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: 'الأقسام'),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.86,
              children: [
                for (final f in features)
                  _FeatureTile(
                    icon: f.icon,
                    label: f.label,
                    onTap: f.onTap,
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: 'آية اليوم'),
            const SizedBox(height: 10),
            _DailyVerseCard(
              verse: _verse,
              surahName: kSurahs[_todayRef[0] - 1].name,
              ayahNumber: _todayRef[1],
            ),
            const SizedBox(height: 14),
            _ContinueReadingCard(
              settings: settings,
              onTap: () {
                final n = settings.lastSurah;
                if (n >= 1 && n <= kSurahs.length) {
                  _push(QuranReaderScreen(surah: kSurahs[n - 1]));
                } else {
                  widget.onNavigate(2);
                }
              },
            ),
            const SizedBox(height: 16),
            Text(
              'المواقيت محسوبة محلياً على جهازك بطريقة ${settings.method.label} — وليست بثاً مباشراً.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppSkin.surface(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppSkin.border(context)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Tooltip(
          message: tooltip ?? '',
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, size: 21, color: AppSkin.text(context)),
          ),
        ),
      ),
    );
  }
}

class _NextPrayerCard extends StatelessWidget {
  const _NextPrayerCard({
    required this.hijri,
    required this.gregorian,
    required this.city,
    required this.nextName,
    required this.nextTime,
    required this.hours,
    required this.minutes,
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.onTap,
  });

  final String hijri;
  final String gregorian;
  final String city;
  final String nextName;
  final DateTime nextTime;
  final int hours;
  final int minutes;
  final DateTime fajr;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final prayers = <MapEntry<String, DateTime>>[
      MapEntry('الفجر', fajr),
      MapEntry('الظهر', dhuhr),
      MapEntry('العصر', asr),
      MapEntry('المغرب', maghrib),
      MapEntry('العشاء', isha),
    ];
    final white70 = Colors.white.withValues(alpha: 0.72);

    return HeroCard(
      onTap: onTap,
      child: Stack(
        children: [
          Positioned(
            left: -26,
            bottom: -18,
            child: Icon(
              Icons.mosque_rounded,
              size: 132,
              color: Colors.white.withValues(alpha: 0.06),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (hijri.isNotEmpty)
                    ChipPill(
                      text: hijri,
                      color: AppColors.accent,
                      background: Colors.white.withValues(alpha: 0.10),
                      icon: Icons.calendar_month_rounded,
                    ),
                  const Spacer(),
                  const Icon(Icons.location_on_rounded,
                      size: 14, color: AppColors.accent),
                  const SizedBox(width: 4),
                  Text(
                    city,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      color: white70,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'الصلاة القادمة',
                style: TextStyle(
                    fontFamily: 'Cairo', fontSize: 12.5, color: white70),
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    nextName,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatTime(nextTime),
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.timer_outlined, size: 14, color: white70),
                  const SizedBox(width: 5),
                  Text(
                    'باقي ${arabicDigits('$hours')} س ${arabicDigits('$minutes')} د',
                    style: TextStyle(
                        fontFamily: 'Cairo', fontSize: 12, color: white70),
                  ),
                  const Spacer(),
                  Text(
                    gregorian,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10.5,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    for (final p in prayers)
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              p.key,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11.5,
                                fontWeight: p.key == nextName
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: p.key == nextName
                                    ? AppColors.accent
                                    : Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              formatTime(p.value),
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 10.5,
                                color: p.key == nextName
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: p.key == nextName
                                    ? AppColors.accent
                                    : Colors.transparent,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      radius: 18,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconBadge(icon: icon, size: 38, radius: 12),
          const SizedBox(height: 7),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyVerseCard extends StatelessWidget {
  const _DailyVerseCard({
    required this.verse,
    required this.surahName,
    required this.ayahNumber,
  });
  final Future<String> verse;
  final String surahName;
  final int ayahNumber;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ChipPill(
                text: 'سورة $surahName • آية ${arabicDigits('$ayahNumber')}',
                color: AppColors.primary,
                background: AppColors.accentSoft.withValues(alpha: 0.5),
                icon: Icons.menu_book_rounded,
              ),
              const Spacer(),
              FutureBuilder<String>(
                future: verse,
                builder: (context, snap) {
                  final text = snap.data ?? '';
                  if (text.isEmpty) return const SizedBox.shrink();
                  return IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'نسخ الآية',
                    icon: Icon(Icons.copy_rounded,
                        size: 17, color: AppSkin.muted(context)),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('الآية موجودة في شاشة القرآن'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          FutureBuilder<String>(
            future: verse,
            builder: (context, snap) {
              final text = snap.data ?? '';
              return Text(
                text.isEmpty ? '﴿ ﴾' : '﴿ $text ﴾',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 19 * AppSettings.instance.fontScale,
                  height: 2.0,
                  color: AppSkin.text(context),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ContinueReadingCard extends StatelessWidget {
  const _ContinueReadingCard({required this.settings, required this.onTap});
  final AppSettings settings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final n = settings.lastSurah;
    final has = n >= 1 && n <= kSurahs.length;
    final surah = has ? kSurahs[n - 1] : null;
    final progress =
        has ? (settings.lastAyah / surah!.ayahCount).clamp(0.0, 1.0) : 0.0;

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          ProgressRing(
            value: progress,
            size: 60,
            child: Text(
              '${arabicDigits('${(progress * 100).round()}')}%',
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('واصل قراءتك',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(
                  has ? 'سورة ${surah!.name}' : 'ابدأ القراءة',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  has
                      ? 'آية ${arabicDigits('${settings.lastAyah}')} • ${arabicDigits('${surah!.ayahCount}')} آية'
                      : 'القرآن الكريم كاملاً — نص عثماني موثق',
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
