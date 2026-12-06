import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/prayer_service.dart';
import '../services/settings.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'adhkar_screen.dart';
import 'prayer_screen.dart';
import 'qibla_screen.dart';
import 'hadith_screen.dart';
import 'kids_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigate});
  final void Function(int tab) onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    final result = calculatePrayerTimes(city: settings.city, method: settings.method);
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإسلام'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            tooltip: 'التنبيهات',
            onPressed: () => _showNotificationsInfo(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(greeting, style: Theme.of(context).textTheme.displayLarge),
          const SizedBox(height: 4),
          Text('السلام عليكم ورحمة الله وبركاته',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_month, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (hijri.isNotEmpty)
                            Text(hijri, style: Theme.of(context).textTheme.titleMedium),
                          Text(gregorian, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('الصلاة القادمة',
                              style: TextStyle(color: AppColors.muted, fontSize: 12)),
                          Text(next.key,
                              style: Theme.of(context).textTheme.headlineMedium),
                          Text('بعد ${arabicDigits('$hours')} ساعة و${arabicDigits('$minutes')} دقيقة',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(formatTime(next.value),
                            style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary)),
                        Text('${settings.city.name} • ${settings.method.label}',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'اختصارات'),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              _Shortcut(
                icon: Icons.menu_book,
                label: 'القرآن الكريم',
                onTap: () => widget.onNavigate(1),
              ),
              _Shortcut(
                icon: Icons.handshake_outlined,
                label: 'الأذكار',
                onTap: () => widget.onNavigate(2),
              ),
              _Shortcut(
                icon: Icons.explore,
                label: 'اتجاه القبلة',
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const QiblaScreen())),
              ),
              _Shortcut(
                icon: Icons.access_time,
                label: 'مواقيت الصلاة',
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PrayerScreen())),
              ),
              _Shortcut(
                icon: Icons.auto_stories,
                label: 'الحديث الشريف',
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const HadithScreen())),
              ),
              _Shortcut(
                icon: Icons.child_care,
                label: 'ركن الأطفال',
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const KidsScreen())),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'متابعة يومية'),
          const SizedBox(height: 12),
          AppCard(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const AdhkarScreen(initialCategory: 'morning'))),
            child: Row(
              children: [
                const Icon(Icons.wb_sunny_outlined,
                    color: AppColors.accent, size: 32),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ورد اليوم',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text('أذكار الصباح والمساء — ابدأ يومك بذكر الله',
                          style: TextStyle(color: AppColors.muted, fontSize: 13)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left, color: AppColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            onTap: () => widget.onNavigate(1),
            child: const Row(
              children: [
                Icon(Icons.bookmark_border, color: AppColors.accent, size: 32),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('واصل قراءتك',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text('القرآن الكريم كاملاً — نص عثماني موثق (تنزيل)',
                          style: TextStyle(color: AppColors.muted, fontSize: 13)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_left, color: AppColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'المواقيت محسوبة محلياً على جهازك بطريقة ${settings.method.label} — وليست بثاً مباشراً.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showNotificationsInfo(BuildContext context) {
    final settings = AppSettings.instance;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('التنبيهات'),
        content: Text(settings.notificationsEnabled
            ? 'التنبيهات مفعلة. تصلك التذكيرات داخل التطبيق عند فتحه. يمكنك إيقافها من الإعدادات.'
            : 'التنبيهات متوقفة حالياً. يمكنك تفعيلها من الإعدادات.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primary, size: 28),
          const SizedBox(height: 8),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
