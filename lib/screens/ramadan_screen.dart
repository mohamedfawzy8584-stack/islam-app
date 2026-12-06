import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/prayer_service.dart';
import '../services/settings.dart';
import '../theme.dart';
import '../widgets/common.dart';

class RamadanScreen extends StatefulWidget {
  const RamadanScreen({super.key});

  @override
  State<RamadanScreen> createState() => _RamadanScreenState();
}

class _RamadanScreenState extends State<RamadanScreen> {
  bool _fastedToday = false;
  int _streak = 0;
  final Map<String, bool> _goals = {
    'صلاة الفجر في وقتها': false,
    'قراءة جزء من القرآن': false,
    'صدقة اليوم': false,
    'صلاة التراويح': false,
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  String get _todayKey =>
      DateTime.now().toIso8601String().substring(0, 10);

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _fastedToday = prefs.getBool('fast_$_todayKey') ?? false;
      _streak = prefs.getInt('fastStreak') ?? 0;
      for (final k in _goals.keys) {
        _goals[k] = prefs.getBool('goal_${_todayKey}_$k') ?? false;
      }
    });
  }

  Future<void> _toggleFast(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('fast_$_todayKey', v);
    final newStreak = v ? _streak + 1 : (_streak > 0 ? _streak - 1 : 0);
    await prefs.setInt('fastStreak', newStreak);
    setState(() {
      _fastedToday = v;
      _streak = newStreak;
    });
  }

  Future<void> _toggleGoal(String k, bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('goal_${_todayKey}_$k', v);
    setState(() => _goals[k] = v);
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    final result =
        calculatePrayerTimes(city: settings.city, method: settings.method);
    final ramadan = nextRamadanStart();
    final daysLeft = ramadan.difference(DateTime.now()).inDays;
    final doneGoals = _goals.values.where((v) => v).length;

    return Scaffold(
      appBar: AppBar(title: const Text('رمضان')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              children: [
                const Icon(Icons.nightlight_round,
                    size: 40, color: AppColors.accent),
                const SizedBox(height: 8),
                Text('رمضان القادم',
                    style: Theme.of(context).textTheme.titleLarge),
                Text(
                  'يتبقى ${arabicDigits('$daysLeft')} يوماً تقريباً',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                const Text(
                  'التاريخ تقديري — بداية الشهر تُحدد برؤية الهلال.',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'إمساكية اليوم'),
          const SizedBox(height: 12),
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text('الإمساك (الفجر)',
                          style: TextStyle(color: AppColors.muted)),
                      Text(formatTime(result.fajr),
                          style: Theme.of(context).textTheme.headlineMedium),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      const Text('الإفطار (المغرب)',
                          style: TextStyle(color: AppColors.muted)),
                      Text(formatTime(result.maghrib),
                          style: Theme.of(context).textTheme.headlineMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text('حسب مدينة ${settings.city.name} وطريقة ${settings.method.label}',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          const SectionHeader(title: 'متابعة الصيام'),
          const SizedBox(height: 12),
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('صمت اليوم؟',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text('أيام الصيام المتتالية: ${arabicDigits('$_streak')}',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Switch(
                  value: _fastedToday,
                  activeColor: AppColors.success,
                  onChanged: _toggleFast,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'أهداف اليوم'),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: _goals.isEmpty ? 0 : doneGoals / _goals.length,
                  backgroundColor: AppColors.border,
                  color: AppColors.success,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 4),
                Text(
                    'أنجزت ${arabicDigits('$doneGoals')} من ${arabicDigits('${_goals.length}')} أهداف',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                for (final e in _goals.entries)
                  CheckboxListTile(
                    title: Text(e.key),
                    value: e.value,
                    activeColor: AppColors.success,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (v) => _toggleGoal(e.key, v ?? false),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('دعاء الإفطار',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                SizedBox(height: 6),
                Text(
                  'ذهب الظمأ، وابتلت العروق، وثبت الأجر إن شاء الله',
                  style: TextStyle(fontFamily: 'Amiri', fontSize: 19, height: 1.9),
                ),
                SizedBox(height: 4),
                Text('المصدر: سنن أبي داود (2357) — حسن',
                    style: TextStyle(color: AppColors.muted, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
