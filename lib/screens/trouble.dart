import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/adhan_scheduler.dart';
import 'adhan.dart';
import '../theme.dart';
import '../widgets.dart';

/// «حل المشاكل»: فحص سريع، إصلاح بزر واحد، تجربة الأذان، وإرسال المشكلة.
class TroubleScreen extends StatefulWidget {
  const TroubleScreen({super.key});

  @override
  State<TroubleScreen> createState() => _TroubleScreenState();
}

class _TroubleScreenState extends State<TroubleScreen> {
  bool? notifications;
  bool? exact;
  bool? battery;
  bool? location;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final n = await Permission.notification.status;
    final e = await Permission.scheduleExactAlarm.status;
    final b = await Permission.ignoreBatteryOptimizations.status;
    final l = await Permission.location.status;
    if (!mounted) return;
    setState(() {
      notifications = n.isGranted;
      exact = e.isGranted;
      battery = b.isGranted;
      location = l.isGranted;
    });
  }

  Future<void> _fixAll() async {
    setState(() => busy = true);
    await Permission.notification.request();
    await Permission.scheduleExactAlarm.request();
    await Permission.ignoreBatteryOptimizations.request();
    await Permission.location.request();
    await AdhanScheduler.instance.rescheduleAll();
    await _check();
    if (!mounted) return;
    setState(() => busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم الفحص والإصلاح. جرّب الأذان الآن.', textDirection: TextDirection.rtl)),
    );
  }

  Future<void> _testAdhan() async {
    await AdhanScheduler.instance.testInOneMinute();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('سيصل الأذان بعد دقيقة. أغلق التطبيق وانتظر.', textDirection: TextDirection.rtl)),
    );
  }

  Future<void> _sendReport() async {
    final report = [
      'تقرير مشكلة — مُعين',
      'النظام: ${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
      'إصدار التطبيق: 0.1.0 (تجريبي)',
      'إشعارات: ${notifications == true ? "مفعّلة" : "مقفلة"}',
      'منبه دقيق: ${exact == true ? "مفعّل" : "مقفل"}',
      'تحسين البطارية: ${battery == true ? "مستثنى" : "مقيّد"}',
      'الموقع: ${location == true ? "مسموح" : "مرفوض"}',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: report));
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final c = colorsOf(ctx);
        return AlertDialog(
          backgroundColor: c.card,
          title: Text('أرسل المشكلة',
              style: TextStyle(fontFamily: 'Plex', fontSize: 17, fontWeight: FontWeight.w600, color: c.ink)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('نُسخ هذا التقرير. لن نرسل شيئًا بدون علمك، ولا يحتوي موقعك ولا اسمك.',
                    style: TextStyle(fontFamily: 'Plex', fontSize: 13, height: 1.7, color: c.ink2)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(12)),
                  child: Text(report,
                      style: TextStyle(fontFamily: 'Plex', fontSize: 12, height: 1.8, color: c.ink)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('إغلاق', style: TextStyle(fontFamily: 'Plex', color: c.ink2)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        leading: IconButton(
          icon: Icon(Icons.arrow_forward, color: c.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('حل المشاكل',
            style: TextStyle(fontFamily: 'Plex', fontSize: 19, fontWeight: FontWeight.w600, color: c.ink)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Insets.screen, 4, Insets.screen, 20),
        children: [
          Text('إذا لم يصل الأذان في وقته، فهذه الأسباب الأكثر شيوعًا:',
              style: TextStyle(fontFamily: 'Plex', fontSize: 14, color: c.ink2, height: 1.8)),
          const SizedBox(height: 14),
          _row(c, 'إشعارات التطبيق', notifications, 'مطلوبة ليظهر الأذان'),
          _row(c, 'المنبه الدقيق', exact, 'بدونه قد يتأخر الأذان دقائق'),
          _row(c, 'تحسين البطارية', battery, 'قد يوقف النظام التطبيق'),
          _row(c, 'إذن الموقع', location, 'لحساب مواقيت مدينتك'),
          const SizedBox(height: 18),
          PrimaryButton(busy ? '...' : 'أصلح الآن', onPressed: busy ? null : _fixAll),
          const SizedBox(height: 10),
          GhostButton('جرّب الأذان بعد دقيقة', icon: Icons.play_circle_outline, onPressed: _testAdhan),
          const SizedBox(height: 10),
          GhostButton('أرسل المشكلة', icon: Icons.send_outlined, onPressed: _sendReport),
          const SizedBox(height: 10),
          GhostButton('معاينة شاشة الأذان', icon: Icons.mosque_outlined, onPressed: () {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdhanScreen()));
          }),
          const SizedBox(height: 18),
          MuinCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: c.ink2),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('لا نرسل أي شيء تلقائيًا. تقرير المشكلة يُنسخ لك لترسله أنت.',
                      style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, height: 1.7, color: c.ink2)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(AppColors c, String title, bool? ok, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MuinCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontFamily: 'Plex', fontSize: 15, fontWeight: FontWeight.w600, color: c.ink)),
                const SizedBox(height: 2),
                Text(hint, style: TextStyle(fontFamily: 'Plex', fontSize: 12, color: c.ink2)),
              ],
            ),
            const Spacer(),
            Icon(
              ok == null ? Icons.hourglass_empty : (ok ? Icons.check_circle : Icons.error_outline),
              size: 20,
              color: ok == null ? c.ink2 : (ok ? c.primary : const Color(0xFFB3261E)),
            ),
          ],
        ),
      ),
    );
  }
}
