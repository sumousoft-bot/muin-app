import 'dart:async';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../hijri.dart';
import '../prayer_times.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets.dart';

/// لوحة المسجد: وقت الصلاة القادمة والأذان والإقامة.
class BoardScreen extends StatefulWidget {
  const BoardScreen({super.key});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  Timer? _t;
  DateTime now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final s = AppState.instance;
    final times = PrayerTimes.compute(date: now, lat: s.lat, lng: s.lng, method: s.method);
    final next = times.next(now);
    final diff = next.$2.difference(now);
    final rows = [
      ('الفجر', times.fajr),
      ('الظهر', times.dhuhr),
      ('العصر', times.asr),
      ('المغرب', times.maghrib),
      ('العشاء', times.isha),
    ];
    final hijri = HijriDate.fromDate(now);

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        leading: IconButton(
          icon: Icon(Icons.arrow_forward, color: c.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(S.t('board_title'),
            style: TextStyle(fontFamily: 'Plex', fontSize: 19, fontWeight: FontWeight.w600, color: c.ink)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Insets.screen, 4, Insets.screen, 20),
        children: [
          MuinCard(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              children: [
                Text(S.t('mosque_local'),
                    style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: c.accent)),
                const SizedBox(height: 6),
                Text('${hijri.day} ${hijri.monthNameIn(S.isAr)} ${hijri.year} ${S.t('ah')}',
                    style: TextStyle(fontFamily: 'Plex', fontSize: 13, color: c.ink2)),
                const SizedBox(height: 10),
                Text(next.$1,
                    style: TextStyle(fontFamily: 'Plex', fontSize: 22, fontWeight: FontWeight.w600, color: c.ink)),
                const SizedBox(height: 6),
                Text('${_two(diff.inHours)}:${_two(diff.inMinutes % 60)}:${_two(diff.inSeconds % 60)}',
                    style: TextStyle(
                      fontFamily: 'Plex',
                      fontSize: 52,
                      fontWeight: FontWeight.w600,
                      color: c.accent,
                      letterSpacing: -1.5,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    )),
                const SizedBox(height: 2),
                Text(S.t('remaining_adhan'),
                    style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, color: c.ink2)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          MuinCard(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Column(
              children: [
                Row(
                  children: [
                    const SizedBox(width: 74),
                    Expanded(
                      child: Center(
                        child: Text(S.t('adhan'),
                            style: TextStyle(
                                fontFamily: 'Plex',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.ink2)),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(S.t('iqama_word'),
                            style: TextStyle(
                                fontFamily: 'Plex',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.ink2)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final r in rows) ...[
                  Container(height: 1, color: c.line),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 74,
                          child: Text(r.$1,
                              style: TextStyle(
                                  fontFamily: 'Plex',
                                  fontSize: 15.5,
                                  fontWeight: r.$1 == next.$1 ? FontWeight.w600 : FontWeight.w400,
                                  color: r.$1 == next.$1 ? c.accent : c.ink)),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(_add(r.$2, s.iqama[r.$1] ?? 10),
                                style: TextStyle(
                                    fontFamily: 'Plex',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: c.ink2,
                                    fontFeatures: const [FontFeature.tabularFigures()])),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(_clock(r.$2),
                                style: TextStyle(
                                    fontFamily: 'Plex',
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: r.$1 == next.$1 ? c.accent : c.ink,
                                    fontFeatures: const [FontFeature.tabularFigures()])),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(S.t('board_dua'),
                style: TextStyle(fontFamily: 'Amiri', fontSize: 17, color: c.ink2)),
          ),
        ],
      ),
    );
  }

  String _clock(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '$h:${_two(t.minute)}';
  }

  String _add(DateTime t, int minutes) {
    final d = t.add(Duration(minutes: minutes));
    return _clock(d);
  }
}
