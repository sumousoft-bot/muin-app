import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:test_api/scaffolding.dart' show Timeout;

import 'package:muin/app_state.dart';
import 'package:muin/widgets.dart';
import 'package:muin/main.dart';
import 'package:muin/prayer_times.dart';
import 'package:muin/services/adhan_scheduler.dart';
import 'package:muin/services/cities.dart';

/// يمشي على التطبيق كما يمشي المستخدم: كل زر يُضغط، وكل شاشة تُفتح وتُغلق.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(WidgetTester tester, [int ms = 600]) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(Duration(milliseconds: ms ~/ 8));
    }
    await tester.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
    await tester.pump(const Duration(milliseconds: 200));
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text);
    expect(finder, findsWidgets, reason: 'لم أجد «$text» على الشاشة');
    // قد يكون العنصر أسفل الصفحة؛ نمرّره إلى مجال الرؤية كما يفعل المستخدم.
    await tester.ensureVisible(finder.first);
    await settle(tester, 250);
    await tester.tap(finder.first, warnIfMissed: false);
    await settle(tester);
  }

  Future<void> tapTab(WidgetTester tester, String label) async {
    final finder = find.descendant(of: find.byType(MuinTabBar), matching: find.text(label));
    expect(finder, findsWidgets, reason: 'لم أجد تبويب «$label»');
    await tester.tap(finder.first, warnIfMissed: false);
    await settle(tester);
  }

  Future<void> scrollTop(WidgetTester tester) async {
    final lists = find.byType(ListView);
    if (lists.evaluate().isNotEmpty) {
      await tester.drag(lists.first, const Offset(0, 700));
      await settle(tester, 300);
    }
  }

  Future<void> back(WidgetTester tester) async {
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.pop();
    await settle(tester);
  }

  Future<void> openApp(WidgetTester tester) async {
    AppState.instance.setOnboarded();
    await tester.pumpWidget(const MuinApp());
    await settle(tester, 900);
    expect(find.text('الصلاة القادمة'), findsOneWidget, reason: 'لم تظهر الرئيسية');
  }

  testWidgets('رحلة ٢: الأذكار والمصحف', timeout: const Timeout(Duration(minutes: 3)), (tester) async {
    await openApp(tester);

    await tapTab(tester, 'الأذكار');
    expect(find.text('حصن المسلم'), findsWidgets, reason: 'لم تُفتح شاشة حصن المسلم');
    await tapText(tester, 'أذكار الصباح والمساء');
    expect(find.textContaining('مرة'), findsWidgets, reason: 'لم تُفتح بطاقات الذكر');
    await back(tester);

    await tapTab(tester, 'المصحف');
    await settle(tester, 1200);
    expect(find.textContaining('من 604'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(320, 0), 1400);
    await settle(tester, 1500);
    expect(AppState.instance.lastQuranPage, greaterThan(1), reason: 'لم تُحفظ آخر صفحة');
    expect(find.textContaining('2 من 604'), findsOneWidget, reason: 'مؤشر الصفحة لم يتقدم');
  });

  testWidgets('رحلة ٣: الإعدادات والمساعدة والأذونات',
      timeout: const Timeout(Duration(minutes: 3)), (tester) async {
    await openApp(tester);

    await tapTab(tester, 'المزيد');
    expect(find.text('طريقة الحساب'), findsOneWidget);
    await tapText(tester, 'داكن');
    expect(AppState.instance.themeMode, ThemeMode.dark);
    await tapText(tester, 'فاتح');
    expect(AppState.instance.themeMode, ThemeMode.light);
    await tapText(tester, 'الهيئة المصرية');
    expect(AppState.instance.method, 'الهيئة المصرية');
    await tapText(tester, 'أم القرى');

    await tapText(tester, 'حل المشاكل');
    expect(find.text('أصلح الآن'), findsOneWidget);
    await tapText(tester, 'معاينة شاشة الأذان');
    expect(find.text('صلِّ الآن'), findsOneWidget);
    await back(tester);
    await back(tester);

    await tapText(tester, 'الأذونات');
    expect(find.text('افتح إعدادات التطبيق'), findsOneWidget, reason: 'صفحة الأذونات لم تُفتح');
    expect(find.text('أعد الفحص'), findsOneWidget);
    await back(tester);

    // بعد تقسيم الاختبارات يبدأ هذا الملف تطبيقًا جديدًا، فالقيمة الافتراضية هي المتوقعة هنا.
    expect(AppState.instance.tasbihTarget, 33, reason: 'هدف السبحة الافتراضي غير صحيح');
  });
}
