import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'l10n.dart';
import 'theme.dart';

AppColors colorsOf(BuildContext context) =>
    Theme.of(context).extension<MuinColors>()?.colors ??
    (Theme.of(context).brightness == Brightness.dark ? AppColors.dark : AppColors.light);

/// زر أساسي ممتلئ.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label, {super.key, this.onPressed, this.height = 58});
  final String label;
  final VoidCallback? onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: c.filled,
          foregroundColor: c.onFilled,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontFamily: 'Plex', fontSize: 17, fontWeight: FontWeight.w600),
        ),
        child: Text(label),
      ),
    );
  }
}

/// زر ثانوي بحدود فقط.
class GhostButton extends StatelessWidget {
  const GhostButton(this.label, {super.key, this.onPressed, this.height = 52, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final double height;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          side: BorderSide(color: c.line, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontFamily: 'Plex', fontSize: 15.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 19, color: c.ink2), const SizedBox(width: 8)],
            Text(label),
          ],
        ),
      ),
    );
  }
}

/// بطاقة بحدود ناعمة.
class MuinCard extends StatelessWidget {
  const MuinCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.border,
    this.radius = Insets.radius,
  });
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? border;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border ?? c.line),
        boxShadow: c.isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x1216202A),
                  blurRadius: 22,
                  offset: Offset(0, 8),
                ),
              ],
      ),
      child: child,
    );
  }
}

/// شريط تنقل سفلي بخمسة أقسام.
class MuinTabBar extends StatelessWidget {
  const MuinTabBar({super.key, required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  static const _keys = ['tab_home', 'tab_quran', 'tab_adhkar', 'tab_qibla', 'tab_more'];
  static const _icons = [
    Icons.home_outlined,
    Icons.menu_book_outlined,
    Icons.radio_button_checked,
    Icons.explore_outlined,
    Icons.grid_view_rounded,
  ];
  static const _iconsOn = [
    Icons.home_rounded,
    Icons.menu_book_rounded,
    Icons.radio_button_checked,
    Icons.explore_rounded,
    Icons.grid_view_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(_keys.length, (i) {
              final on = i == index;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(on ? _iconsOn[i] : _icons[i], size: 24, color: on ? c.primary : const Color(0xFF93A3B0)),
                      const SizedBox(height: 3),
                      Text(
                        S.t(_keys[i]),
                        style: TextStyle(
                          fontFamily: 'Plex',
                          fontSize: 11.5,
                          fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                          color: on ? c.primary : const Color(0xFF93A3B0),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// رأس متدرّج أزرق (الشكل المعتمد) يُستخدم في الشاشات الداخلية.
class BlueHeader extends StatelessWidget {
  const BlueHeader({super.key, required this.child, this.bottom = 16});
  final Widget child;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Container(
      decoration: BoxDecoration(
        gradient: c.headerGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(26),
          bottomRight: Radius.circular(26),
        ),
        boxShadow: c.isDark
            ? null
            : const [BoxShadow(color: Color(0x331663A2), blurRadius: 24, offset: Offset(0, 10))],
      ),
      padding: EdgeInsets.fromLTRB(
          Insets.screen, MediaQuery.of(context).padding.top + 6, Insets.screen, bottom),
      child: child,
    );
  }
}

/// إطار المحراب (قوس مدبّب) — رسم هندسي، بلا صور.
class ArchPainter extends CustomPainter {
  ArchPainter({required this.color, this.fill, this.strokeWidth = 1.5});
  final Color color;
  final Color? fill;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.55)
      ..cubicTo(0, h * 0.28, w * 0.30, h * 0.10, w / 2, 0)
      ..cubicTo(w * 0.70, h * 0.10, w, h * 0.28, w, h * 0.55)
      ..lineTo(w, h);
    if (fill != null) {
      final fp = Paint();
      fp.color = fill!;
      fp.style = PaintingStyle.fill;
      canvas.drawPath(path, fp);
    }
    final sp = Paint();
    sp.color = color;
    sp.style = PaintingStyle.stroke;
    sp.strokeWidth = strokeWidth;
    canvas.drawPath(path, sp);
  }

  @override
  bool shouldRepaint(covariant ArchPainter old) => old.color != color || old.fill != fill;
}

/// نجمة ثمانية (زخرفة إسلامية).
class StarPainter extends CustomPainter {
  StarPainter({required this.color, this.stroke, this.strokeWidth = 2, this.inner = 0.72});
  final Color color;
  final Color? stroke;
  final double strokeWidth;
  final double inner;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2;
    final path = Path();
    for (var i = 0; i < 16; i++) {
      final a = (i * 22.5 - 90) * math.pi / 180;
      final rr = i.isEven ? r : r * inner;
      final p = Offset(c.dx + rr * math.cos(a), c.dy + rr * math.sin(a));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    final fp = Paint();
    fp.color = color;
    fp.style = PaintingStyle.fill;
    canvas.drawPath(path, fp);
    if (stroke != null) {
      final sp = Paint();
      sp.color = stroke!;
      sp.style = PaintingStyle.stroke;
      sp.strokeWidth = strokeWidth;
      canvas.drawPath(path, sp);
    }
  }

  @override
  bool shouldRepaint(covariant StarPainter old) => old.color != color;
}

/// صف عنوان مع إجراء اختياري.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: TextStyle(
                  fontFamily: 'Plex', fontSize: 17, fontWeight: FontWeight.w600, color: c.ink)),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(action!,
                  style: TextStyle(fontFamily: 'Plex', fontSize: 13.5, color: c.primary)),
            ),
        ],
      ),
    );
  }
}

