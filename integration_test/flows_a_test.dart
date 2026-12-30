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
import 'package:muin/services/adhkar_store.dart';

/// يمشي على التطبيق كما يمشي المستخدم: كل زر يُضغط، وكل شاشة تُفتح وتُغلق.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(WidgetTester tester, [int ms = 600]) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(Duration(milliseconds: ms ~/ 8));
    }
    await tester.runAsync(
      () => Future<void>.delayed(Duration(milliseconds: ms)),
    );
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
    final finder = find.descendant(
      of: find.byType(MuinTabBar),
      matching: find.text(label),
    );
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

  testWidgets(
    'أول تشغيل: ثلاث خطوات ثم الرئيسية',
    timeout: const Timeout(Duration(minutes: 3)),
    (tester) async {
      await tester.pumpWidget(const MuinApp());
      await settle(tester, 900);
      if (find.text('الصلاة القادمة').evaluate().isNotEmpty) {
        AppState.instance.resetOnboarding();
        await settle(tester, 600);
      }
      expect(
        find.text('اختر لغتك'),
        findsOneWidget,
        reason: 'لم تظهر خطوة اللغة',
      );
      await tapText(tester, 'متابعة');
      expect(find.text('نحتاج موقعك لمواقيت الصلاة والقبلة'), findsOneWidget);
      await tapText(tester, 'تخطّي');
      expect(find.text('نُذكّرك بالأذان في وقته'), findsOneWidget);
      await tapText(tester, 'ليس الآن');
      await settle(tester, 900);
      expect(
        find.text('الصلاة القادمة'),
        findsOneWidget,
        reason: 'لم تظهر الرئيسية بعد التعريف',
      );
      expect(AppState.instance.onboarded, isTrue);
    },
  );

  testWidgets(
    'الإعدادات تسري فوراً بلا إعادة تشغيل',
    timeout: const Timeout(Duration(minutes: 3)),
    (tester) async {
      AppState.instance.setOnboarded();
      await tester.pumpWidget(const MuinApp());
      await settle(tester, 600);
      AppState.instance.setTheme(ThemeMode.dark);
      await settle(tester, 300);
      var app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(
        app.themeMode,
        ThemeMode.dark,
        reason: 'الوضع الداكن لا يسري فوراً',
      );
      AppState.instance.setIqama('الفجر', 20);
      expect(AppState.instance.iqama['الفجر'], 20);
      AppState.instance.setWirdTarget(6);
      await settle(tester, 300);
      expect(AppState.instance.wirdTarget, 6);
      AppState.instance.setTheme(ThemeMode.light);
      await settle(tester, 300);
      app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.light);
    },
  );

  testWidgets(
    'الأذان يُجدول فعلاً على الجهاز',
    timeout: const Timeout(Duration(minutes: 3)),
    (tester) async {
      await AdhanScheduler.instance.init();
      await AdhanScheduler.instance.rescheduleAll();
      final pending = await AdhanScheduler.instance.pendingCount();
      expect(
        pending,
        greaterThanOrEqualTo(5),
        reason: 'لم تُجدول أذونات الصلوات على الجهاز',
      );
    },
  );

  testWidgets(
    'مواقيت الصلاة منطقية لصنعاء',
    timeout: const Timeout(Duration(minutes: 3)),
    (tester) async {
      final t = PrayerTimes.compute(
        date: DateTime(2026, 12, 28),
        lat: 15.3694,
        lng: 44.191,
      );
      expect(t.fajr.isBefore(t.sunrise), isTrue);
      expect(t.sunrise.isBefore(t.dhuhr), isTrue);
      expect(t.dhuhr.isBefore(t.asr), isTrue);
      expect(t.asr.isBefore(t.maghrib), isTrue);
      expect(t.maghrib.isBefore(t.isha), isTrue);
      // المغرب في صنعاء شتاءً 17:00-18:30 بتوقيت صنعاء = 14:00-15:30 UTC
      expect(t.maghrib.toUtc().hour, inInclusiveRange(14, 15));
      // الظهر 12:00-12:30 بتوقيت صنعاء = 09:00-09:30 UTC
      expect(t.dhuhr.toUtc().hour, 9);
      final span = t.isha.difference(t.fajr).inHours;
      expect(span, inInclusiveRange(10, 16));
    },
  );

  testWidgets('أقرب مدينة', timeout: const Timeout(Duration(minutes: 3)), (
    tester,
  ) async {
    expect(CityTable.nearest(15.37, 44.19), 'صنعاء');
    expect(CityTable.nearest(21.42, 39.83), 'مكة المكرمة');
    expect(CityTable.nearest(51.5, -0.12), 'لندن');
  });

  Future<void> openApp(WidgetTester tester) async {
    AppState.instance.setOnboarded();
    await tester.pumpWidget(const MuinApp());
    await settle(tester, 900);
    expect(
      find.text('الصلاة القادمة'),
      findsOneWidget,
      reason: 'لم تظهر الرئيسية',
    );
  }

  testWidgets(
    'رحلة ١: الرئيسية والسبحة والقبلة واللوحة والتنبيهات',
    timeout: const Timeout(Duration(minutes: 3)),
    (tester) async {
      await openApp(tester);

      await tapText(tester, 'السبحة');
      expect(find.text('اضغط للتسبيح'), findsOneWidget);
      final before = AppState.instance.tasbihCount;
      // الشاشة أطول من الشاشة الواحدة: نمرّر إلى زر التسبيح كما يفعل المستخدم.
      await tester.ensureVisible(find.text('اضغط للتسبيح'));
      await settle(tester, 250);
      await tester.tap(find.text('اضغط للتسبيح'), warnIfMissed: false);
      await tester.tap(find.text('اضغط للتسبيح'), warnIfMissed: false);
      await settle(tester);
      expect(
        AppState.instance.tasbihCount,
        before + 2,
        reason: 'عدّاد السبحة لا يزيد',
      );
      // أزرار الهدف (33/99/100) في تبويب العداد (تبويبات شاشة السبحة، لا الشريط السفلي).
      await tapText(tester, 'العداد');
      await settle(tester, 300);
      await tapText(tester, '99');
      expect(AppState.instance.tasbihTarget, 99);
      await back(tester);

      await tapTab(tester, 'القبلة');
      expect(find.text('زاوية القبلة'), findsWidgets);
      await tapTab(tester, 'الرئيسية');

      await tapText(tester, 'تلاوات الحرمين');
      expect(find.text('الصوت غير متاح في هذه النسخة'), findsOneWidget);
      await back(tester);

      await tester.tap(find.byKey(const Key('next-prayer-name')));
      await settle(tester);
      expect(find.text('مسجد الحي'), findsOneWidget);
      await back(tester);

      await scrollTop(tester);
      await tester.tap(find.byIcon(Icons.notifications_none_rounded).first);
      await settle(tester);
      expect(find.text('التنبيهات'), findsOneWidget);
      await back(tester);
    },
  );

  /// يفتح تبويب العداد في السبحة من الرئيسية.
  Future<void> openCounter(WidgetTester tester) async {
    await openApp(tester);
    await tapText(tester, 'السبحة');
    await tapText(tester, 'العداد');
    await settle(tester, 300);
  }

  Future<void> openAdhkar(WidgetTester tester) async {
    await openApp(tester);
    await tapText(tester, 'السبحة');
    await tapText(tester, 'الأذكار');
    await settle(tester, 800);
  }

  testWidgets(
    'زر ٣٣ يضبط الهدف',
    timeout: const Timeout(Duration(minutes: 2)),
    (tester) async {
      await openCounter(tester);
      await tapText(tester, '33');
      expect(AppState.instance.tasbihTarget, 33, reason: 'زر ٣٣ لا يضبط الهدف');
    },
  );

  testWidgets(
    'زر ١٠٠ يضبط الهدف',
    timeout: const Timeout(Duration(minutes: 2)),
    (tester) async {
      await openCounter(tester);
      await tapText(tester, '100');
      expect(
        AppState.instance.tasbihTarget,
        100,
        reason: 'زر ١٠٠ لا يضبط الهدف',
      );
    },
  );

  testWidgets(
    'زر إعادة يصفّر العداد',
    timeout: const Timeout(Duration(minutes: 2)),
    (tester) async {
      await openCounter(tester);
      await tester.ensureVisible(find.text('اضغط للتسبيح'));
      await settle(tester, 250);
      await tester.tap(find.text('اضغط للتسبيح'), warnIfMissed: false);
      await settle(tester);
      expect(
        AppState.instance.tasbihCount,
        greaterThan(0),
        reason: 'العداد لا يزيد',
      );
      await tapText(tester, 'إعادة');
      expect(
        AppState.instance.tasbihCount,
        0,
        reason: 'زر إعادة لا يصفّر العداد',
      );
    },
  );

  testWidgets('فضل الذكر يُفتح', timeout: const Timeout(Duration(minutes: 2)), (
    tester,
  ) async {
    await openCounter(tester);
    expect(
      find.byIcon(Icons.keyboard_arrow_down_rounded),
      findsWidgets,
      reason: 'فضل الذكر مطويّ في البداية',
    );
    await tapText(tester, 'فضل الذكر');
    await settle(tester, 400);
    expect(
      find.byIcon(Icons.keyboard_arrow_down_rounded),
      findsNothing,
      reason: 'فضل الذكر لم يُفتح',
    );
  });

  testWidgets(
    'تغيير الذكر يبدّل ويصفّر',
    timeout: const Timeout(Duration(minutes: 2)),
    (tester) async {
      await openCounter(tester);
      await tester.ensureVisible(find.text('اضغط للتسبيح'));
      await settle(tester, 200);
      await tester.tap(find.text('اضغط للتسبيح'), warnIfMissed: false);
      await settle(tester);
      await tapText(tester, 'تغيير الذكر');
      await settle(tester, 400);
      expect(
        AppState.instance.tasbihCount,
        0,
        reason: 'تغيير الذكر لا يصفّر العداد',
      );
      expect(AppState.instance.tasbihTarget, greaterThan(0));
      expect(find.text('تغيير الذكر'), findsWidgets);
    },
  );

  testWidgets(
    'شاشة الأذكار تُفتح والبحث يعمل',
    timeout: const Timeout(Duration(minutes: 2)),
    (tester) async {
      await openAdhkar(tester);
      expect(
        find.byType(TextField),
        findsWidgets,
        reason: 'لم تُفتح شاشة الأذكار',
      );
      await tester.enterText(find.byType(TextField).first, 'الله');
      await settle(tester, 600);
      expect(find.byType(TextField), findsWidgets);
      await tester.enterText(find.byType(TextField).first, '');
      await settle(tester, 600);
    },
  );

  testWidgets(
    'باب في الأذكار يُفتح وضغط الذكر يُحتسب',
    timeout: const Timeout(Duration(minutes: 2)),
    (tester) async {
      await openAdhkar(tester);
      final store = AdhkarStore.instance;
      final group = store.groups.firstWhere(
        (g) => store.sectionsOf(g).isNotEmpty,
      );
      final section = store.sectionsOf(group).first;
      final doneBefore = store.doneOf(section);
      await tapText(tester, section.title);
      await settle(tester, 800);
      expect(
        find.byType(MuinCard),
        findsWidgets,
        reason: 'لم تُفتح شاشة الباب',
      );
      final tapsNeeded = section.items.first.count.clamp(1, 6);
      for (var i = 0; i < tapsNeeded; i++) {
        await tester.tap(find.byType(MuinCard).first, warnIfMissed: false);
        await settle(tester, 200);
      }
      expect(
        store.doneOf(section),
        greaterThan(doneBefore),
        reason: 'ضغط الذكر لا يُحتسب',
      );
    },
  );
}
