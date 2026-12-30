import 'package:flutter/material.dart';

/// لوحة ألوان التطبيق. كل لون يُشتق من لون أساسي واحد يختاره المستخدم،
/// فلا يوجد أي لون مثبّت داخل الشاشات أو الرسومات.
class AppColors {
  const AppColors({
    required this.primary,
    required this.deep,
    required this.gold,
    required this.bg,
    required this.card,
    required this.ink,
    required this.ink2,
    required this.line,
    required this.tint,
    required this.goldTint,
    required this.hdrTop,
    required this.hdrMid,
    required this.hdrBottom,
    required this.hdrBand,
    required this.hdrCapsule,
    required this.onHeader,
    required this.onHeaderActive,
    required this.isDark,
  });

  final Color primary;
  final Color deep;
  final Color gold;
  final Color bg;
  final Color card;
  final Color ink;
  final Color ink2;
  final Color line;
  final Color tint;
  final Color goldTint;
  final Color hdrTop;
  final Color hdrMid;
  final Color hdrBottom;
  final Color hdrBand; // الشريط الكحلي أسفل الرأس
  final Color hdrCapsule; // خلفية كبسولة العدّاد
  final Color onHeader; // نص/أيقونة على الرأس
  final Color onHeaderActive; // نص البطاقة البيضاء داخل الرأس
  final bool isDark;

  /// اللون الأزرق الافتراضي (نفس صورة المستخدم).
  static const defaultAccent = 'blue';

  static const List<(String, String, Color)> presets = [
    ('blue', 'أزرق', Color(0xFF1E77BE)),
    ('teal', 'فيروزي', Color(0xFF0F8B8D)),
    ('green', 'أخضر', Color(0xFF1E9E62)),
    ('purple', 'بنفسجي', Color(0xFF6B4BC4)),
    ('rose', 'وردي', Color(0xFFC43D67)),
    ('amber', 'عنبري', Color(0xFFB0801F)),
  ];

  static Color accentOf(String id) =>
      presets.firstWhere((p) => p.$1 == id, orElse: () => presets.first).$3;

  static Color _hsl(Color c, {double dh = 0, double ds = 0, double dl = 0}) {
    final h = HSLColor.fromColor(c);
    return h
        .withHue((h.hue + dh) % 360)
        .withSaturation((h.saturation + ds).clamp(0.0, 1.0))
        .withLightness((h.lightness + dl).clamp(0.0, 1.0))
        .toColor();
  }

  /// يبني اللوحة من لون أساسي ووضع العرض.
  factory AppColors.of(String accentId, bool dark) {
    final base = accentOf(accentId);
    final deep = _hsl(base, dl: -0.10);
    final hdrTop = _hsl(base, dh: -8, ds: 0.05, dl: dark ? -0.02 : 0.06);
    final hdrMid = _hsl(base, dl: -0.02);
    final hdrBottom = _hsl(base, dl: -0.12);
    final band = _hsl(base, dh: -6, ds: 0.08, dl: dark ? -0.34 : -0.30);

    if (dark) {
      return AppColors(
        primary: _hsl(base, dl: 0.14),
        deep: deep,
        gold: const Color(0xFFD9BA77),
        bg: const Color(0xFF0D151E),
        card: const Color(0xFF16202B),
        ink: const Color(0xFFEDF2F7),
        ink2: const Color(0xFF9BAAB8),
        line: const Color(0xFF23313D),
        tint: _hsl(base, ds: -0.10, dl: -0.28),
        goldTint: const Color(0xFF241F14),
        hdrTop: hdrTop,
        hdrMid: hdrMid,
        hdrBottom: hdrBottom,
        hdrBand: band,
        hdrCapsule: _hsl(base, dl: -0.34),
        onHeader: Colors.white,
        onHeaderActive: deep,
        isDark: true,
      );
    }
    return AppColors(
      primary: base,
      deep: deep,
      gold: const Color(0xFFC9A45C),
      bg: const Color(0xFFF4F7FA),
      card: Colors.white,
      ink: const Color(0xFF16202A),
      ink2: const Color(0xFF5C6C7B),
      line: const Color(0xFFE5ECF2),
      tint: _hsl(base, ds: -0.35, dl: 0.44),
      goldTint: const Color(0xFFFBF2DF),
      hdrTop: hdrTop,
      hdrMid: hdrMid,
      hdrBottom: hdrBottom,
      hdrBand: band,
      hdrCapsule: _hsl(base, dl: -0.30),
      onHeader: Colors.white,
      onHeaderActive: deep,
      isDark: false,
    );
  }

