import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '../app_state.dart';
import '../services/cities.dart';
import '../theme.dart';
import '../widgets.dart';

/// أول تشغيل: اللغة، ثم الموقع، ثم الأذان — خطوات قصيرة، وكل خطوة
/// تشرح سببها بجملة واحدة، ويمكن تجاوزها.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int step = 0;
  bool busy = false;

  static const _steps = ['اللغة', 'الموقع', 'الأذان'];

  Future<void> _requestLocation() async {
    setState(() => busy = true);
    try {
      var permission = await Permission.location.request();
      if (permission.isGranted) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
        );
        final city = CityTable.nearest(pos.latitude, pos.longitude);
        AppState.instance.setLocation(pos.latitude, pos.longitude, newCity: city);
      }
    } catch (_) {
      // نكمل بمدينة افتراضية، والتطبيق يشرح ذلك في الإعدادات.
    }
    if (!mounted) return;
    setState(() => busy = false);
  }

  Future<void> _requestNotifications() async {
    setState(() => busy = true);
    try {
      final status = await Permission.notification.request();
      AppState.instance.notificationsGranted = status.isGranted;
      final exact = await Permission.scheduleExactAlarm.request();
      AppState.instance.exactAlarmGranted = exact.isGranted;
    } catch (_) {
      // الرفض لا يوقف التطبيق.
    }
    if (!mounted) return;
    setState(() => busy = false);
  }

  Future<void> _next() async {
    if (step == 0) {
      setState(() => step = 1);
      return;
    }
    if (step == 1) {
      await _requestLocation();
      if (!mounted) return;
      setState(() => step = 2);
      return;
    }
    await _requestNotifications();
    if (!mounted) return;
    AppState.instance.setOnboarded();
  }

  void _skip() {
    if (step < 2) {
      setState(() => step += 1);
    } else {
      AppState.instance.setOnboarded();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            _hero(c),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(Insets.screen, 18, Insets.screen, 12),
                child: switch (step) {
                  0 => _languageStep(c),
                  1 => _locationStep(c),
                  _ => _adhanStep(c),
                },
              ),
            ),
            _footer(c),
          ],
        ),
      ),
    );
  }

  Widget _hero(AppColors c) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 34),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F8B8D), Color(0xFF0A5C5E)],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE4CC94), width: 1.6),
            ),
            child: Center(
              child: SizedBox(
                width: 38,
                height: 38,
                child: CustomPaint(
                  painter: StarPainter(color: Colors.transparent, stroke: const Color(0xFFE4CC94), strokeWidth: 2),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('أهلاً بك في مُعين',
              style: TextStyle(fontFamily: 'Plex', fontSize: 25, fontWeight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 6),
          Text('رفيقك في الصلاة والذكر والقرآن',
              style: TextStyle(fontFamily: 'Plex', fontSize: 14, color: Colors.white.withValues(alpha: 0.85))),
        ],
      ),
    );
  }

  Widget _languageStep(AppColors c) {
    final langs = [
      ('العربية', true, false),
      ('English', false, true),
      ('Français', false, true),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('اختر لغتك', style: TextStyle(fontFamily: 'Plex', fontSize: 19, fontWeight: FontWeight.w600, color: c.ink)),
        const SizedBox(height: 14),
        for (final l in langs)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: l.$3
                  ? () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${l.$1} تُضاف في مرحلة قادمة',
                              textDirection: TextDirection.rtl),
                        ),
                      )
                  : null,
              child: MuinCard(
                color: l.$2 ? c.tint : c.card,
                border: l.$2 ? c.primary : c.line,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Text(l.$1,
                        style: TextStyle(
                            fontFamily: 'Plex', fontSize: 17, color: l.$3 ? c.ink2 : c.ink)),
                    const Spacer(),
                    if (l.$3)
                      Text('قريبًا',
                          style: TextStyle(fontFamily: 'Plex', fontSize: 12, color: c.ink2))
                    else
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: c.primary,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: c.primary, width: 1.5),
                        ),
                        child: Icon(Icons.check, size: 17, color: c.onFilled),
                      ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text('لغات أخرى · 10 لغات', style: TextStyle(fontFamily: 'Plex', fontSize: 13, color: c.ink2)),
            const SizedBox(width: 4),
            Icon(Icons.chevron_left, size: 18, color: c.ink2),
          ],
        ),
      ],
    );
  }

  Widget _locationStep(AppColors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(color: c.tint, borderRadius: BorderRadius.circular(28)),
            child: Icon(Icons.place_outlined, size: 38, color: c.accent),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Text('نحتاج موقعك لمواقيت الصلاة والقبلة',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Plex', fontSize: 21, fontWeight: FontWeight.w600, color: c.ink, height: 1.4)),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text('يُستخدم موقعك لحساب أوقات الصلاة واتجاه القبلة فقط. لا يُرسل إلى أي جهة، ولا يعمل في الخلفية.',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Plex', fontSize: 14, color: c.ink2, height: 1.8)),
        ),
        const SizedBox(height: 20),
        for (final row in [
          (Icons.schedule, 'مواقيت دقيقة لمدينتك'),
          (Icons.explore_outlined, 'اتجاه القبلة الصحيح'),
          (Icons.shield_outlined, 'لا يعمل في الخلفية أبدًا'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: MuinCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: c.goldTint,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(row.$1, size: 19, color: c.gold),
                  ),
                  const SizedBox(width: 11),
                  Text(row.$2, style: TextStyle(fontFamily: 'Plex', fontSize: 14.5, color: c.ink)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _adhanStep(AppColors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(color: c.tint, borderRadius: BorderRadius.circular(28)),
            child: Icon(Icons.notifications_active_outlined, size: 38, color: c.accent),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Text('نُذكّرك بالأذان في وقته',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Plex', fontSize: 21, fontWeight: FontWeight.w600, color: c.ink, height: 1.4)),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text('نحتاج إذن الإشعارات والمنبه الدقيق ليصل الأذان في وقته، حتى لو كان الجوال صامتًا أو في وضع السكون.',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Plex', fontSize: 14, color: c.ink2, height: 1.8)),
        ),
        const SizedBox(height: 20),
        for (final row in [
          (Icons.notifications_none, 'إشعار الأذان في وقته'),
          (Icons.alarm, 'منبه دقيق لا يتأخر'),
          (Icons.tune, 'تختار المؤذن ومستوى الصوت'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: MuinCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: c.goldTint, borderRadius: BorderRadius.circular(11)),
                    child: Icon(row.$1, size: 19, color: c.gold),
                  ),
                  const SizedBox(width: 11),
                  Text(row.$2, style: TextStyle(fontFamily: 'Plex', fontSize: 14.5, color: c.ink)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _footer(AppColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.screen, 4, Insets.screen, 18),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _steps.length; i++) ...[
                if (i > 0)
                  Container(width: 18, height: 1, color: c.line, margin: const EdgeInsets.symmetric(horizontal: 6)),
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i <= step ? c.primary : c.line,
                    shape: BoxShape.circle,
                  ),
                  child: Text('${i + 1}',
                      style: TextStyle(
                          fontFamily: 'Plex',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: i <= step ? c.onFilled : c.ink2)),
                ),
                const SizedBox(width: 6),
                Text(_steps[i],
                    style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 13,
                        color: i == step ? c.ink : c.ink2,
                        fontWeight: i == step ? FontWeight.w600 : FontWeight.w400)),
                const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 14),
          PrimaryButton(busy ? '...' : (step == 0 ? 'متابعة' : (step == 1 ? 'السماح بالموقع' : 'السماح بالإشعارات')),
              onPressed: busy ? null : _next),
          if (step == 0) ...[
            const SizedBox(height: 10),
            Text('تقدر تغيّر اللغة والموقع والأذان في أي وقت من الإعدادات',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, color: c.ink2)),
          ] else ...[
            const SizedBox(height: 6),
            TextButton(
              onPressed: busy ? null : _skip,
              child: Text(step == 2 ? 'ليس الآن' : 'تخطّي',
                  style: TextStyle(fontFamily: 'Plex', fontSize: 13.5, color: c.ink2)),
            ),
          ],
        ],
      ),
    );
  }
}
