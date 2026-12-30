import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../prayer_times.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'qibla.dart';
import 'quran.dart';

/// شاشة الأذان بملء الشاشة، كما في المعاينة المعتمدة.
class AdhanScreen extends StatelessWidget {
  const AdhanScreen({super.key, this.prayer = 'العصر', this.muezzin = 'الحرم المكي'});

  final String prayer;
  final String muezzin;

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final s = AppState.instance;
    final now = DateTime.now();
    final times = PrayerTimes.compute(date: now, lat: s.lat, lng: s.lng, method: s.method);
    final current = _timeOf(times, prayer) ?? times.asr;
    final next = times.next(now);
    final iqama = current.add(Duration(minutes: s.iqama[prayer] ?? 10));

    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _PatternPainter(c: c))),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
                  child: Row(
                    children: [
                      _round(c, Icons.close, () => Navigator.of(context).pop()),
                      const Spacer(),
                      _round(c, Icons.tune, () {}),
                      const SizedBox(width: 10),
                      _round(c, Icons.volume_off_outlined, () {}),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Center(
                    child: Container(
                      width: 330,
                      decoration: BoxDecoration(
                        color: c.tint,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(165)),
                        border: Border.all(color: c.gold.withValues(alpha: 0.55), width: 1.6),
                      ),
                      padding: const EdgeInsets.fromLTRB(26, 88, 26, 40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(S.f('adhan_of', {'p': S.prayer(prayer)}),
                              style: TextStyle(fontFamily: 'Plex', fontSize: 13.5, color: c.ink2)),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(_clock(current),
                                  style: TextStyle(
                                    fontFamily: 'Plex',
                                    fontSize: 58,
                                    fontWeight: FontWeight.w600,
                                    color: c.ink,
                                    height: 1.05,
                                    letterSpacing: -1,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  )),
                              const SizedBox(width: 5),
                              Text(current.hour < 12 ? S.t('am') : S.t('pm'),
                                  style: TextStyle(
                                      fontFamily: 'Plex', fontSize: 24, fontWeight: FontWeight.w600, color: c.ink2)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(S.prayer(prayer),
                              style: TextStyle(
                                  fontFamily: 'Plex',
                                  fontSize: 30,
                                  fontWeight: FontWeight.w600,
                                  color: c.ink)),
                          const SizedBox(height: 6),
                          Text(S.f('adhan_now', {'p': S.prayer(prayer)}),
                              style: TextStyle(fontFamily: 'Plex', fontSize: 14.5, color: c.ink2)),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(S.f('iqama_at', {'t': _clock(iqama)}),
                                  style: TextStyle(fontFamily: 'Plex', fontSize: 13, color: c.ink2)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Container(
                                    width: 4,
                                    height: 4,
                                    decoration: BoxDecoration(color: c.gold, shape: BoxShape.circle)),
                              ),
                              Text(S.f('next_at', {'p': S.prayer(next.$1), 't': _clock(next.$2)}),
                                  style: TextStyle(fontFamily: 'Plex', fontSize: 13, color: c.ink2)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(muezzin,
                              style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, color: c.ink2)),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Insets.screen, 8, Insets.screen, 18),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 58,
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: FilledButton.styleFrom(
                            backgroundColor: c.filled,
                            foregroundColor: c.onFilled,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          ),
                          child: Text(S.t('pray_now'),
                              style: TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 23,
                                  fontWeight: FontWeight.w700,
                                  color: c.onFilled)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _chip(c, S.t('qibla_title'), Icons.explore_outlined, () {
                              Navigator.of(context)
                                  .push(MaterialPageRoute(builder: (_) => const QiblaScreen()));
                            }),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _chip(c, S.t('mushaf_title'), Icons.menu_book_outlined, () {
                              Navigator.of(context)
                                  .push(MaterialPageRoute(builder: (_) => const QuranScreen()));
                            }),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static DateTime? _timeOf(PrayerTimes t, String name) => switch (name) {
        'الفجر' => t.fajr,
        'الظهر' => t.dhuhr,
        'العصر' => t.asr,
        'المغرب' => t.maghrib,
        'العشاء' => t.isha,
        _ => null,
      };

  static String _clock(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '$h:${t.minute.toString().padLeft(2, '0')}';
  }

  Widget _round(AppColors c, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: c.card,
          shape: BoxShape.circle,
          border: Border.all(color: c.line),
        ),
        child: Icon(icon, size: 20, color: c.ink),
      ),
    );
  }

  Widget _chip(AppColors c, String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19, color: c.ink),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    fontFamily: 'Plex', fontSize: 15.5, fontWeight: FontWeight.w500, color: c.ink)),
          ],
        ),
      ),
    );
  }
}

/// نقشة نجوم خفيفة في الخلفية (رسم هندسي، بلا صور).
class _PatternPainter extends CustomPainter {
  _PatternPainter({required this.c});
  final AppColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = c.gold.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    const step = 74.0;
    for (var y = 30.0; y < size.height; y += step) {
      for (var x = 24.0; x < size.width; x += step) {
        final shift = ((y ~/ step) % 2 == 0) ? 0.0 : step / 2;
        final center = Offset(x + shift, y);
        const r = 7.0;
        final path = Path();
        for (var i = 0; i < 4; i++) {
          final a = i * math.pi / 2;
          final p = center + Offset(math.cos(a) * r, math.sin(a) * r);
          if (i == 0) {
            path.moveTo(p.dx, p.dy);
          } else {
            path.lineTo(p.dx, p.dy);
          }
        }
        path.close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter old) => old.c != c;
}
