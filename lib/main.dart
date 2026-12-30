import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import 'app_state.dart';
import 'l10n.dart';
import 'screens/adhan.dart';
import 'screens/error_screen.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding.dart';
import 'services/adhan_scheduler.dart';
import 'services/cities.dart';
import 'theme.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar');
  await initializeDateFormatting('en');
  await AppState.instance.load();

  // الأذان: نهيّئ الجدولة ونعيد ضبط المواعيد عند كل فتح للتطبيق.
  try {
    await AdhanScheduler.instance.init(onTap: _openAdhan);
    await AdhanScheduler.instance.rescheduleAll(onTap: _openAdhan);
  } catch (_) {
    // فشل الجدولة لا يمنع فتح التطبيق؛ يُشرح في «حل المشاكل».
  }

  await _refreshPermissions();

  final city = CityTable.nearest(AppState.instance.lat, AppState.instance.lng);
  if (city != null && city != AppState.instance.city) {
    AppState.instance.setCity(city);
  }

  ErrorWidget.builder = (details) => const Material(child: ErrorScreen());
  runApp(const MuinApp());
}

/// يحدّث المدينة والإحداثيات من موقع الجهاز عند كل فتح، فلا تبقى مدينة ثابتة.
Future<void> _refreshLocation() async {
  try {
    if (!await Permission.location.isGranted) return;
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
    );
    final state = AppState.instance;
    final moved = (pos.latitude - state.lat).abs() + (pos.longitude - state.lng).abs();
    final city = CityTable.nearest(pos.latitude, pos.longitude);
    if (moved > 0.15 || (city != null && city != state.city)) {
      state.setLocation(pos.latitude, pos.longitude, newCity: city);
    }
  } catch (_) {
    // بلا موقع نُبقي آخر موقع محفوظ.
  }
}

Future<void> _refreshPermissions() async {
  final n = await Permission.notification.status;
  final e = await Permission.scheduleExactAlarm.status;
  AppState.instance.notificationsGranted = n.isGranted;
  AppState.instance.exactAlarmGranted = e.isGranted;
}

void _openAdhan(String? prayer) {
  final nav = navigatorKey.currentState;
  if (nav == null) return;
  nav.push(MaterialPageRoute(builder: (_) => AdhanScreen(prayer: prayer ?? 'العصر')));
}

class MuinApp extends StatefulWidget {
  const MuinApp({super.key});

  @override
  State<MuinApp> createState() => _MuinAppState();
}

class _MuinAppState extends State<MuinApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // الملحق: نعيد فحص الأذونات وجدولة الأذان في كل فتح.
      _refreshPermissions();
      _refreshLocation();
      AdhanScheduler.instance.rescheduleAll(onTap: _openAdhan).catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        S.lang = S.langFromCode(state.language);
        return MaterialApp(
          title: 'مُعين',
          debugShowCheckedModeBanner: false,
          navigatorKey: navigatorKey,
          locale: S.locale,
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.build(AppColors.of(state.accent, false)),
          darkTheme: AppTheme.build(AppColors.of(state.accent, true)),
          themeMode: state.themeMode,
          builder: (ctx, child) => Directionality(
            textDirection: S.direction,
            child: child ?? const SizedBox.shrink(),
          ),
          home: state.onboarded ? const HomeShell() : const OnboardingScreen(),
        );
      },
    );
  }
}
