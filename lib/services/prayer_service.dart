import 'package:adhan/adhan.dart';
import 'package:hijri/hijri_calendar.dart';

import '../data/cities.dart';

/// مواقيت الصلاة — حساب محلي عبر حزمة adhan (لا يوجد ادعاء ببث مباشر).
/// الطريقة الافتراضية: الهيئة المصرية العامة للمساحة.
class PrayerTimesResult {
  PrayerTimesResult({
    required this.city,
    required this.method,
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.qiblaDegrees,
    required this.calculatedAt,
  });

  final CityInfo city;
  final PrayerMethod method;
  final DateTime date;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final double qiblaDegrees;
  final DateTime calculatedAt;

  Map<String, DateTime> get asMap => {
        'الفجر': fajr,
        'الشروق': sunrise,
        'الظهر': dhuhr,
        'العصر': asr,
        'المغرب': maghrib,
        'العشاء': isha,
      };

  /// الصلاة القادمة ووقتها.
  MapEntry<String, DateTime> nextPrayer([DateTime? now]) {
    final n = now ?? DateTime.now();
    for (final e in asMap.entries) {
      if (e.key == 'الشروق') continue;
      if (e.value.isAfter(n)) return e;
    }
    return MapEntry('الفجر', fajr.add(const Duration(days: 1)));
  }
}

CalculationParameters _paramsFor(PrayerMethod method) {
  final params = switch (method) {
    PrayerMethod.egyptian => CalculationMethod.egyptian,
    PrayerMethod.muslimWorldLeague => CalculationMethod.muslim_world_league,
    PrayerMethod.ummAlQura => CalculationMethod.umm_al_qura,
    PrayerMethod.kuwait => CalculationMethod.kuwait,
    PrayerMethod.qatar => CalculationMethod.qatar,
    PrayerMethod.karachi => CalculationMethod.karachi,
    PrayerMethod.dubai => CalculationMethod.dubai,
    PrayerMethod.singapore => CalculationMethod.singapore,
    PrayerMethod.turkey => CalculationMethod.turkey,
    PrayerMethod.northAmerica => CalculationMethod.north_america,
  }
      .getParameters();
  params.madhab = Madhab.shafi;
  return params;
}

PrayerTimesResult calculatePrayerTimes({
  required CityInfo city,
  required PrayerMethod method,
  DateTime? date,
  Duration? utcOffset,
}) {
  final day = date ?? DateTime.now();
  final coords = Coordinates(city.latitude, city.longitude);
  final params = _paramsFor(method);
  final pt = date == null
      ? PrayerTimes.today(coords, params)
      : PrayerTimes(coords, DateComponents.from(day), params,
          utcOffset: utcOffset);
  final qibla = Qibla(coords);
  return PrayerTimesResult(
    city: city,
    method: method,
    date: day,
    fajr: pt.fajr,
    sunrise: pt.sunrise,
    dhuhr: pt.dhuhr,
    asr: pt.asr,
    maghrib: pt.maghrib,
    isha: pt.isha,
    qiblaDegrees: qibla.direction,
    calculatedAt: DateTime.now(),
  );
}

/// التاريخ الهجري (تقويم أم القرى عبر حزمة hijri).
String hijriDateString([DateTime? date]) {
  const months = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];
  try {
    final h = HijriCalendar.now();
    final m = (h.hMonth >= 1 && h.hMonth <= 12) ? months[h.hMonth - 1] : '';
    return '${h.hDay} $m ${h.hYear} هـ';
  } catch (_) {
    return '';
  }
}

/// أقرب بداية رمضان قادمة (تقديرية — تُحدد برؤية الهلال).
DateTime nextRamadanStart([DateTime? now]) {
  final n = now ?? DateTime.now();
  const candidates = [
    // تقديرات تقريبية لبداية رمضان — تُحدد برؤية الهلال.
    '2027-02-08',
    '2028-01-28',
    '2029-01-17',
    '2030-01-06',
  ];
  for (final c in candidates) {
    final d = DateTime.parse(c);
    if (d.isAfter(n)) return d;
  }
  return DateTime.parse(candidates.last);
}
