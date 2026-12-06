import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islam/main.dart';
import 'package:islam/services/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.instance.load();
    await FavoritesStore.instance.load();
  });

  testWidgets('التطبيق يعمل بالعربية RTL مع شريط تنقل سفلي من 4 عناصر',
      (tester) async {
    await tester.pumpWidget(const IslamApp());
    await tester.pumpAndSettle();

    // الاتجاه RTL على مستوى التطبيق.
    final directionality =
        tester.widget<Directionality>(find.byType(Directionality).first);
    expect(directionality.textDirection, TextDirection.rtl);

    // شريط التنقل السفلي.
    expect(find.text('الرئيسية'), findsWidgets);
    expect(find.text('القرآن'), findsWidgets);
    expect(find.text('الأذكار'), findsWidgets);
    expect(find.text('المزيد'), findsWidgets);
    expect(find.text('الإسلام'), findsWidgets);
  });

  testWidgets('الانتقال إلى تبويب القرآن يعرض قائمة السور',
      (tester) async {
    await tester.pumpWidget(const IslamApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('القرآن').first);
    await tester.pumpAndSettle();

    expect(find.text('سورة الفاتحة'), findsOneWidget);
    expect(find.text('سورة البقرة'), findsOneWidget);
    expect(find.byKey(const Key('quranSearch')), findsOneWidget);
  });

  testWidgets('الانتقال إلى تبويب الأذكار يعرض التصنيفات',
      (tester) async {
    await tester.pumpWidget(const IslamApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('الأذكار').first);
    await tester.pumpAndSettle();

    expect(find.text('أذكار الصباح'), findsWidgets);
    expect(find.text('أذكار المساء'), findsWidgets);
  });

  testWidgets('الانتقال إلى تبويب المزيد يعرض الأقسام', (tester) async {
    await tester.pumpWidget(const IslamApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('المزيد').first);
    await tester.pumpAndSettle();

    expect(find.text('مواقيت الصلاة'), findsWidgets);
    expect(find.text('اتجاه القبلة'), findsWidgets);
    expect(find.text('الحديث الشريف'), findsWidgets);
    expect(find.text('ركن الأطفال'), findsWidgets);
    expect(find.text('رمضان'), findsWidgets);
    expect(find.text('المفضلة'), findsWidgets);

    // القائمة قابلة للتمرير — نمرر حتى تظهر العناصر الأخيرة.
    await tester.scrollUntilVisible(
      find.text('الإعدادات'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsWidgets);
    expect(find.text('حول التطبيق'), findsWidgets);
  });
}
