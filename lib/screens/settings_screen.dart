import 'package:flutter/material.dart';

import '../data/cities.dart';
import '../services/settings.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SectionHeader(title: 'المظهر'),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                _themeTile(context, 'فاتح', ThemeMode.light, Icons.wb_sunny),
                _themeTile(context, 'داكن', ThemeMode.dark, Icons.nightlight_round),
                _themeTile(context, 'حسب النظام', ThemeMode.system, Icons.brightness_auto),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'حجم الخط'),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    const Text('صغير'),
                    Expanded(
                      child: Slider(
                        value: settings.fontScale,
                        min: 0.85,
                        max: 1.3,
                        divisions: 3,
                        activeColor: AppColors.primary,
                        label: settings.fontScale <= 0.9
                            ? 'صغير'
                            : settings.fontScale >= 1.2
                                ? 'كبير'
                                : 'متوسط',
                        onChanged: (v) => settings.setFontScale(v),
                      ),
                    ),
                    const Text('كبير'),
                  ],
                ),
                Text(
                  'مثال على حجم الخط: بسم الله الرحمن الرحيم',
                  style: TextStyle(fontSize: 15 * settings.fontScale, fontFamily: 'Amiri'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'الصلاة والموقع'),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                ListTile(
                  title: const Text('المدينة'),
                  subtitle: Text(settings.city.name),
                  trailing: const Icon(Icons.chevron_left),
                  contentPadding: EdgeInsets.zero,
                  onTap: () async {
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
                                        trailing: c.name == settings.cityName
                                            ? const Icon(Icons.check, color: AppColors.success)
                                            : null,
                                        onTap: () => Navigator.of(ctx).pop(c.name),
                                      ))
                                  .toList(),
                            ),
                          ),
                        ],
                      ),
                    );
                    if (selected != null) await settings.setCity(selected);
                  },
                ),
                ListTile(
                  title: const Text('طريقة حساب المواقيت'),
                  subtitle: Text(settings.method.label),
                  trailing: const Icon(Icons.chevron_left),
                  contentPadding: EdgeInsets.zero,
                  onTap: () async {
                    final selected = await showDialog<PrayerMethod>(
                      context: context,
                      builder: (ctx) => SimpleDialog(
                        title: const Text('طريقة حساب المواقيت'),
                        children: PrayerMethod.values
                            .map((m) => ListTile(
                                  title: Text(m.label),
                                  trailing: m == settings.method
                                      ? const Icon(Icons.check, color: AppColors.success)
                                      : null,
                                  onTap: () => Navigator.of(ctx).pop(m),
                                ))
                            .toList(),
                      ),
                    );
                    if (selected != null) await settings.setMethod(selected);
                  },
                ),
                SwitchListTile(
                  title: const Text('التنبيهات والتذكير'),
                  subtitle: const Text('تذكيرات داخل التطبيق عند فتحه'),
                  value: settings.notificationsEnabled,
                  activeColor: AppColors.success,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) => settings.setNotifications(v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'حول التطبيق'),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                ListTile(
                  title: const Text('الخصوصية'),
                  subtitle: const Text('جميع بياناتك محفوظة على جهازك فقط'),
                  trailing: const Icon(Icons.chevron_left),
                  contentPadding: EdgeInsets.zero,
                  onTap: () => _showInfo(context, 'الخصوصية',
                      'لا يجمع التطبيق أي بيانات شخصية ولا يرسل أي بيانات إلى أي خادم. المواقيت تُحسب محلياً على جهازك، والعلامات المرجعية والإعدادات محفوظة على جهازك فقط. إذن الموقع يُطلب فقط عند ضغطك على زر «موقعي»، ويمكنك دائماً اختيار المدينة يدوياً بدلاً منه.'),
                ),
                ListTile(
                  title: const Text('مصادر المحتوى'),
                  subtitle: const Text('القرآن والأذكار والأحاديث'),
                  trailing: const Icon(Icons.chevron_left),
                  contentPadding: EdgeInsets.zero,
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SourcesScreen())),
                ),
                ListTile(
                  title: const Text('حول التطبيق'),
                  subtitle: const Text('الإسلام — الإصدار 1.0.0'),
                  trailing: const Icon(Icons.chevron_left),
                  contentPadding: EdgeInsets.zero,
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AboutScreen())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _themeTile(BuildContext context, String label, ThemeMode mode, IconData icon) {
    final settings = AppSettings.instance;
    final selected = settings.themeMode == mode;
    return ListTile(
      leading: Icon(icon, color: selected ? AppColors.primary : AppColors.muted),
      title: Text(label),
      trailing: selected ? const Icon(Icons.check, color: AppColors.success) : null,
      contentPadding: EdgeInsets.zero,
      onTap: () => settings.setThemeMode(mode),
    );
  }

  void _showInfo(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body, style: const TextStyle(height: 1.8)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('حسناً')),
        ],
      ),
    );
  }
}

class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مصادر المحتوى')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          _SourceCard(
            title: 'القرآن الكريم',
            body: 'النص العثماني الموثق — مشروع تنزيل (Tanzil Project)، الترخيص: Creative Commons Attribution 3.0 (CC BY 3.0)، مع الإشارة إلى المصدر tanzil.net. تم الحصول على النص عبر AlQuran Cloud (api.alquran.cloud) من نسخة تنزيل.',
          ),
          _SourceCard(
            title: 'الأذكار',
            body: '«حصن المسلم من أذكار الكتاب والسنة» — سعيد بن علي بن وهف القحطاني. كل ذكر في التطبيق يحمل مصدره وعدد مرات تكراره كما في الكتاب.',
          ),
          _SourceCard(
            title: 'الأحاديث',
            body: 'صحيح البخاري وصحيح مسلم وسنن الترمذي وسنن ابن ماجه وسنن أبي داود — كل حديث يظهر كتابه ورقم الحديث ودرجة الحكم عند توفرها. لا يُدرج أي حديث دون مرجع موثوق.',
          ),
          _SourceCard(
            title: 'مواقيت الصلاة',
            body: 'حساب محلي عبر حزمة adhan مفتوحة المصدر، بالطريقة المختارة (الافتراضية: الهيئة المصرية العامة للمساحة). لا يوجد بث مباشر للمواقيت.',
          ),
          _SourceCard(
            title: 'التاريخ الهجري',
            body: 'تقويم أم القرى عبر حزمة hijri مفتوحة المصدر، وقد يختلف يوماً عن الرؤية الرسمية للهلال.',
          ),
          _SourceCard(
            title: 'ركن الأطفال',
            body: 'دروس قصيرة مراجعة لغوياً وتربوياً، مبنية على أحاديث موثقة تظهر مراجعها داخل كل درس.',
          ),
        ],
      ),
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(body, style: const TextStyle(height: 1.8)),
          ],
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حول التطبيق')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'الإسلام',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 12),
                Text('الإسلام', style: Theme.of(context).textTheme.headlineMedium),
                const Text('الإصدار 1.0.0+1', style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 8),
                const Text(
                  'تطبيق إسلامي باللغة العربية: القرآن الكريم بالنص العثماني الموثق، مواقيت الصلاة، اتجاه القبلة، الأذكار، الحديث الشريف، ركن الأطفال، ومتابعة رمضان.',
                  textAlign: TextAlign.center,
                  style: TextStyle(height: 1.8),
                ),
                const SizedBox(height: 8),
                const Text(
                  'جميع البيانات الدينية في التطبيق موثقة بمصادرها، ولا يوجد أي نص ديني مخترع أو مولد آلياً.',
                  textAlign: TextAlign.center,
                  style: TextStyle(height: 1.8, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
