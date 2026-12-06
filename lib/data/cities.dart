// مدن مختارة بإحداثياتها (بيانات جغرافية عامة).
class CityInfo {
  const CityInfo(this.name, this.country, this.latitude, this.longitude);
  final String name;
  final String country;
  final double latitude;
  final double longitude;
}

const List<CityInfo> kCities = [
  CityInfo('القاهرة', 'مصر', 30.0444, 31.2357),
  CityInfo('الجيزة', 'مصر', 30.0131, 31.2089),
  CityInfo('الإسكندرية', 'مصر', 31.2001, 29.9187),
  CityInfo('المنصورة', 'مصر', 31.0409, 31.3785),
  CityInfo('طنطا', 'مصر', 30.7865, 31.0004),
  CityInfo('الزقازيق', 'مصر', 30.5877, 31.5020),
  CityInfo('بنها', 'مصر', 30.4695, 31.1848),
  CityInfo('بورسعيد', 'مصر', 31.2653, 32.3019),
  CityInfo('السويس', 'مصر', 29.9668, 32.5498),
  CityInfo('الإسماعيلية', 'مصر', 30.5965, 32.2715),
  CityInfo('المنيا', 'مصر', 28.1099, 30.7503),
  CityInfo('أسيوط', 'مصر', 27.1809, 31.1837),
  CityInfo('سوهاج', 'مصر', 26.5560, 31.6948),
  CityInfo('قنا', 'مصر', 26.1551, 32.7160),
  CityInfo('الأقصر', 'مصر', 25.6872, 32.6396),
  CityInfo('أسوان', 'مصر', 24.0889, 32.8998),
  CityInfo('مكة المكرمة', 'السعودية', 21.3891, 39.8579),
  CityInfo('المدينة المنورة', 'السعودية', 24.5247, 39.5692),
  CityInfo('الرياض', 'السعودية', 24.7136, 46.6753),
  CityInfo('جدة', 'السعودية', 21.4858, 39.1925),
  CityInfo('دبي', 'الإمارات', 25.2048, 55.2708),
  CityInfo('الدوحة', 'قطر', 25.2854, 51.5310),
  CityInfo('الكويت', 'الكويت', 29.3759, 47.9774),
  CityInfo('عمّان', 'الأردن', 31.9454, 35.9284),
  CityInfo('القدس', 'فلسطين', 31.7683, 35.2137),
];

/// طرق حساب مواقيت الصلاة المتاحة (حزمة adhan).
enum PrayerMethod {
  egyptian('الهيئة المصرية العامة للمساحة', 'egyptian'),
  muslimWorldLeague('رابطة العالم الإسلامي', 'mwl'),
  ummAlQura('أم القرى — مكة المكرمة', 'ummAlQura'),
  kuwait('الكويت', 'kuwait'),
  qatar('قطر', 'qatar'),
  karachi('كراتشي — جامعة العلوم الإسلامية', 'karachi'),
  dubai('دبي — الخليج', 'dubai'),
  singapore('سنغافورة', 'singapore'),
  turkey('تركيا — رئاسة الشؤون الدينية', 'turkey'),
  northAmerica('أمريكا الشمالية', 'northAmerica');

  const PrayerMethod(this.label, this.key);
  final String label;
  final String key;
}