/// سطر «قيمة / عنوان» صغير.
class KeyValueTile extends StatelessWidget {
  const KeyValueTile({super.key, required this.label, required this.value, this.unit});
  final String label;
  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return MuinCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, color: c.ink2)),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value,
                  style: TextStyle(
                      fontFamily: 'Plex',
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: c.ink,
                      fontFeatures: const [FontFeature.tabularFigures()])),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Text(unit!, style: TextStyle(fontFamily: 'Plex', fontSize: 13, color: c.ink2)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}


/// أيقونات «مُعين» المرسومة (بدل أيقونات النظام) كما في المعاينة المعتمدة.
enum MuinGlyph { beads, target, shieldCheck, compass, mosque, book }

class MuinIcon extends StatelessWidget {
  const MuinIcon(this.glyph, {super.key, required this.color, this.size = 22});
  final MuinGlyph glyph;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GlyphPainter(glyph: glyph, color: color)),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter({required this.glyph, required this.color});
  final MuinGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    final c = Offset(s / 2, s / 2);

    switch (glyph) {
      case MuinGlyph.beads:
        const dots = 9;
        final r = s * 0.34;
        for (var i = 0; i < dots; i++) {
          final a = (i / dots) * 6.28318 - 1.5708;
          final p = c + Offset(math.cos(a) * r, math.sin(a) * r);
          canvas.drawCircle(p, s * 0.062, fill);
        }
        canvas.drawCircle(c + Offset(0, r * 0.55), s * 0.075, fill);
        break;
      case MuinGlyph.target:
        canvas.drawCircle(c, s * 0.40, stroke);
        canvas.drawCircle(c, s * 0.19, stroke);
        canvas.drawCircle(c, s * 0.055, fill);
        break;
      case MuinGlyph.shieldCheck:
        final path = Path()
          ..moveTo(s * 0.5, s * 0.12)
          ..lineTo(s * 0.84, s * 0.26)
          ..lineTo(s * 0.84, s * 0.52)
          ..cubicTo(s * 0.84, s * 0.72, s * 0.68, s * 0.84, s * 0.5, s * 0.90)
          ..cubicTo(s * 0.32, s * 0.84, s * 0.16, s * 0.72, s * 0.16, s * 0.52)
          ..lineTo(s * 0.16, s * 0.26)
          ..close();
        canvas.drawPath(path, stroke);
        final check = Path()
          ..moveTo(s * 0.35, s * 0.50)
          ..lineTo(s * 0.46, s * 0.62)
          ..lineTo(s * 0.66, s * 0.38);
        canvas.drawPath(check, stroke);
        break;
      case MuinGlyph.compass:
        canvas.drawCircle(c, s * 0.42, stroke);
        final needle = Path()
          ..moveTo(s * 0.70, s * 0.30)
          ..lineTo(s * 0.40, s * 0.48)
          ..lineTo(s * 0.52, s * 0.60)
          ..close();
        canvas.drawPath(needle, fill);
        break;
      case MuinGlyph.mosque:
        final dome = Path()
          ..moveTo(s * 0.26, s * 0.52)
          ..cubicTo(s * 0.26, s * 0.28, s * 0.40, s * 0.20, s * 0.50, s * 0.14)
          ..cubicTo(s * 0.60, s * 0.20, s * 0.74, s * 0.28, s * 0.74, s * 0.52);
        canvas.drawPath(dome, stroke);
        canvas.drawLine(Offset(s * 0.24, s * 0.52), Offset(s * 0.76, s * 0.52), stroke);
        canvas.drawLine(Offset(s * 0.26, s * 0.52), Offset(s * 0.26, s * 0.86), stroke);
        canvas.drawLine(Offset(s * 0.74, s * 0.52), Offset(s * 0.74, s * 0.86), stroke);
        canvas.drawLine(Offset(s * 0.22, s * 0.86), Offset(s * 0.78, s * 0.86), stroke);
        canvas.drawLine(Offset(s * 0.50, s * 0.14), Offset(s * 0.50, s * 0.07), stroke);
        final door = Path()
          ..moveTo(s * 0.43, s * 0.86)
          ..lineTo(s * 0.43, s * 0.70)
          ..cubicTo(s * 0.43, s * 0.62, s * 0.57, s * 0.62, s * 0.57, s * 0.70)
          ..lineTo(s * 0.57, s * 0.86);
        canvas.drawPath(door, stroke);
        break;
      case MuinGlyph.book:
        final left = Path()
          ..moveTo(s * 0.50, s * 0.28)
          ..cubicTo(s * 0.42, s * 0.22, s * 0.26, s * 0.22, s * 0.16, s * 0.26)
          ..lineTo(s * 0.16, s * 0.78)
          ..cubicTo(s * 0.26, s * 0.74, s * 0.42, s * 0.74, s * 0.50, s * 0.80);
        final right = Path()
          ..moveTo(s * 0.50, s * 0.28)
          ..cubicTo(s * 0.58, s * 0.22, s * 0.74, s * 0.22, s * 0.84, s * 0.26)
          ..lineTo(s * 0.84, s * 0.78)
          ..cubicTo(s * 0.74, s * 0.74, s * 0.58, s * 0.74, s * 0.50, s * 0.80);
        canvas.drawPath(left, stroke);
        canvas.drawPath(right, stroke);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter old) => old.glyph != glyph || old.color != color;
}
