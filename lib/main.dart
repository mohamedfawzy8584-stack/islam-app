import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/adhkar_screen.dart';
import 'screens/home_screen.dart';
import 'screens/more_screen.dart';
import 'screens/prayer_screen.dart';
import 'screens/quran_screen.dart';
import 'services/settings.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.instance.load();
  await FavoritesStore.instance.load();
  runApp(const IslamApp());
}

class IslamApp extends StatelessWidget {
  const IslamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (context, _) {
        final settings = AppSettings.instance;
        final brightness = settings.themeMode == ThemeMode.dark
            ? Brightness.dark
            : settings.themeMode == ThemeMode.light
                ? Brightness.light
                : MediaQuery.platformBrightnessOf(context);
        return MaterialApp(
          title: 'الإسلام',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: buildTheme(brightness, settings.fontScale),
          home: const MainShell(),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _goTo(int tab) => setState(() => _index = tab);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(onNavigate: _goTo),
            const PrayerScreen(),
            const QuranListScreen(),
            const AdhkarScreen(),
            const MoreScreen(),
          ],
        ),
        bottomNavigationBar: _BottomNav(index: _index, onTap: _goTo),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onTap});
  final int index;
  final void Function(int) onTap;

  static const _items = <({IconData icon, String label})>[
    (icon: Icons.home_rounded, label: 'الرئيسية'),
    (icon: Icons.access_time_rounded, label: 'الصلاة'),
    (icon: Icons.menu_book_rounded, label: 'القرآن'),
    (icon: Icons.volunteer_activism_rounded, label: 'الأذكار'),
    (icon: Icons.grid_view_rounded, label: 'المزيد'),
  ];

  @override
  Widget build(BuildContext context) {
    final dark = AppSkin.isDark(context);
    return Container(
      decoration: BoxDecoration(
        color: AppSkin.surface(context),
        border: Border(top: BorderSide(color: AppSkin.border(context))),
        boxShadow: dark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0F0B2B26),
                  blurRadius: 18,
                  offset: Offset(0, -4),
                ),
              ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 5),
                          decoration: BoxDecoration(
                            color: index == i
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            _items[i].icon,
                            size: 21,
                            color: index == i
                                ? Colors.white
                                : AppSkin.muted(context),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _items[i].label,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 10.5,
                            fontWeight:
                                index == i ? FontWeight.w700 : FontWeight.w500,
                            color: index == i
                                ? AppColors.primary
                                : AppSkin.muted(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
