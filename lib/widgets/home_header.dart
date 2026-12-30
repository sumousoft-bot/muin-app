import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n.dart';
import '../theme.dart';
import '../widgets.dart';

/// رأس الرئيسية: خلفية فنية (أفق مدينة وقوس محراب وهلال وموجة ذهبية) ملوّنة
/// بلون ثيم المستخدم، فوقها نصوص وأزرار حيّة في مواضعها.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.city,
    required this.hijri,
    required this.brand,
    required this.nextLabel,
    required this.nextName,
    required this.countdown,
    required this.remaining,
    required this.iqama,
    required this.rows,
    required this.activeIndex,
    this.onBell,
    this.onSettings,
    this.onTapNext,
  });

  final String city;
  final String hijri;
  final String brand;
  final String nextLabel;
  final String nextName;
  final String countdown;
  final String remaining;
  final String iqama;
  final List<(String, String)> rows;
  final int activeIndex;
  final VoidCallback? onBell;
  final VoidCallback? onSettings;
  final VoidCallback? onTapNext;

  static const _aspect = 977 / 1280;

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final safeTop = MediaQuery.of(context).padding.top;
    final w = MediaQuery.of(context).size.width;
    final h = w * _aspect;
    final u = w / 412;

    // التلوين: صورة رمادية + لون الثيم يحفظ الإضاءة ويبدّل الصبغة.
    final tint = c.hdrMid;
    final image = ColorFiltered(
      colorFilter: ColorFilter.mode(tint, BlendMode.color),
      child: Image.asset('assets/art/header_base.jpg', fit: BoxFit.fill, filterQuality: FilterQuality.medium),
    );

    Widget at(double fx, double fy, Widget child, {double? width, bool center = false}) {
      final top = safeTop + h * fy;
      if (center) {
        return Positioned(left: 0, right: 0, top: top, child: Center(child: child));
      }
      return Positioned(left: w * fx, top: top, width: width, child: child);
    }

    return SizedBox(
      height: safeTop + h,
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(26),
          bottomRight: Radius.circular(26),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: c.headerGradient))),
            Positioned(top: safeTop, left: 0, right: 0, height: h, child: image),
            if (c.isDark)
              Positioned(top: safeTop, left: 0, right: 0, height: h,
                  child: ColoredBox(color: Colors.black.withValues(alpha: 0.22))),

            // الشريط العلوي
            at(0.023, 0.016, _circle(c, Icons.settings_outlined, u, onSettings), width: 0.098 * w),
            at(0.133, 0.016, _circle(c, Icons.notifications_none_rounded, u, onBell), width: 0.098 * w),
            Positioned(
              right: w * 0.255,
              top: safeTop + h * 0.018,
              child: Text(brand,
                  style: TextStyle(
                      fontFamily: 'Plex',
                      fontSize: 0.050 * w,
                      fontWeight: FontWeight.w700,
                      color: c.onHeader,
                      shadows: [Shadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 8)])),
            ),
            Positioned(
              left: w * 0.842,
              top: safeTop + h * 0.018,
              child: Container(
                width: 0.095 * w,
                height: 0.095 * w,
                decoration: BoxDecoration(
                  color: c.onHeader.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(0.028 * w),
                  border: Border.all(color: c.onHeader.withValues(alpha: 0.45), width: 1.2),
                ),
                child: Icon(Icons.menu_book_rounded, size: 0.05 * w, color: c.onHeader),
              ),
            ),
            // المدينة والتاريخ
            Positioned(
              right: w * 0.082,
              top: safeTop + h * 0.152,
              child: Row(
                textDirection: S.isAr ? TextDirection.rtl : TextDirection.ltr,
                children: [
                  Text('$city  ·  $hijri',
                      style: TextStyle(
                          fontFamily: 'Plex',
                          fontSize: 0.026 * w,
                          color: c.onHeader,
                          shadows: [Shadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 6)])),
                  SizedBox(width: 0.012 * w),
                  Icon(Icons.place_outlined, size: 0.030 * w, color: c.onHeader),
                ],
              ),
            ),
            // شريحة الصلاة القادمة
            at(
              0,
              0.198,
              GestureDetector(
                onTap: onTapNext,
                child: Container(
                padding: EdgeInsets.symmetric(horizontal: 0.030 * w, vertical: 0.010 * w),
                decoration: BoxDecoration(
                  color: c.hdrCapsule.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(0.045 * w),
                  border: Border.all(color: c.onHeader.withValues(alpha: 0.30)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.mosque_outlined, size: 0.032 * w, color: c.onHeader),
                    SizedBox(width: 0.012 * w),
                    Text(nextLabel,
                        style: TextStyle(
                            fontFamily: 'Plex',
                            fontSize: 0.026 * w,
                            fontWeight: FontWeight.w600,
                            color: c.onHeader)),
                  ],
                ),
              ),
              ),
              center: true,
            ),
            // اسم الصلاة
            at(
              0,
              0.274,
              GestureDetector(
                onTap: onTapNext,
                child: Text(nextName,
                    key: const Key('next-prayer-name'),
                    style: TextStyle(
                      fontFamily: 'Plex',
                      fontSize: 0.062 * w,
                      fontWeight: FontWeight.w700,
                      color: c.onHeader,
                      shadows: [
                        Shadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 14, offset: const Offset(0, 3)),
                      ],
                    )),
              ),
              center: true,
            ),
            // كبسولة العدّاد
            at(
              0,
              0.392,
              GestureDetector(
                onTap: onTapNext,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 0.038 * w, vertical: 0.010 * w),
                  decoration: BoxDecoration(
                    color: c.hdrCapsule.withValues(alpha: 0.80),
                    borderRadius: BorderRadius.circular(0.075 * w),
                    border: Border.all(color: c.gold, width: 1.6),
                    boxShadow: [
                      BoxShadow(color: c.gold.withValues(alpha: 0.35), blurRadius: 20, spreadRadius: 1),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(countdown,
                          style: TextStyle(
                            fontFamily: 'Plex',
                            fontSize: 0.066 * w,
                            fontWeight: FontWeight.w700,
                            color: c.onHeader,
                            letterSpacing: -0.5,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          )),
                      SizedBox(width: 0.022 * w),
                      Icon(Icons.timer_outlined, size: 0.045 * w, color: c.onHeader),
                    ],
                  ),
                ),
              ),
              center: true,
            ),
            // سطر الإقامة
            at(
              0,
              0.560,
              Container(
                padding: EdgeInsets.symmetric(horizontal: 0.030 * w, vertical: 0.009 * w),
                decoration: BoxDecoration(
                  color: c.hdrCapsule.withValues(alpha: 0.42),
                  borderRadius: BorderRadius.circular(0.055 * w),
                  border: Border.all(color: c.onHeader.withValues(alpha: 0.25)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.access_time, size: 0.032 * w, color: c.onHeader),
                    SizedBox(width: 0.012 * w),
                    Text('$remaining  ·  $iqama',
                        style: TextStyle(fontFamily: 'Plex', fontSize: 0.024 * w, color: c.onHeader)),
                  ],
                ),
              ),
              center: true,
            ),
            // شريط المواقيت
            Positioned(
              left: w * 0.035,
              right: w * 0.050,
              top: safeTop + h * 0.632,
              height: h * 0.235,
              child: _prayerRow(c, w),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(AppColors c, IconData icon, double u, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: c.onHeader.withValues(alpha: 0.16),
            shape: BoxShape.circle,
            border: Border.all(color: c.onHeader.withValues(alpha: 0.32)),
          ),
          child: Icon(icon, size: 0.034 * u * 412, color: c.onHeader),
        ),
      ),
    );
  }

  Widget _prayerRow(AppColors c, double w) {
    const activeInk = Color(0xFF12365F); // داكن محايد: يبقى واضحًا مع أي لون ثيم
    return Row(
      children: [
        for (var i = 0; i < rows.length; i++)
          Expanded(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 0.002 * w),
              padding: EdgeInsets.symmetric(vertical: 0.008 * w, horizontal: 0.002 * w),
              decoration: BoxDecoration(
                color: i == activeIndex ? Colors.white : c.onHeader.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(0.030 * w),
                boxShadow: i == activeIndex
                    ? [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 12)]
                    : null,
                border: i == activeIndex
                    ? null
                    : Border(left: BorderSide(color: c.onHeader.withValues(alpha: 0.12))),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _PrayerGlyph(
                    kind: i,
                    color: i == activeIndex ? activeInk : c.onHeader,
                    size: 0.042 * w,
                  ),
                  SizedBox(height: 0.006 * w),
                  Text(rows[i].$1,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 0.024 * w,
                        color: i == activeIndex ? activeInk : c.onHeader,
                        fontWeight: i == activeIndex ? FontWeight.w700 : FontWeight.w500,
                      )),
                  SizedBox(height: 0.004 * w),
                  Text(rows[i].$2,
                      style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 0.032 * w,
                        fontWeight: FontWeight.w700,
                        color: i == activeIndex ? activeInk : c.onHeader,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )),
                  SizedBox(height: 0.006 * w),
                  Container(
                    width: i == activeIndex ? 0.045 * w : 0,
                    height: 2,
                    decoration: BoxDecoration(
                      color: activeInk,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// أيقونة كل وقت صلاة، مرسومة لا مستوردة.
class _PrayerGlyph extends StatelessWidget {
  const _PrayerGlyph({required this.kind, required this.color, this.size = 20});
  final int kind;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size, child: CustomPaint(painter: _GlyphPainter(kind, color)));
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.kind, this.color);
  final int kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.08
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = color;
    final d = math.pi;

    void rays(double cx, double cy, double r) {
      for (var i = 0; i < 8; i++) {
        final a = i * d / 4;
        canvas.drawLine(
          Offset(cx + math.cos(a) * (r + s * 0.09), cy + math.sin(a) * (r + s * 0.09)),
          Offset(cx + math.cos(a) * (r + s * 0.21), cy + math.sin(a) * (r + s * 0.21)),
          p,
        );
      }
    }

    switch (kind) {
      case 0:
      case 1:
        canvas.drawLine(Offset(s * 0.05, s * 0.78), Offset(s * 0.95, s * 0.78), p);
        canvas.drawArc(Rect.fromCircle(center: Offset(s / 2, s * 0.78), radius: s * 0.26), d, d, false, p);
        canvas.drawLine(Offset(s / 2, s * 0.30), Offset(s / 2, s * 0.16), p);
        canvas.drawLine(Offset(s * 0.22, s * 0.42), Offset(s * 0.13, s * 0.33), p);
        canvas.drawLine(Offset(s * 0.78, s * 0.42), Offset(s * 0.87, s * 0.33), p);
        break;
      case 2:
        canvas.drawCircle(Offset(s / 2, s / 2), s * 0.24, p);
        rays(s / 2, s / 2, s * 0.24);
        break;
      case 3:
        canvas.drawCircle(Offset(s * 0.40, s * 0.36), s * 0.17, p);
        rays(s * 0.40, s * 0.36, s * 0.17);
        canvas.drawPath(
          Path()
            ..moveTo(s * 0.16, s * 0.82)
            ..quadraticBezierTo(s * 0.20, s * 0.60, s * 0.42, s * 0.64)
            ..quadraticBezierTo(s * 0.56, s * 0.50, s * 0.70, s * 0.66)
            ..quadraticBezierTo(s * 0.90, s * 0.68, s * 0.88, s * 0.82),
          p,
        );
        break;
      case 4:
        canvas.drawLine(Offset(s * 0.05, s * 0.74), Offset(s * 0.95, s * 0.74), p);
        canvas.drawArc(Rect.fromCircle(center: Offset(s / 2, s * 0.74), radius: s * 0.24), d, d, false, p);
        canvas.drawLine(Offset(s / 2, s * 0.30), Offset(s / 2, s * 0.44), p);
        break;
      default:
        canvas.drawPath(
          Path()
            ..addOval(Rect.fromCircle(center: Offset(s / 2, s / 2), radius: s * 0.32))
            ..addOval(Rect.fromCircle(center: Offset(s / 2 + s * 0.20, s / 2 - s * 0.10), radius: s * 0.30))
            ..fillType = PathFillType.evenOdd,
          fill,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter old) => old.kind != kind || old.color != color;
}
