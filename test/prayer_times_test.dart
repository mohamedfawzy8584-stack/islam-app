import 'package:flutter_test/flutter_test.dart';
import 'package:islam/data/cities.dart';
import 'package:islam/services/prayer_service.dart';

void main() {
  group('حساب مواقيت الصلاة (حزمة adhan)', () {
    test('مواقيت القاهرة مرتبة زمنياً والفجر قبل الشروق', () {
      final city = kCities.firstWhere((c) => c.name == 'القاهرة');
      final r = calculatePrayerTimes(
        city: city,
        method: PrayerMethod.egyptian,
        date: DateTime(2026, 12, 7),
        utcOffset: const Duration(hours: 2),
      );
      expect(r.fajr.isBefore(r.sunrise), isTrue);
      expect(r.sunrise.isBefore(r.dhuhr), isTrue);
      expect(r.dhuhr.isBefore(r.asr), isTrue);
      expect(r.asr.isBefore(r.maghrib), isTrue);
      expect(r.maghrib.isBefore(r.isha), isTrue);
      // الفجر في القاهرة في ديسمبر حوالي 5 صباحاً.
      expect(r.fajr.hour, inInclusiveRange(4, 6)); // 05:05 بتوقيت القاهرة
      expect(r.maghrib.hour, inInclusiveRange(16, 18));
    });

    test('الصلاة القادمة بعد الفجر هي الشروق/الظهر حسب الوقت', () {
      final city = kCities.firstWhere((c) => c.name == 'القاهرة');
      final r = calculatePrayerTimes(
        city: city,
        method: PrayerMethod.egyptian,
        date: DateTime(2026, 12, 7),
        utcOffset: const Duration(hours: 2),
      );
      final next = r.nextPrayer(DateTime(2026, 12, 7, 6, 0));
      expect(next.key, isNot('الفجر'));
      expect(next.value.isAfter(DateTime(2026, 12, 7, 6, 0)), isTrue);
    });

    test('اتجاه القبلة من القاهرة حوالي 136 درجة', () {
      final city = kCities.firstWhere((c) => c.name == 'القاهرة');
      final r = calculatePrayerTimes(city: city, method: PrayerMethod.egyptian);
      expect(r.qiblaDegrees, greaterThan(130));
      expect(r.qiblaDegrees, lessThan(143));
    });

    test('طريقة أم القرى تعطي مواقيت مختلفة قليلاً عن المصرية', () {
      final city = kCities.firstWhere((c) => c.name == 'مكة المكرمة');
      final a = calculatePrayerTimes(city: city, method: PrayerMethod.egyptian);
      final b = calculatePrayerTimes(city: city, method: PrayerMethod.ummAlQura);
      expect(a.fajr != b.fajr || a.isha != b.isha, isTrue);
    });

    test('التاريخ الهجري يعرض بصيغة عربية', () {
      final h = hijriDateString();
      expect(h, isNotEmpty);
      expect(h, contains('هـ'));
    });
  });
}
