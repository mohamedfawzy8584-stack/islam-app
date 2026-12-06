import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../services/prayer_service.dart';
import '../services/settings.dart';
import '../theme.dart';
import '../widgets/common.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  double? _heading;
  bool _noSensor = false;
  StreamSubscription<CompassEvent>? _sub;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _sub = FlutterCompass.events?.listen((event) {
      if (!mounted) return;
      setState(() => _heading = event.heading);
    }, onError: (_) {
      if (mounted) setState(() => _noSensor = true);
    });
    // إن لم يصل أي حدث خلال 4 ثوانٍ، نعتبر الحساس غير متاح.
    _timer = Timer(const Duration(seconds: 4), () {
      if (mounted && _heading == null) setState(() => _noSensor = true);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    final result =
        calculatePrayerTimes(city: settings.city, method: settings.method);
    final qibla = result.qiblaDegrees;
    final relative = _heading == null ? null : (qibla - _heading! + 360) % 360;

    return Scaffold(
      appBar: AppBar(title: const Text('اتجاه القبلة')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              children: [
                Text('اتجاه القبلة من ${settings.city.name}',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  '${arabicDigits(qibla.toStringAsFixed(0))}° من الشمال — نحو الكعبة المشرفة في مكة المكرمة',
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 260,
                  height: 260,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.ivory,
                          border: Border.all(color: AppColors.border, width: 2),
                        ),
                      ),
                      // علامات الاتجاهات
                      ...['ش', 'ق', 'ج', 'غ'].asMap().entries.map((e) {
                        final angle = e.key * math.pi / 2;
                        return Positioned(
                          left: 130 + 112 * math.sin(angle) - 10,
                          top: 130 - 112 * math.cos(angle) - 10,
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: Text(e.value,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary)),
                          ),
                        );
                      }),
                      // إبرة القبلة (تدور حسب اتجاه الهاتف إن توفر)
                      Transform.rotate(
                        angle: ((relative ?? 0) * math.pi / 180),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.navigation,
                                size: 72, color: AppColors.accent),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text('القبلة',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      ),
                      const Positioned(
                        bottom: 18,
                        child: Icon(Icons.phone_android,
                            size: 20, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_heading != null)
                  Text(
                    'اتجاه هاتفك الآن: ${arabicDigits(_heading!.toStringAsFixed(0))}° — أدر الهاتف حتى تشير الإبرة الذهبية للأعلى',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  )
                else if (_noSensor)
                  Text(
                    'حساس البوصلة غير متاح على هذا الجهاز أو لم يمنح الإذن. يمكنك الاعتماد على الدرجة أعلاه مع بوصلة خارجية: اتجه نحو ${arabicDigits(qibla.toStringAsFixed(0))}° من الشمال في ${settings.city.name}.',
                    style: const TextStyle(color: AppColors.muted),
                    textAlign: TextAlign.center,
                  )
                else
                  const Text('جارٍ قراءة حساس البوصلة...',
                      style: TextStyle(color: AppColors.muted)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'كيف تعاير البوصلة؟'),
          const SizedBox(height: 12),
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('1. ابتعد عن المعادن والمغناطيس والأجهزة الكهربائية.'),
                SizedBox(height: 6),
                Text('2. حرّك هاتفك في شكل رقم 8 عدة مرات حتى تستقر الإبرة.'),
                SizedBox(height: 6),
                Text('3. ضع الهاتف مسطحاً على سطح مستوٍ، ثم أدره حتى تشير الإبرة الذهبية إلى الأعلى.'),
                SizedBox(height: 6),
                Text('4. إن لم يستجب الحساس، استخدم الدرجة المكتوبة أعلاه مع أي بوصلة عادية.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
