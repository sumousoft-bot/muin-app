import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:muin/app_state.dart';
import 'package:muin/screens/adhan.dart';
import 'package:muin/screens/adhkar.dart';
import 'package:muin/services/adhkar_store.dart';
import 'package:muin/screens/battery_help.dart';
import 'package:muin/screens/board.dart';
import 'package:muin/screens/error_screen.dart';
import 'package:muin/screens/home.dart';
import 'package:muin/screens/home_shell.dart';
import 'package:muin/screens/listening.dart';
import 'package:muin/screens/more.dart';
import 'package:muin/screens/onboarding.dart';
import 'package:muin/screens/qibla.dart';
import 'package:muin/screens/quran.dart';
import 'package:muin/screens/tasbih.dart';
import 'package:muin/screens/trouble.dart';
import 'package:muin/l10n.dart';
import 'package:muin/theme.dart';

/// يلتقط صورًا حقيقية من التطبيق على المحاكي، فاتح وداكن.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shoot(
    WidgetTester tester,
    String name,
    Widget screen, {
    bool dark = false,
    bool scaffold = false,
    bool settle = false,
    TextDirection dir = TextDirection.rtl,
    String accent = 'blue',
    bool counterTab = false,
  }) async {
    final palette = AppColors.of(accent, dark);
    final bg = palette.bg;
    Widget body = screen;
    if (scaffold) body = Scaffold(backgroundColor: bg, body: screen);
    body = Material(color: bg, child: body);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(palette),
        home: body,
        builder: (ctx, child) =>
            Directionality(textDirection: dir, child: child ?? const SizedBox()),
      ),
    );
    if (settle) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 700)));
    }
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    if (counterTab) {
      await tester.tap(find.text('العداد'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }
    await binding.takeScreenshot(name);
  }

  testWidgets('screens', (tester) async {
    await binding.convertFlutterSurfaceToImage();

    await shoot(tester, 'onboarding-light', const OnboardingScreen());
    await shoot(tester, 'onboarding-dark', const OnboardingScreen(), dark: true);

    await shoot(tester, 'home-light', const HomeScreen());
    await shoot(tester, 'home-dark', const HomeScreen(), dark: true);

    await shoot(tester, 'shell-light', const HomeShell(), settle: true);
    await shoot(tester, 'shell-dark', const HomeShell(), dark: true, settle: true);

    // الواجهة بالإنجليزية (اتجاه LTR) — إثبات أن النصوص والاتجاه يتبدلان.
    S.lang = Lang.en;
    await shoot(tester, 'home-en', const HomeScreen(), dir: TextDirection.ltr);
    await shoot(tester, 'home-teal', const HomeScreen(), accent: 'teal');
    await shoot(tester, 'home-purple-dark', const HomeScreen(), accent: 'purple', dark: true);
    S.lang = Lang.ar;

    await shoot(tester, 'adhkar-light', const AdhkarScreen(), scaffold: true);
    await shoot(tester, 'adhkar-dark', const AdhkarScreen(), dark: true, scaffold: true);

    await tester.runAsync(() => AdhkarStore.instance.load());
    final hisnSection = AdhkarStore.instance.sections.firstWhere(
      (s) => s.title.contains('الصباح'),
      orElse: () => AdhkarStore.instance.sections.first,
    );
    await shoot(tester, 'hisn-section-light', HisnSectionScreen(section: hisnSection), settle: true);

    await shoot(tester, 'tasbih-light', const TasbihScreen());
    await shoot(tester, 'tasbih-dark', const TasbihScreen(), dark: true);
    await shoot(tester, 'tasbih-counter-light', const TasbihScreen(), counterTab: true);
    await shoot(tester, 'tasbih-counter-dark', const TasbihScreen(), dark: true, counterTab: true);

    await shoot(tester, 'qibla-light', const QiblaScreen(), settle: true);
    await shoot(tester, 'qibla-dark', const QiblaScreen(), dark: true, settle: true);

    await shoot(tester, 'board-light', const BoardScreen());
    await shoot(tester, 'board-dark', const BoardScreen(), dark: true);

    await shoot(tester, 'adhan-light', const AdhanScreen());
    await shoot(tester, 'adhan-dark', const AdhanScreen(), dark: true);

    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 4)));
    await shoot(tester, 'quran-light', const QuranScreen(), scaffold: true, settle: true);
    await shoot(tester, 'quran-dark', const QuranScreen(), scaffold: true, dark: true, settle: true);

    // صفحة عادية (٣) للتحقق من عدم وجود مستطيلات أو دوائر سوداء
    AppState.instance.setLastQuranPage(3);
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 4)));
    await shoot(tester, 'quran-page3-dark', const QuranScreen(key: ValueKey('p3d')), scaffold: true, dark: true, settle: true);
    await shoot(tester, 'quran-page3-light', const QuranScreen(key: ValueKey('p3l')), scaffold: true, settle: true);

    await shoot(tester, 'more-light', const MoreScreen(), scaffold: true);
    await shoot(tester, 'more-dark', const MoreScreen(), dark: true, scaffold: true);

    await shoot(tester, 'trouble-light', const TroubleScreen(), settle: true);
    await shoot(tester, 'battery-light', const BatteryHelpScreen());
    await shoot(tester, 'listening-light', const ListeningScreen());
    await shoot(tester, 'error-light', const ErrorScreen());
  });
}
