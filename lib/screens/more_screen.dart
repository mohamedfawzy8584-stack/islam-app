import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/common.dart';
import 'favorites_screen.dart';
import 'hadith_screen.dart';
import 'kids_screen.dart';
import 'prayer_screen.dart';
import 'qibla_screen.dart';
import 'ramadan_screen.dart';
import 'settings_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <_MoreItem>[
      _MoreItem('مواقيت الصلاة', 'الفجر والشروق والظهر والعصر والمغرب والعشاء',
          Icons.access_time, const PrayerScreen()),
      _MoreItem('اتجاه القبلة', 'بوصلة القبلة ودرجة الاتجاه',
          Icons.explore, const QiblaScreen()),
      _MoreItem('الحديث الشريف', 'أحاديث موثقة بمصادرها ودرجاتها',
          Icons.auto_stories, const HadithScreen()),
      _MoreItem('ركن الأطفال', 'دروس قصيرة واختبار بسيط',
          Icons.child_care, const KidsScreen()),
      _MoreItem('رمضان', 'العد التنازلي والإمساكية ومتابعة الصيام',
          Icons.nightlight_round, const RamadanScreen()),
      _MoreItem('المفضلة', 'آيات وأذكار وأحاديث محفوظة',
          Icons.favorite, const FavoritesScreen()),
      _MoreItem('الإعدادات', 'المظهر وحجم الخط والمدينة والتنبيهات',
          Icons.settings, const SettingsScreen()),
      _MoreItem('مصادر المحتوى', 'القرآن والأذكار والأحاديث',
          Icons.source, const SourcesScreen()),
      _MoreItem('حول التطبيق', 'الإسلام — الإصدار 1.0.0',
          Icons.info_outline, const AboutScreen()),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('المزيد')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => item.screen)),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(item.icon, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 16)),
                          Text(item.subtitle,
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_left, color: AppColors.muted),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MoreItem {
  const _MoreItem(this.title, this.subtitle, this.icon, this.screen);
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget screen;
}
