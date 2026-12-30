import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../app_state.dart';
import '../prayer_times.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets.dart';

/// القبلة: بوصلة الجهاز + زاوية القبلة والمسافة إلى مكة، بلا إنترنت.
class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  StreamSubscription<MagnetometerEvent>? _sub;
  double heading = 0;
  bool hasSensor = false;
  bool mapTab = false;

  @override
  void initState() {
    super.initState();
    _sub = magnetometerEventStream().listen((e) {
      final h = math.atan2(e.y, e.x) * 180 / math.pi;
      setState(() {
        heading = (h + 360) % 360;
        hasSensor = true;
      });
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final s = AppState.instance;
    final bearing = PrayerTimes.qiblaBearing(s.lat, s.lng);
    final km = PrayerTimes.distanceToKaaba(s.lat, s.lng).round();
    var delta = (bearing - heading) % 360;
    if (delta > 180) delta -= 360;
    final aligned = delta.abs() <= 6;

    return Scaffold(
      backgroundColor: c.bg,
      body: Column(
        children: [
          BlueHeader(
            bottom: 14,
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(S.t('qibla_title'),
                        style: const TextStyle(
                            fontFamily: 'Plex', fontSize: 21, fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(height: 2),
                    Text('الاتجاه إلى مكة المكرمة',
                        style: TextStyle(
                            fontFamily: 'Plex',
                            fontSize: 12.5,
                            color: Colors.white.withValues(alpha: 0.9))),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.explore_outlined, size: 15, color: Colors.white),
                      const SizedBox(width: 5),
                      Text('${bearing.round()}°',
                          style: const TextStyle(
                              fontFamily: 'Plex', fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Insets.screen, 12, Insets.screen, 20),
              children: [
            MuinCard(
              padding: const EdgeInsets.all(6),
              radius: 18,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => mapTab = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          color: !mapTab ? c.tint : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text('بوصلة',
                              style: TextStyle(
                                  fontFamily: 'Plex',
                                  fontSize: 15,
                                  fontWeight: !mapTab ? FontWeight.w600 : FontWeight.w400,
                                  color: !mapTab ? c.accent : c.ink2)),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() => mapTab = true);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('الخريطة تُضاف في مرحلة قادمة', textDirection: TextDirection.rtl),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          color: mapTab ? c.tint : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text('خريطة',
                              style: TextStyle(
                                  fontFamily: 'Plex',
                                  fontSize: 15,
                                  fontWeight: mapTab ? FontWeight.w600 : FontWeight.w400,
                                  color: mapTab ? c.accent : c.ink2)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: SizedBox(
                width: 330,
                height: 330,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 320,
                      height: 320,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.card,
                        border: Border.all(color: c.line, width: 1.5),
                      ),
                    ),
                    Transform.rotate(
                      angle: -heading * math.pi / 180,
                      child: SizedBox(
                        width: 320,
                        height: 320,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(size: const Size(320, 320), painter: _DialPainter(c: c)),
                            CustomPaint(
                              size: const Size(320, 320),
                              painter: _LettersPainter(c: c, heading: heading),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Transform.rotate(
                      angle: (bearing - heading) * math.pi / 180,
                      child: SizedBox(
                        width: 320,
                        height: 320,
                        child: CustomPaint(painter: _NeedlePainter(color: c.primary)),
                      ),
                    ),
                            Positioned(
                    top: 6,
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: c.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: c.gold, width: 1.6),
                      ),
                      child: Center(
                        child: SizedBox(
                          width: 34,
                          height: 34,
                          child: CustomPaint(painter: _KaabaPainter()),
                        ),
                      ),
                    ),
                            ),
                    Container(
                      width: 118,
                      height: 118,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.card,
                        border: Border.all(color: c.line),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(aligned ? Icons.check : Icons.explore_outlined,
                              size: 30, color: aligned ? c.primary : c.ink2),
                          const SizedBox(height: 4),
                          Text(aligned ? 'متوافق' : 'أدر الجوال',
                              style: TextStyle(
                                  fontFamily: 'Plex',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: aligned ? c.primary : c.ink2)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: aligned ? c.tint : c.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: aligned ? c.primary.withValues(alpha: 0.5) : c.line),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: c.goldTint, borderRadius: BorderRadius.circular(14)),
                    child: Icon(Icons.explore_outlined, size: 22, color: c.gold),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(aligned ? 'أنت تواجه القبلة' : (delta > 0 ? 'أدر الجوال يمينًا' : 'أدر الجوال يسارًا'),
                          style: TextStyle(
                              fontFamily: 'Plex',
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: c.ink)),
                      const SizedBox(height: 3),
                      Text('أبقِ الجوال ثابتًا في يدك',
                          style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, color: c.ink2)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: MuinCard(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    child: Column(
                      children: [
                        Text('زاوية القبلة',
                            style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, color: c.ink2)),
                        const SizedBox(height: 6),
                        Text('${bearing.round()}°',
                            style: TextStyle(
                                fontFamily: 'Plex',
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: c.ink)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MuinCard(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    child: Column(
                      children: [
                        Text('المسافة إلى مكة',
                            style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, color: c.ink2)),
                        const SizedBox(height: 6),
                        Text('$km كم',
                            style: TextStyle(
                                fontFamily: 'Plex',
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: c.ink)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Center(
              child: Text('موقعك الحالي · ${s.city}',
                  style: TextStyle(fontFamily: 'Plex', fontSize: 13, color: c.ink2)),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: c.ink2),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    hasSensor
                        ? 'إن كان المؤشر يتحرك باضطراب، أبعد الجوال عن المعادن والأجهزة.'
                        : 'حرّك الجوال على شكل ∞ لمعايرة البوصلة.',
                    style: TextStyle(fontFamily: 'Plex', fontSize: 12, color: c.ink2, height: 1.7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            GhostButton('معايرة البوصلة', icon: Icons.refresh, onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('حرّك الجوال على شكل ∞ ثلاث مرات', textDirection: TextDirection.rtl),
                ),
              );
            }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({required this.c});
  final AppColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    final tick = Paint()..color = c.line.withValues(alpha: 0.9)..strokeWidth = 1.4;
    for (var i = 0; i < 72; i++) {
      final a = i * 5 * math.pi / 180;
      final long = i % 6 == 0;
      final r1 = radius - (long ? 14 : 7);
      final p1 = center + Offset(math.sin(a) * r1, -math.cos(a) * r1);
      final p2 = center + Offset(math.sin(a) * radius, -math.cos(a) * radius);
      canvas.drawLine(p1, p2, tick);
    }
  }

  @override
  bool shouldRepaint(covariant _DialPainter old) => old.c != c;
}

/// حروف الجهات تبقى معتدلة مهما دار القرص.
class _LettersPainter extends CustomPainter {
  _LettersPainter({required this.c, required this.heading});
  final AppColors c;
  final double heading;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 34;
    const letters = [('ش', 0.0), ('ق', 90.0), ('ج', 180.0), ('غ', 270.0)];
    for (final l in letters) {
      // القرص كله يدور بـ -heading من الأعلى؛ لا نطرح heading مرة ثانية هنا.
      final a = l.$2 * math.pi / 180;
      final pos = center + Offset(math.sin(a) * radius, -math.cos(a) * radius);
      final tp = TextPainter(
        text: TextSpan(
          text: l.$1,
          style: TextStyle(
            fontFamily: 'Plex',
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: l.$2 == 0 ? c.gold : c.ink2,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      // نُبقي الحرف أفقياً مقروءاً مهما دار القرص.
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(heading * math.pi / 180);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LettersPainter old) => old.heading != heading || old.c != c;
}

class _NeedlePainter extends CustomPainter {
  _NeedlePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final tip = center + Offset(0, -(size.width / 2 - 46));
    final left = center + Offset(-11, -34);
    final right = center + Offset(11, -34);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(left.dx, left.dy)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _NeedlePainter old) => old.color != color;
}

class _KaabaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final body = Rect.fromLTWH(1, h * 0.10, w - 2, h * 0.80);
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, const Radius.circular(2)),
      Paint()..color = const Color(0xFF14181A),
    );
    // حزام الكسوة
    canvas.drawRect(
      Rect.fromLTWH(body.left, body.top + h * 0.16, body.width, h * 0.09),
      Paint()..color = const Color(0xFFC9A45C),
    );
    // الباب
    canvas.drawRect(
      Rect.fromLTWH(body.left + body.width * 0.55, body.top + h * 0.38, body.width * 0.26, h * 0.34),
      Paint()..color = const Color(0xFFC9A45C),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
