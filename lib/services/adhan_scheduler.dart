import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../app_state.dart';
import '../prayer_times.dart';

/// جدولة الأذان محليًا: منبه دقيق لكل صلاة، بلا إنترنت ولا خادم.
/// الإعادة بعد التشغيل وإعادة الضبط تتولاها ScheduledNotificationBootReceiver
/// في إضافة flutter_local_notifications.
class AdhanScheduler {
  AdhanScheduler._();
  static final AdhanScheduler instance = AdhanScheduler._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  void Function(String? prayer)? _onTap;

  static const _channelId = 'adhan_channel';

  Future<void> init({void Function(String? prayer)? onTap}) async {
    if (onTap != null) _onTap = onTap;
    if (_ready) return;
    tzdata.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      settings: const InitializationSettings(android: android),
      onDidReceiveNotificationResponse: (response) => _onTap?.call(response.payload),
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
    final impl = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await impl?.createNotificationChannel(const AndroidNotificationChannel(
      _channelId,
      'الأذان',
      description: 'تنبيه وقت الصلاة',
      importance: Importance.max,
      playSound: true,
    ));
    _ready = true;
  }

  /// عدد التنبيهات المجدولة فعلاً على الجهاز (للاختبار ولشاشة حل المشاكل).
  Future<int> pendingCount() async {
    await init();
    final pending = await _plugin.pendingNotificationRequests();
    return pending.length;
  }

  Future<bool> requestPermissions() async {
    await init();
    final impl = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final notifications = await impl?.requestNotificationsPermission() ?? false;
    await impl?.requestExactAlarmsPermission();
    return notifications;
  }

  NotificationDetails _details(String prayer) => NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'الأذان',
          channelDescription: 'تنبيه وقت الصلاة',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          category: AndroidNotificationCategory.alarm,
          styleInformation: BigTextStyleInformation('حان الآن وقت صلاة $prayer'),
          actions: const [AndroidNotificationAction('stop_adhan', 'إيقاف الأذان')],
        ),
      );

  /// يجدول أذان اليوم وغدٍ لكل صلاة. يُستدعى عند فتح التطبيق وبعد كل تغيير.
  Future<void> rescheduleAll({void Function(String? prayer)? onTap}) async {
    if (onTap != null) _onTap = onTap;
    await init();
    final s = AppState.instance;
    final now = DateTime.now();
    var id = 100;
    for (var day = 0; day < 2; day++) {
      final date = now.add(Duration(days: day));
      final times = PrayerTimes.compute(date: date, lat: s.lat, lng: s.lng, method: s.method);
      final list = <(String, DateTime)>[
        ('الفجر', times.fajr),
        ('الظهر', times.dhuhr),
        ('العصر', times.asr),
        ('المغرب', times.maghrib),
        ('العشاء', times.isha),
      ];
      for (final p in list) {
        if (!p.$2.isAfter(now)) continue;
        await _plugin.zonedSchedule(
          id: id++,
          title: 'الأذان',
          body: 'حان الآن وقت صلاة ${p.$1}',
          scheduledDate: tz.TZDateTime.from(p.$2, tz.local),
          notificationDetails: _details(p.$1),
          payload: p.$1,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      }
    }
  }

  /// تجربة الأذان بعد دقيقة من صفحة «حل المشاكل».
  Future<void> testInOneMinute() async {
    await init();
    final when = DateTime.now().add(const Duration(minutes: 1));
    await _plugin.zonedSchedule(
      id: 9001,
      title: 'الأذان (تجربة)',
      body: 'ستسمع الأذان بعد دقيقة من الآن',
      scheduledDate: tz.TZDateTime.from(when, tz.local),
      notificationDetails: _details('التجربة'),
      payload: 'التجربة',
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}


@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  // التطبيق في الخلفية: عند فتحه يظهر موعد الصلاة الحالي.
}
