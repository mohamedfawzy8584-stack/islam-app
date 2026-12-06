import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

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
      // أقرب مدينة من القائمة لإحداثياتك.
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

    return Scaffold(
      appBar: AppBar(title: const Text('مواقيت الصلاة')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(settings.city.name,
                          style: Theme.of(context).textTheme.titleLarge),
                    ),
                    TextButton.icon(
                      onPressed: _locating ? null : _useMyLocation,
                      icon: const Icon(Icons.my_location, size: 18),
                      label: Text(_locating ? 'جارٍ التحديد...' : 'موقعي'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'طريقة الحساب: ${settings.method.label}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  'حساب محلي على جهازك — آخر تحديث ${formatTime(result.calculatedAt)} اليوم',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (_locationMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(_locationMessage!,
                      style: const TextStyle(color: AppColors.success)),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickCity(context),
                        icon: const Icon(Icons.location_city),
                        label: const Text('تغيير المدينة'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickMethod(context),
                        icon: const Icon(Icons.calculate),
                        label: const Text('طريقة الحساب'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'مواقيت اليوم'),
          const SizedBox(height: 12),
          for (final entry in result.asMap.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: entry.key == next.key
                            ? AppColors.primary
                            : AppColors.ivory,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        entry.key == 'الشروق'
                            ? Icons.wb_sunny
                            : entry.key == 'الفجر'
                                ? Icons.nightlight_round
                                : entry.key == 'المغرب'
                                    ? Icons.nights_stay
                                    : Icons.access_time,
                        color: entry.key == next.key
                            ? Colors.white
                            : AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(entry.key,
                          style: TextStyle(
                              fontWeight: entry.key == next.key
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              fontSize: 16)),
                    ),
                    if (entry.key == next.key)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('القادمة',
                            style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700)),
                      ),
                    const SizedBox(width: 8),
                    Text(formatTime(entry.value),
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'الصلاة القادمة: ${next.key} ${formatTime(next.value)} — بعد ${arabicDigits('${next.value.difference(now).inHours}')} ساعة و${arabicDigits('${next.value.difference(now).inMinutes % 60}')} دقيقة.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'تنبيه: المواقيت محسوبة محلياً وليست بثاً مباشراً، وقد تختلف دقيقة أو دقيقتين حسب الطريقة. راجع تقويم مدينتك الرسمي عند الحاجة.',
            style: TextStyle(color: AppColors.muted, fontSize: 12),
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
                        trailing:
                            c.name == AppSettings.instance.cityName
                                ? const Icon(Icons.check,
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
                      ? const Icon(Icons.check, color: AppColors.success)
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