  /// الافتراضي (أزرق) — يُستعمل في الاختبارات.
  static final light = AppColors.of(defaultAccent, false);
  static final dark = AppColors.of(defaultAccent, true);

  Color get accent => isDark ? primary : deep;
  Color get onTint => isDark ? primary : deep;
  Color get filled => primary;
  Color get onFilled => Colors.white;

  LinearGradient get headerGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [hdrTop, hdrMid, hdrBottom],
        stops: const [0.0, 0.55, 1.0],
      );

  Color tileBg(String name) => switch (name) {
        'teal' => isDark ? const Color(0xFF11312F) : const Color(0xFFE4F5F4),
        'green' => isDark ? const Color(0xFF122E20) : const Color(0xFFE8F6EE),
        'purple' => isDark ? const Color(0xFF221C36) : const Color(0xFFEFE9FA),
        'orange' => isDark ? const Color(0xFF35240F) : const Color(0xFFFDEFE2),
        'sky' => isDark ? const Color(0xFF102B40) : const Color(0xFFE7F1FB),
        'pink' => isDark ? const Color(0xFF341823) : const Color(0xFFFCE9EF),
        'gold' => isDark ? const Color(0xFF2E2617) : const Color(0xFFFBF2DF),
        _ => tint,
      };

  Color tileInk(String name) => switch (name) {
        'teal' => isDark ? const Color(0xFF4FD1CB) : const Color(0xFF0E8B86),
        'green' => isDark ? const Color(0xFF4FD08A) : const Color(0xFF1E9E62),
        'purple' => isDark ? const Color(0xFFA98BF0) : const Color(0xFF6B4BC4),
        'orange' => isDark ? const Color(0xFFEBA35C) : const Color(0xFFC9741E),
        'sky' => isDark ? const Color(0xFF5CB3EE) : const Color(0xFF1663A2),
        'pink' => isDark ? const Color(0xFFEE7C9F) : const Color(0xFFC43D67),
        'gold' => isDark ? const Color(0xFFE0C489) : const Color(0xFFB0842C),
        _ => accent,
      };

  AppColors copyFor(bool dark) => AppColors.of(defaultAccent, dark);
}

/// يجعل لوحة الألوان الحالية متاحة لأي شاشة عبر Theme.of(context).
class MuinColors extends ThemeExtension<MuinColors> {
  const MuinColors(this.colors);
  final AppColors colors;

  @override
  MuinColors copyWith({AppColors? colors}) => MuinColors(colors ?? this.colors);

  @override
  MuinColors lerp(covariant MuinColors? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

class AppTheme {
  static ThemeData build(AppColors c) {
    final base = c.isDark ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme(
      brightness: base,
      primary: c.primary,
      onPrimary: c.onFilled,
      secondary: c.gold,
      onSecondary: c.isDark ? const Color(0xFF20180A) : const Color(0xFF2B2110),
      error: const Color(0xFFB3261E),
      onError: Colors.white,
      surface: c.card,
      onSurface: c.ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: base,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.bg,
      fontFamily: 'Plex',
      splashFactory: InkSparkle.splashFactory,
      textTheme: TextTheme(
        headlineLarge: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: c.ink, height: 1.25),
        headlineMedium: TextStyle(fontSize: 23, fontWeight: FontWeight.w600, color: c.ink, height: 1.3),
        titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.ink),
        bodyMedium: TextStyle(fontSize: 14.5, color: c.ink2, height: 1.7),
        bodySmall: TextStyle(fontSize: 12.5, color: c.ink2, height: 1.6),
      ),
      extensions: [MuinColors(c)],
      dividerColor: c.line,
      appBarTheme: AppBarTheme(backgroundColor: c.bg, foregroundColor: c.ink, elevation: 0),
    );
  }
}

/// مقياس المسافات الموحّد للشاشات.
class Insets {
  static const double screen = 16;
  static const double card = 16;
  static const double gap = 12;
  static const double radius = 20;
}
