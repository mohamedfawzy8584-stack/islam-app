import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

import '../data/cities.dart';
import '../services/prayer_service.dart';
import '../services/settings.dart';
import '../theme.dart';
import '../widgets/common.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  String? _locationMessage;
  bool _locating = false;

  Future<void> _useMyLocation() async {
    setState(() {
      _locating = true;
      _locationMessage = null;
    });
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() => _locationMessage =
            'تم رفض إذن الموقع. يمكنك اختيار مدينتك يدوياً من القائمة.');
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
          locationSettings:
              const LocationSettings(accuracy: LocationAccuracy.medium));
      CityInfo nearest = kCities.first;
      var best = double.infinity;
      for (final c in kCities) {
        final d = (c.latitude - pos.latitude).abs() +
            (c.longitude - pos.longitude).abs();
        if (d < best) {
          best = d;
          nearest = c;
        }
      }
      await AppSettings.instance.setCity(nearest.name);
      setState(() => _locationMessage =
          'تم تحديد أقرب مدينة لك: ${nearest.name}. يمكنك تغييرها يدوياً في أي وقت.');
    } catch (e) {
      setState(() => _locationMessage =
          'تعذر تحديد موقعك حالياً. تحقق من تفعيل الموقع، أو اختر مدينتك يدوياً.');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    final result =
        calculatePrayerTimes(city: settings.city, method: settings.method);
    final next = result.nextPrayer();
    final now = DateTime.now();
    final remaining = next.value.difference(now);
    final gregorian = DateFormat('EEEE، d MMMM yyyy', 'ar').format(now);
    final hijri = hijriDateString();

    return Scaffold(
      appBar: AppBar(title: const Text('مواقيت الصلاة')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
        children: [
          AppCard(
            child: Row(
              children: [
                const IconBadge(icon: Icons.location_city_rounded),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(settings.city.name,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 2),
                      Text('${settings.city.country} • ${settings.method.label}',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: _locating ? null : _useMyLocation,
                  icon: const Icon(Icons.my_location_rounded, size: 16),
                  label: Text(_locating ? 'جارٍ...' : 'موقعي'),
                ),
              ],
            ),
          ),
          if (_locationMessage != null) ...[
            const SizedBox(height: 8),
            Text(_locationMessage!,
                style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: AppColors.success)),
          ],
          const SizedBox(height: 12),
          HeroCard(
            padding: const EdgeInsets.all(16),
            child: Stack(
              children: [
                Positioned(
                  left: -20,
                  bottom: -16,
                  child: Icon(Icons.mosque_rounded,
                      size: 104,
                      color: Colors.white.withValues(alpha: 0.06)),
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
                        Text(gregorian,
                            style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 10.5,
                                color:
                                    Colors.white.withValues(alpha: 0.55))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('${next.key} ',
                            style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        Text(formatTime(next.value),
                            style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent)),
                        const Spacer(),
                        Text(
                          'باقي ${arabicDigits('${remaining.inHours}')} س ${arabicDigits('${remaining.inMinutes % 60}')} د',
                          style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.75)),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'مواقيت اليوم'),
          const SizedBox(height: 10),
          for (final entry in result.asMap.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _PrayerRow(
                name: entry.key,
                time: entry.value,
                highlight: entry.key == next.key,
              ),
            ),
          const SizedBox(height: 10),
          const SectionHeader(title: 'الإعدادات'),
          const SizedBox(height: 10),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const IconBadge(
                      icon: Icons.calculate_rounded, size: 38),
                  title: const Text('حساب الطريقة',
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  subtitle: Text(settings.method.label,
                      style: Theme.of(context).textTheme.bodySmall),
                  trailing: Icon(Icons.chevron_left_rounded,
                      color: AppSkin.muted(context)),
                  onTap: () => _pickMethod(context),
                ),
                Divider(height: 1, color: AppSkin.border(context)),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const IconBadge(
                      icon: Icons.location_on_rounded, size: 38),
                  title: const Text('المدينة',
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  subtitle: Text(settings.city.name,
                      style: Theme.of(context).textTheme.bodySmall),
                  trailing: Icon(Icons.chevron_left_rounded,
                      color: AppSkin.muted(context)),
                  onTap: () => _pickCity(context),
                ),
                Divider(height: 1, color: AppSkin.border(context)),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const IconBadge(
                      icon: Icons.notifications_none_rounded, size: 38),
                  title: const Text('التنبيهات والتذكير',
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  subtitle: Text('تذكيرات داخل التطبيق عند فتحه',
                      style: Theme.of(context).textTheme.bodySmall),
                  value: settings.notificationsEnabled,
                  onChanged: (v) => settings.setNotifications(v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'المواقيت محسوبة محلياً على جهازك وليست بثاً مباشراً، وقد تختلف دقيقة أو دقيقتين حسب الطريقة. راجع تقويم مدينتك الرسمي عند الحاجة.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _pickCity(BuildContext context) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('اختر المدينة'),
        children: [
          SizedBox(
            width: double.maxFinite,
            height: 400,
            child: ListView(
              children: kCities
                  .map((c) => ListTile(
                        title: Text(c.name),
                        subtitle: Text(c.country),
                        trailing: c.name == AppSettings.instance.cityName
                            ? const Icon(Icons.check_rounded,
                                color: AppColors.success)
                            : null,
                        onTap: () => Navigator.of(ctx).pop(c.name),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
    if (selected != null) {
      await AppSettings.instance.setCity(selected);
      if (mounted) setState(() {});
    }
  }

  Future<void> _pickMethod(BuildContext context) async {
    final selected = await showDialog<PrayerMethod>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('طريقة حساب المواقيت'),
        children: PrayerMethod.values
            .map((m) => ListTile(
                  title: Text(m.label),
                  trailing: m == AppSettings.instance.method
                      ? const Icon(Icons.check_rounded,
                          color: AppColors.success)
                      : null,
                  onTap: () => Navigator.of(ctx).pop(m),
                ))
            .toList(),
      ),
    );
    if (selected != null) {
      await AppSettings.instance.setMethod(selected);
      if (mounted) setState(() {});
    }
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.name,
    required this.time,
    required this.highlight,
  });
  final String name;
  final DateTime time;
  final bool highlight;

  IconData get _icon {
    switch (name) {
      case 'الفجر':
        return Icons.nightlight_round;
      case 'الشروق':
        return Icons.wb_sunny_rounded;
      case 'الظهر':
        return Icons.light_mode_rounded;
      case 'العصر':
        return Icons.wb_twilight_rounded;
      case 'المغرب':
        return Icons.nights_stay_rounded;
      default:
        return Icons.dark_mode_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.primary
            : AppSkin.surface(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlight ? AppColors.primary : AppSkin.border(context),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: highlight
                  ? Colors.white.withValues(alpha: 0.12)
                  : AppColors.accentSoft.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(_icon,
                size: 18,
                color: highlight ? AppColors.accent : AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 15.5,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
                color: highlight ? Colors.white : AppSkin.text(context),
              ),
            ),
          ),
          if (highlight)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ChipPill(
                text: 'القادمة',
                color: AppColors.accent,
                background: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          Text(
            formatTime(time),
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: highlight ? AppColors.accent : AppSkin.text(context),
            ),
          ),
        ],
      ),
    );
  }
}
