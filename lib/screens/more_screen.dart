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
    final worship = <_MoreItem>[
      _MoreItem('مواقيت الصلاة', 'الفجر والشروق والظهر والعصر والمغرب والعشاء',
          Icons.access_time_rounded, const PrayerScreen()),
      _MoreItem('اتجاه القبلة', 'بوصلة القبلة ودرجة الاتجاه',
          Icons.explore_rounded, const QiblaScreen()),
      _MoreItem('الحديث الشريف', 'أحاديث موثقة بمصادرها ودرجاتها',
          Icons.auto_stories_rounded, const HadithScreen()),
      _MoreItem('رمضان', 'العد التنازلي والإمساكية ومتابعة الصيام',
          Icons.nightlight_round, const RamadanScreen()),
    ];
    final content = <_MoreItem>[
      _MoreItem('ركن الأطفال', 'دروس قصيرة واختبار بسيط',
          Icons.child_care_rounded, const KidsScreen()),
      _MoreItem('المفضلة', 'آيات وأذكار وأحاديث محفوظة',
          Icons.favorite_rounded, const FavoritesScreen()),
    ];
    final app = <_MoreItem>[
      _MoreItem('الإعدادات', 'المظهر وحجم الخط والمدينة والتنبيهات',
          Icons.settings_rounded, const SettingsScreen()),
      _MoreItem('مصادر المحتوى', 'القرآن والأذكار والأحاديث',
          Icons.verified_rounded, const SourcesScreen()),
      _MoreItem('حول التطبيق', 'الإسلام — الإصدار 1.0.0',
          Icons.info_outline_rounded, const AboutScreen()),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
          children: [
            Text('المزيد', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 14),
            const SectionHeader(title: 'العبادة'),
            const SizedBox(height: 10),
            _MoreGroup(items: worship),
            const SizedBox(height: 18),
            const SectionHeader(title: 'المحتوى'),
            const SizedBox(height: 10),
            _MoreGroup(items: content),
            const SizedBox(height: 18),
            const SectionHeader(title: 'التطبيق'),
            const SizedBox(height: 10),
            _MoreGroup(items: app),
          ],
        ),
      ),
    );
  }
}

class _MoreGroup extends StatelessWidget {
  const _MoreGroup({required this.items});
  final List<_MoreItem> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 1, color: AppSkin.border(context)),
            InkWell(
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => items[i].screen)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    IconBadge(icon: items[i].icon, size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            items[i].title,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            items[i].subtitle,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_left_rounded,
                        color: AppSkin.muted(context)),
                  ],
                ),
              ),
            ),
          ],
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
