import 'dart:async';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../services/cities.dart';
import '../hijri.dart';
import '../l10n.dart';
import '../prayer_times.dart';
import '../theme.dart';
import '../widgets.dart';
import '../widgets/home_header.dart';
import 'tasbih.dart';
import 'listening.dart';
import '../services/adhan_scheduler.dart';
import 'board.dart';
import 'trouble.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onOpenTab});

  /// ساعة قابلة للتثبيت في الاختبارات، حتى لا تتغيّر صورة الرئيسية مع الوقت.
  static DateTime Function() clock = DateTime.now;

  /// للتنقل بين أقسام الشريط السفلي من بطاقات الرئيسية.
  final ValueChanged<int>? onOpenTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _ticker;
  DateTime now = HomeScreen.clock();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => now = HomeScreen.clock());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  String _clock(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '$h:${_two(t.minute)}';
  }

  String _prayer(String ar) => switch (ar) {
        'الفجر' => S.t('fajr'),
        'الشروق' => S.t('sunrise'),
        'الظهر' => S.t('dhuhr'),
        'العصر' => S.t('asr'),
        'المغرب' => S.t('maghrib'),
        'العشاء' => S.t('isha'),
        _ => ar,
      };

  String _human(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    if (h == 1) return S.f('dur_1h_m', {'m': '$m'});
    if (h > 1) return S.f('dur_h_m', {'h': '$h', 'm': '$m'});
    return S.f('dur_m', {'m': '$m'});
  }

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final s = AppState.instance;
    final times = PrayerTimes.compute(
      date: now,
      lat: s.lat,
      lng: s.lng,
      method: s.method,
    );
    final next = times.next(now);
    final diff = next.$2.difference(now);
    final countdown = '${_two(diff.inHours)}:${_two(diff.inMinutes % 60)}:${_two(diff.inSeconds % 60)}';
    final hijri = HijriDate.fromDate(now);

    final rows = [
      ('الفجر', times.fajr),
      ('الشروق', times.sunrise),
      ('الظهر', times.dhuhr),
      ('العصر', times.asr),
      ('المغرب', times.maghrib),
      ('العشاء', times.isha),
    ];

    final iqamaMin = s.iqama[next.$1] ?? 0;
    final iqamaAt = next.$2.add(Duration(minutes: iqamaMin));

    // نافذة النهي الفعلية فقط: بعد الفجر حتى الشروق، وبعد العصر حتى المغرب.
    String? prohibitedFrom;
    String? prohibitedTo;
    if (now.isAfter(times.fajr) && now.isBefore(times.sunrise)) {
      prohibitedFrom = _clock(times.fajr);
      prohibitedTo = _clock(times.sunrise);
    } else if (now.isAfter(times.asr) && now.isBefore(times.maghrib)) {
      prohibitedFrom = _clock(times.asr);
      prohibitedTo = _clock(times.maghrib);
    }

    return Column(
      children: [
        HomeHeader(
          city: CityTable.label(s.city, S.isAr),
          hijri: '${hijri.day} ${hijri.monthNameIn(S.isAr)} ${hijri.year} ${S.t('ah')}',
          brand: S.t('app_name'),
          nextLabel: S.t('next_prayer'),
          nextName: _prayer(next.$1),
          countdown: countdown,
          remaining: S.f('remaining', {'t': _human(diff)}),
          iqama: S.f('iqama', {'t': '${_clock(iqamaAt)} ${S.t('pm')}'}),
          rows: [for (final r in rows) (_prayer(r.$1), _clock(r.$2))],
          activeIndex: rows.indexWhere((r) => r.$1 == next.$1),
          onBell: () => _notificationsSheet(context),
          onSettings: () => widget.onOpenTab?.call(4),
          onTapNext: () =>
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BoardScreen())),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Insets.screen, 12, Insets.screen, 16),
            children: [
              Row(
                children: [
                  Text(S.t('services'),
                      style: TextStyle(
                          fontFamily: 'Plex', fontSize: 15.5, fontWeight: FontWeight.w700, color: c.ink)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => widget.onOpenTab?.call(4),
                    child: Text(S.t('all'),
                        style: TextStyle(
                            fontFamily: 'Plex', fontSize: 12.5, fontWeight: FontWeight.w600, color: c.primary)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              MuinCard(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: LayoutBuilder(builder: (ctx, cons) {
                  final w = (cons.maxWidth - 8) / 4;
                  return Wrap(
                    children: [
                      _tile(c, w, MuinGlyph.beads, 'teal', 'svc_adhkar', () => widget.onOpenTab?.call(2)),
                      _tile(c, w, MuinGlyph.shieldCheck, 'green', 'svc_hisn', () => widget.onOpenTab?.call(2)),
                      _tile(c, w, MuinGlyph.book, 'purple', 'svc_mushaf', () => widget.onOpenTab?.call(1)),
                      _tile(c, w, MuinGlyph.compass, 'orange', 'svc_qibla', () => widget.onOpenTab?.call(3)),
                      _tile(c, w, MuinGlyph.mosque, 'sky', 'svc_times',
                          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BoardScreen()))),
                      _tile(c, w, MuinGlyph.target, 'pink', 'svc_tasbih',
                          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TasbihScreen()))),
                      _iconTile(c, w, Icons.calendar_month_outlined, 'purple', 'svc_hijri', () => _soon()),
                      _iconTile(c, w, Icons.auto_awesome_outlined, 'gold', 'svc_fawaid', () => _soon()),
                    ],
                  );
                }),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _wirdCard(c)),
                  const SizedBox(width: 10),
                  Expanded(child: _tasbihCard(c)),
                ],
              ),
              if (prohibitedFrom != null && prohibitedTo != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: c.isDark
                          ? [const Color(0xFF2A2318), const Color(0xFF211C14)]
                          : [const Color(0xFFFBF2DF), const Color(0xFFFDF8EC)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: c.isDark ? const Color(0xFF3A3021) : const Color(0xFFF0E3C6)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.wb_sunny_outlined, size: 22, color: c.gold),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(S.t('prohibited_now'),
                                style: TextStyle(
                                    fontFamily: 'Plex',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: c.isDark ? const Color(0xFFE0C489) : const Color(0xFF8A6A22))),
                            const SizedBox(height: 3),
                            Text(S.f('between_times', {'a': prohibitedFrom, 'b': prohibitedTo}),
                                style: TextStyle(
                                    fontFamily: 'Plex',
                                    fontSize: 11.5,
                                    height: 1.7,
                                    color: c.isDark ? const Color(0xFFC7AC72) : const Color(0xFFA2842F))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ListeningScreen())),
                child: MuinCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                            color: c.tileBg('gold'), borderRadius: BorderRadius.circular(14)),
                        child: Center(child: MuinIcon(MuinGlyph.mosque, size: 22, color: c.gold)),
                      ),
                      const SizedBox(width: 12),
                      Text('تلاوات الحرمين',
                          style: TextStyle(
                              fontFamily: 'Plex', fontSize: 15, fontWeight: FontWeight.w600, color: c.ink)),
                      const Spacer(),
                      Icon(Icons.chevron_left, size: 20, color: c.ink2),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _soon() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(S.t('soon'), textDirection: S.direction)),
    );
  }

  Widget _tile(AppColors c, double w, MuinGlyph glyph, String colorName, String labelKey, VoidCallback onTap) {
    return _tileShell(
      c,
      w,
      colorName,
      labelKey,
      Center(child: MuinIcon(glyph, size: 25, color: c.tileInk(colorName))),
      onTap,
    );
  }

  Widget _iconTile(AppColors c, double w, IconData icon, String colorName, String labelKey, VoidCallback onTap) {
    return _tileShell(
      c,
      w,
      colorName,
      labelKey,
      Icon(icon, size: 25, color: c.tileInk(colorName)),
      onTap,
    );
  }

  Widget _tileShell(
      AppColors c, double w, String colorName, String labelKey, Widget icon, VoidCallback onTap) {
    return SizedBox(
      width: w,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: c.tileBg(colorName),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: icon,
              ),
              const SizedBox(height: 7),
              Text(S.t(labelKey),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                      fontFamily: 'Plex',
                      fontSize: 11.5,
                      height: 1.3,
                      fontWeight: FontWeight.w500,
                      color: c.isDark ? c.ink2 : const Color(0xFF39485A))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _wirdCard(AppColors c) {
    final s = AppState.instance;
    final done = s.wirdPages.length;
    final value = (done / s.wirdTarget).clamp(0.0, 1.0);
    return GestureDetector(
      onTap: () => widget.onOpenTab?.call(1),
      child: MuinCard(
        padding: const EdgeInsets.all(13),
        radius: 18,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.t('wird_today'),
                style: TextStyle(fontFamily: 'Plex', fontSize: 12, color: c.ink2)),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('$done',
                    style: TextStyle(
                        fontFamily: 'Plex', fontSize: 22, fontWeight: FontWeight.w700, color: c.ink)),
                const SizedBox(width: 6),
                Text(S.f('wird_of', {'n': '${s.wirdTarget}'}),
                    style: TextStyle(fontFamily: 'Plex', fontSize: 12, color: c.ink2)),
              ],
            ),
            const SizedBox(height: 9),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 7,
                backgroundColor: c.isDark ? c.line : const Color(0xFFEAF1F7),
                valueColor: AlwaysStoppedAnimation<Color>(c.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tasbihCard(AppColors c) {
    final s = AppState.instance;
    final filled = (s.tasbihCount / 33).clamp(0, 4).toInt();
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TasbihScreen())),
      child: MuinCard(
        padding: const EdgeInsets.all(13),
        radius: 18,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.t('tasbih_today'),
                style: TextStyle(fontFamily: 'Plex', fontSize: 12, color: c.ink2)),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('${s.tasbihCount}',
                    style: TextStyle(
                        fontFamily: 'Plex', fontSize: 22, fontWeight: FontWeight.w700, color: c.ink)),
                const SizedBox(width: 6),
                Text(S.t('tasbiha'),
                    style: TextStyle(fontFamily: 'Plex', fontSize: 12, color: c.ink2)),
              ],
            ),
            const SizedBox(height: 11),
            Row(
              children: [
                for (var i = 0; i < 4; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(
                    child: Container(
                      height: 7,
                      decoration: BoxDecoration(
                        color: i < filled ? c.primary : (c.isDark ? c.line : const Color(0xFFEAF1F7)),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _notificationsSheet(BuildContext context) {
    final c = colorsOf(context);
    final granted = AppState.instance.notificationsGranted;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(Insets.screen, 18, Insets.screen, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('التنبيهات',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontFamily: 'Plex', fontSize: 18, fontWeight: FontWeight.w600, color: c.ink)),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(granted ? Icons.check_circle : Icons.error_outline,
                    size: 20, color: granted ? c.primary : const Color(0xFFB3261E)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                      granted ? 'إشعارات الأذان مفعّلة' : 'إشعارات الأذان غير مفعّلة بعد',
                      style: TextStyle(fontFamily: 'Plex', fontSize: 14, color: c.ink)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PrimaryButton('جرّب الأذان بعد دقيقة', onPressed: () async {
              await AdhanScheduler.instance.testInOneMinute();
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('سيصل الأذان بعد دقيقة', textDirection: TextDirection.rtl)),
              );
            }),
            const SizedBox(height: 10),
            GhostButton('حل المشاكل', icon: Icons.build_outlined, onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TroubleScreen()));
            }),
          ],
        ),
      ),
    );
  }
}
