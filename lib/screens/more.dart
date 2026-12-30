import 'package:flutter/material.dart';

import '../app_state.dart';
import '../prayer_times.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'permissions.dart';
import 'trouble.dart';
import 'battery_help.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Insets.screen, 10, Insets.screen, 16),
            children: [
              Text('المزيد',
                  style: TextStyle(fontFamily: 'Plex', fontSize: 23, fontWeight: FontWeight.w600, color: c.ink)),
              const SizedBox(height: 16),
              _section(c, 'المظهر'),
              const SizedBox(height: 8),
              MuinCard(
                padding: const EdgeInsets.all(6),
                child: Row(
                  children: [
                    for (final m in [(ThemeMode.system, 'النظام'), (ThemeMode.light, 'فاتح'), (ThemeMode.dark, 'داكن')])
                      Expanded(
                        child: GestureDetector(
                          onTap: () => s.setTheme(m.$1),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              color: s.themeMode == m.$1 ? c.tint : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: s.themeMode == m.$1 ? c.primary : Colors.transparent),
                            ),
                            child: Center(
                              child: Text(m.$2,
                                  style: TextStyle(
                                      fontFamily: 'Plex',
                                      fontSize: 14,
                                      fontWeight: s.themeMode == m.$1 ? FontWeight.w600 : FontWeight.w400,
                                      color: s.themeMode == m.$1 ? c.accent : c.ink2)),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _section(c, 'لون التطبيق'),
              const SizedBox(height: 8),
              MuinCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    for (final p in AppColors.presets) ...[
                      GestureDetector(
                        onTap: () => s.setAccent(p.$1),
                        child: Container(
                          width: 40,
                          height: 40,
                          margin: const EdgeInsets.only(left: 10),
                          decoration: BoxDecoration(
                            color: p.$3,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: s.accent == p.$1 ? c.ink : Colors.transparent,
                              width: 2.4,
                            ),
                          ),
                          child: s.accent == p.$1
                              ? const Icon(Icons.check, size: 18, color: Colors.white)
                              : null,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _section(c, 'اللغة'),
              const SizedBox(height: 8),
              MuinCard(
                padding: const EdgeInsets.all(6),
                child: Wrap(
                  children: [
                    for (final l in kLanguages)
                      GestureDetector(
                        onTap: () {
                          if (!l.ready) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text(S.t('language_soon'), textDirection: S.direction),
                            ));
                            return;
                          }
                          s.setLanguage(l.code);
                        },
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                          decoration: BoxDecoration(
                            color: s.language == l.code ? c.tint : Colors.transparent,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: s.language == l.code ? c.primary : c.line),
                          ),
                          child: Text(l.native,
                              style: TextStyle(
                                  fontFamily: 'Plex',
                                  fontSize: 13.5,
                                  fontWeight: s.language == l.code ? FontWeight.w600 : FontWeight.w400,
                                  color: s.language == l.code ? c.accent : c.ink2)),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _section(c, 'طريقة الحساب'),
              const SizedBox(height: 8),
              MuinCard(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  children: [
                    for (final m in PrayerTimes.methods.keys)
                      InkWell(
                        onTap: () => s.setMethod(m),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          child: Row(
                            children: [
                              Icon(s.method == m ? Icons.radio_button_checked : Icons.radio_button_off,
                                  size: 20, color: s.method == m ? c.primary : c.ink2),
                              const Spacer(),
                              Text(m, style: TextStyle(fontFamily: 'Plex', fontSize: 14.5, color: c.ink)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _section(c, 'إعدادات الإقامة'),
              const SizedBox(height: 8),
              MuinCard(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  children: [
                    for (final p in s.iqama.keys)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            _stepButton(c, Icons.remove, () => s.setIqama(p, (s.iqama[p]! - 1).clamp(0, 60).toInt())),
                            SizedBox(
                              width: 56,
                              child: Center(
                                child: Text('${s.iqama[p]} د',
                                    style: TextStyle(fontFamily: 'Plex', fontSize: 15, color: c.ink)),
                              ),
                            ),
                            _stepButton(c, Icons.add, () => s.setIqama(p, (s.iqama[p]! + 1).clamp(0, 60).toInt())),
                            const Spacer(),
                            Text(p, style: TextStyle(fontFamily: 'Plex', fontSize: 15, color: c.ink)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _section(c, 'ورد اليوم'),
              const SizedBox(height: 8),
              MuinCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    _stepButton(c, Icons.remove,
                        () => s.setWirdTarget((s.wirdTarget - 1).clamp(1, 60).toInt())),
                    SizedBox(
                      width: 70,
                      child: Center(
                        child: Text('${s.wirdTarget} صفحة',
                            style: TextStyle(fontFamily: 'Plex', fontSize: 14, color: c.ink)),
                      ),
                    ),
                    _stepButton(c, Icons.add,
                        () => s.setWirdTarget((s.wirdTarget + 1).clamp(1, 60).toInt())),
                    const Spacer(),
                    Text('تقدم اليوم: ${s.wirdPages.length}',
                        style: TextStyle(fontFamily: 'Plex', fontSize: 13, color: c.ink2)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _section(c, 'المساعدة'),
              const SizedBox(height: 8),
              _link(c, Icons.build_outlined, 'حل المشاكل', 'إذا لم يعمل الأذان', () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TroubleScreen()));
              }),
              const SizedBox(height: 10),
              _link(c, Icons.battery_alert_outlined, 'بطارية الجهاز', 'تشغيل مستمر بلا انقطاع', () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BatteryHelpScreen()));
              }),
              const SizedBox(height: 10),
              _link(c, Icons.verified_user_outlined, 'الأذونات', 'ما نطلبه ولماذا', () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PermissionsScreen()));
              }),
              const SizedBox(height: 10),
              _link(c, Icons.restart_alt, 'إعادة التعريف', 'شاشات البداية من جديد', () {
                s.resetOnboarding();
              }),
              const SizedBox(height: 16),
              _section(c, 'عن التطبيق'),
              const SizedBox(height: 8),
              MuinCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('مُعين · الإصدار 0.1.0 (نسخة تجريبية)',
                        style: TextStyle(fontFamily: 'Plex', fontSize: 14, color: c.ink)),
                    const SizedBox(height: 6),
                    Text('مواقيت الصلاة تُحسب داخل الجوال. لا حساب، ولا إعلانات، ولا إرسال لموقعك.',
                        style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, height: 1.7, color: c.ink2)),
                    const SizedBox(height: 8),
                    Text('صفحات المصحف: مجمع الملك فهد لطباعة المصحف الشريف (بانتظار إذن مكتوب للنشر).',
                        style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, height: 1.7, color: c.ink2)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _section(AppColors c, String title) => Text(title,
      style: TextStyle(fontFamily: 'Plex', fontSize: 13.5, fontWeight: FontWeight.w600, color: c.ink2));

  Widget _stepButton(AppColors c, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: c.tint,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 17, color: c.accent),
      ),
    );
  }

  Widget _link(AppColors c, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: MuinCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: c.tint, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, size: 21, color: c.accent),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontFamily: 'Plex', fontSize: 15.5, fontWeight: FontWeight.w600, color: c.ink)),
                const SizedBox(height: 3),
                Text(subtitle, style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, color: c.ink2)),
              ],
            ),
            const Spacer(),
            Icon(Icons.chevron_left, size: 20, color: c.ink2),
          ],
        ),
      ),
    );
  }
}
