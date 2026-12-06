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
    final relative =
        _heading == null ? qibla : (qibla - _heading! + 360) % 360;

    return Scaffold(
      appBar: AppBar(title: const Text('اتجاه القبلة')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
        children: [
          AppCard(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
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
                const SizedBox(height: 18),
                _CompassDial(angle: relative * math.pi / 180),
                const SizedBox(height: 16),
                if (_heading != null)
                  Text(
                    'اتجاه هاتفك الآن: ${arabicDigits(_heading!.toStringAsFixed(0))}° — أدر الهاتف حتى تشير إبرة الكعبة للأعلى',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  )
                else if (_noSensor)
                  Text(
                    'حساس البوصلة غير متاح على هذا الجهاز أو لم يُمنح الإذن. استخدم الدرجة أعلاه مع أي بوصلة: اتجه نحو ${arabicDigits(qibla.toStringAsFixed(0))}° من الشمال في ${settings.city.name}.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  )
                else
                  Text('جارٍ قراءة حساس البوصلة...',
                      style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'كيف تعاير البوصلة؟'),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _Step(
                    number: '١',
                    text: 'ابتعد عن المعادن والمغناطيس والأجهزة الكهربائية.'),
                SizedBox(height: 10),
                _Step(
                    number: '٢',
                    text: 'حرّك هاتفك في شكل رقم ٨ عدة مرات حتى تستقر الإبرة.'),
                SizedBox(height: 10),
                _Step(
                    number: '٣',
                    text:
                        'ضع الهاتف مسطحاً على سطح مستوٍ، ثم أدره حتى تشير إبرة الكعبة إلى الأعلى.'),
                SizedBox(height: 10),
                _Step(
                    number: '٤',
                    text:
                        'إن لم يستجب الحساس، استخدم الدرجة المكتوبة أعلاه مع أي بوصلة عادية.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});
  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.accentSoft.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            number,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}

class _CompassDial extends StatelessWidget {
  const _CompassDial({required this.angle});
  final double angle;

  @override
  Widget build(BuildContext context) {
    final dark = AppSkin.isDark(context);
    return SizedBox(
      width: 288,
      height: 288,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(288, 288),
            painter: _DialPainter(
              dark: dark,
              border: AppSkin.border(context),
              text: AppSkin.text(context),
            ),
          ),
          Transform.rotate(
            angle: angle,
            child: SizedBox(
              width: 288,
              height: 288,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    top: 44,
                    child: Container(
                      width: 4,
                      height: 92,
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const Positioned(top: 16, child: _KaabaBadge()),
                ],
              ),
            ),
          ),
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: AppSkin.surface(context),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.5)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x140B2B26),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                '${arabicDigits(angle * 180 / math.pi > 180 ? '${(360 - angle * 180 / math.pi).round()}' : '${(angle * 180 / math.pi).round()}')}°',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KaabaBadge extends StatelessWidget {
  const _KaabaBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.accent, width: 1.6),
      ),
      child: Center(
        child: Container(
          height: 4,
          color: AppColors.accent.withValues(alpha: 0.9),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({required this.dark, required this.border, required this.text});
  final bool dark;
  final Color border;
  final Color text;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    canvas.drawCircle(
      center,
      radius - 2,
      Paint()
        ..color = dark ? const Color(0xFF14342D) : AppColors.surfaceAlt
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      radius - 2,
      Paint()
        ..color = AppColors.accent.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    for (var i = 0; i < 72; i++) {
      final major = i % 6 == 0;
      final angle = i * 5 * math.pi / 180;
      final outer = radius - 12;
      final inner = outer - (major ? 12 : 6);
      final p1 = Offset(
        center.dx + outer * math.sin(angle),
        center.dy - outer * math.cos(angle),
      );
      final p2 = Offset(
        center.dx + inner * math.sin(angle),
        center.dy - inner * math.cos(angle),
      );
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = major
              ? AppColors.accent.withValues(alpha: 0.7)
              : border
          ..strokeWidth = major ? 2 : 1.2
          ..strokeCap = StrokeCap.round,
      );
    }

    void letter(String ch, double dx, double dy) {
      final tp = TextPainter(
        text: TextSpan(
          text: ch,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: text.withValues(alpha: 0.75),
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      tp.paint(
        canvas,
        Offset(center.dx + dx - tp.width / 2, center.dy + dy - tp.height / 2),
      );
    }

    letter('ش', 0, -radius + 46);
    letter('ج', 0, radius - 46);
    letter('ق', radius - 46, 0);
    letter('غ', -radius + 46, 0);
  }

  @override
  bool shouldRepaint(covariant _DialPainter old) =>
      old.dark != dark || old.border != border || old.text != text;
}
