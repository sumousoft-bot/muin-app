import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'adhkar.dart';
import 'more.dart';

/// السبحة: تبويبات (العداد، السبحة، الأذكار) + ذكر وعدّاد ودورات.
///
/// الرسم كله مأخوذ من صور المستخدم المرجعية (assets/sebha): المسجد، حلقة
/// اللؤلؤ مع الشرّابة، خرز السبحة الأزرق، الموجة الذهبية، والزخرفة الذهبية،
/// ويُصبغ بلون الثيم وقت العرض.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _Dhikr {
  const _Dhikr(this.text, this.target, this.virtues);
  final String text;
  final int target;

  /// فضل الذكر: نص الحديث كما ورد، ومصدره ودرجته من كتب الحديث.
  final List<({String text, String source})> virtues;
}

class _TasbihScreenState extends State<TasbihScreen> with SingleTickerProviderStateMixin {
  static const _adhkar = <_Dhikr>[
    _Dhikr('أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', 100, [
      (
        text: 'عن أبي هريرة رضي الله عنه قال: قال رسول الله ﷺ: «إني لأستغفر الله وأتوب إليه في اليوم مائة مرة».',
        source: 'سنن ابن ماجه (3815) — حسن صحيح، صحّحه الألباني',
      ),
      (
        text: 'وعن الأغر المزني رضي الله عنه أن رسول الله ﷺ قال: «إنه ليغان على قلبي، وإني لأستغفر الله في اليوم مائة مرة».',
        source: 'صحيح مسلم (2702)',
      ),
    ]),
    _Dhikr('سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 100, [
      (
        text: 'عن أبي هريرة رضي الله عنه أن رسول الله ﷺ قال: «من قال: سبحان الله وبحمده، في يوم مائة مرة، حُطَّت خطاياه وإن كانت مثل زبد البحر».',
        source: 'صحيح البخاري (6405) وصحيح مسلم (2691)',
      ),
    ]),
    _Dhikr('سُبْحَانَ اللَّهِ الْعَظِيمِ', 33, [
      (
        text: 'عن أبي هريرة رضي الله عنه عن النبي ﷺ قال: «كلمتان خفيفتان على اللسان، ثقيلتان في الميزان، حبيبتان إلى الرحمن: سبحان الله وبحمده، سبحان الله العظيم».',
        source: 'صحيح البخاري (6682) وصحيح مسلم (2694)',
      ),
    ]),
    _Dhikr('لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ', 100, []),
    _Dhikr('اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ', 100, []),
  ];

  int which = 0;
  int tab = 1; // 0 العداد، 1 السبحة
  bool virtueOpen = false;

  late final AnimationController _shift =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 360), value: 1);
  double _from = 0;
  double _to = 0;

  @override
  void dispose() {
    _shift.dispose();
    super.dispose();
  }

  void _tap() {
    HapticFeedback.lightImpact();
    _from = _to;
    _to = _from + 1;
    AppState.instance.bumpTasbih();
    _shift.forward(from: 0);
  }

  void _reset() {
    AppState.instance.resetTasbih();
    setState(() {
      _from = 0;
      _to = 0;
    });
  }

  double get _phase => _from + (_to - _from) * Curves.easeOutCubic.transform(_shift.value);

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final s = AppState.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([s, _shift]),
      builder: (context, _) {
        final dhikr = _adhkar[which];
        final target = s.tasbihTarget;
        final done = s.tasbihCount;
        return Scaffold(
          backgroundColor: c.bg,
          body: Column(
            children: [
              _header(context, c),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      const SizedBox(height: 6),
                      _tabs(c),
                      const SizedBox(height: 40),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Insets.screen),
                        child: tab == 0
                            ? _counterTab(c, s, dhikr, target, done)
                            : _sebhaTab(c, s, dhikr, target, done),
                      ),
                      const SizedBox(height: 14),
                      _bottomWave(c),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── الرأس: رجوع، عنوان، إعدادات، وموجة ذهبية (مرجع المستخدم ab3bb2ac) ──────
  Widget _header(BuildContext context, AppColors c) {
    final top = MediaQuery.of(context).padding.top;
    final hh = top + 76.0;
    const skyH = 84.0;
    return SizedBox(
      height: hh + skyH,
      child: Stack(
        children: [
          // السماء تظهر من تحت موجة الرأس.
          Positioned(left: 0, right: 0, top: hh - 34, height: skyH + 34, child: _skyImage(c)),
          // الرأس مقصوص على شكل موجة.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: hh + 20,
            child: ClipPath(
              clipper: const _HeaderWaveClipper(),
              child: Container(
                decoration: BoxDecoration(gradient: c.headerGradient),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(Insets.screen, top + 6, Insets.screen, 0),
                  child: Row(
                    children: [
                      _round(Icons.arrow_forward_rounded, () => Navigator.of(context).pop()),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 9),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.34), width: 1.2),
                        ),
                        child: Text(S.t('tasbih_title'),
                            style: const TextStyle(
                                fontFamily: 'Plex',
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ),
                      const Spacer(),
                      _round(Icons.settings_outlined,
                          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MoreScreen()))),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: hh + 20,
            child: IgnorePointer(child: CustomPaint(painter: _WaveLinePainter(gold: c.gold))),
          ),
        ],
      ),
    );
  }

  Widget _round(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.38), width: 1.2),
        ),
        child: Icon(icon, size: 22, color: Colors.white),
      ),
    );
  }

  // ── شريط المسجد: يظهر تحت موجة الرأس ──────────────────────────────────────
  Widget _skyImage(AppColors c) {
    final tint = Color.lerp(c.hdrMid, Colors.white, c.isDark ? 0.18 : 0.5)!;
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/sebha/sky.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              filterQuality: FilterQuality.medium,
              color: tint,
              colorBlendMode: BlendMode.color),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.55, 1.0],
                colors: [c.bg.withValues(alpha: 0), c.bg],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomWave(AppColors c) {
    return SizedBox(
      height: 54,
      width: double.infinity,
      child: Image.asset('assets/sebha/bottom.jpg',
          fit: BoxFit.fill, color: c.hdrMid, colorBlendMode: BlendMode.color),
    );
  }

  // ── التبويبات الثلاثة ─────────────────────────────────────────────────────
  Widget _tabs(AppColors c) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: Insets.screen),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: c.line),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: c.isDark ? 0.25 : 0.06), blurRadius: 14),
        ],
      ),
      child: Row(
        children: [
          _tabItem(c, 0, S.t('counter_tab'), Icons.bar_chart_rounded),
          _tabItem(c, 1, S.t('tasbih_title'), Icons.grain_rounded),
          _tabItem(c, 2, S.t('adhkar_tab'), Icons.menu_book_rounded, push: true),
        ],
      ),
    );
  }

  Widget _tabItem(AppColors c, int index, String label, IconData icon, {bool push = false}) {
    final active = !push && tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (push) {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdhkarScreen()));
            return;
          }
          setState(() => tab = index);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? c.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: active ? Colors.white : c.ink2),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontFamily: 'Plex',
                      fontSize: 13.5,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      color: active ? Colors.white : c.ink2)),
            ],
          ),
        ),
      ),
    );
  }

  // ── تبويب السبحة: خرز أزرق يتحرّك مع كل ضغطة (مرجع المستخدم 06db1498) ───────
  Widget _sebhaTab(AppColors c, AppState s, _Dhikr dhikr, int target, int done) {
    return Column(
      children: [
        Text(dhikr.text,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontFamily: 'Naskh',
                fontSize: 22,
                height: 1.5,
                fontWeight: FontWeight.w700,
                color: c.primary)),
        const SizedBox(height: 2),
        Image.asset('assets/sebha/flourish.png',
            width: 44, color: c.gold.withValues(alpha: 0.95), colorBlendMode: BlendMode.srcIn),
        const SizedBox(height: 8),
        _hadithCard(c, dhikr),
        const SizedBox(height: 4),
        _beadCounter(c, target, done),
        const SizedBox(height: 6),
        _pressButton(c),
        const SizedBox(height: 10),
        _changeDhikr(c),
      ],
    );
  }

  Widget _hadithCard(AppColors c, _Dhikr dhikr, {bool compact = false}) {
    if (dhikr.virtues.isEmpty) return const SizedBox.shrink();
    if (compact && !virtueOpen) {
      return GestureDetector(
        onTap: () => setState(() => virtueOpen = true),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: c.gold.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              Icon(Icons.auto_stories_outlined, size: 17, color: c.accent),
              const SizedBox(width: 7),
              Text(S.t('virtue_title'),
                  style: TextStyle(
                      fontFamily: 'Plex',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: c.ink)),
              const Spacer(),
              Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: c.ink2),
            ],
          ),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.gold.withValues(alpha: 0.40), width: 1.1),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: c.isDark ? 0.28 : 0.05),
              blurRadius: 16,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(14, 9, 14, 4),
              child: Row(
                children: [
                  Icon(Icons.auto_stories_outlined, size: 17, color: c.accent),
                  const SizedBox(width: 6),
                  Text(S.t('virtue_title'),
                      style: TextStyle(
                          fontFamily: 'Plex',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: c.ink)),
                  const Spacer(),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final v in virtueOpen ? dhikr.virtues : dhikr.virtues.take(1)) ...[
                  Text(v.text,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Naskh', fontSize: 16, height: 1.7, color: c.ink)),
                  const SizedBox(height: 3),
                  Text(v.source,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Plex',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: c.accent)),
                  const SizedBox(height: 6),
                ],
                if (dhikr.virtues.length > 1)
                  GestureDetector(
                    onTap: () => setState(() => virtueOpen = !virtueOpen),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(virtueOpen ? 'أقل' : 'المزيد من الفضل',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontFamily: 'Plex',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: c.primary.withValues(alpha: 0.8))),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _beadCounter(AppColors c, int target, int done) {
    return SizedBox(
      height: 196,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: _BeadStrand(c: c, phase: _phase, bead: 34, spacing: 36, slope: 0.30),
          ),
          Container(
            width: 142,
            height: 142,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: c.isDark
                  ? [
                      Color.lerp(c.card, Colors.white, 0.10)!,
                      Color.lerp(c.card, Colors.black, 0.42)!,
                    ]
                  : [
                      Color.lerp(c.card, Colors.white, 0.35)!,
                      Color.lerp(c.tint, Colors.white, 0.25)!,
                    ]),
              border: Border.all(
                  color: (c.isDark
                          ? c.gold.withValues(alpha: 0.75)
                          : c.primary.withValues(alpha: 0.85)),
                  width: 3),
              boxShadow: [
                BoxShadow(
                    color: c.primary.withValues(alpha: 0.20),
                    blurRadius: 24,
                    offset: const Offset(0, 8)),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$done',
                    style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 52,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: c.isDark ? c.ink : c.primary,
                        fontFeatures: const [FontFeature.tabularFigures()])),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: _reset,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.refresh_rounded,
                          size: 15, color: c.isDark ? c.ink2 : c.accent),
                      const SizedBox(width: 4),
                      Text(S.t('reset_word'),
                          style: TextStyle(
                              fontFamily: 'Plex',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: c.isDark ? c.ink2 : c.accent)),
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

  Widget _pressButton(AppColors c) {
    return GestureDetector(
      onTap: _tap,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(c.hdrMid, Colors.white, 0.18)!, c.hdrTop],
          ),
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
                color: c.hdrTop.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8)),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.touch_app_rounded, size: 21, color: Colors.white),
                  const SizedBox(width: 8),
                  Text('اضغط للتسبيح',
                      style: TextStyle(
                          fontFamily: 'Plex',
                          fontSize: 18,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ],
              ),
            ),
            Positioned(
              left: 12,
              child: Image.asset('assets/sebha/flourish.png',
                  width: 28, color: Colors.white.withValues(alpha: 0.85), colorBlendMode: BlendMode.srcIn),
            ),
            Positioned(
              right: 12,
              child: Transform.flip(
                flipX: true,
                child: Image.asset('assets/sebha/flourish.png',
                    width: 28, color: Colors.white.withValues(alpha: 0.85), colorBlendMode: BlendMode.srcIn),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _changeDhikr(AppColors c) {
    return GestureDetector(
      onTap: () {
        setState(() => which = (which + 1) % _adhkar.length);
        AppState.instance.setTasbihTarget(_adhkar[which].target);
        _reset();
      },
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: Color.lerp(c.card, Colors.white, c.isDark ? 0.0 : 0.30),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: c.gold.withValues(alpha: 0.75), width: 1.3),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.swap_horiz_rounded, size: 19, color: c.primary),
            const SizedBox(width: 8),
            Text('تغيير الذكر',
                style: TextStyle(
                    fontFamily: 'Plex',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: c.primary)),
          ],
        ),
      ),
    );
  }

  // ── تبويب العداد: حلقة اللؤلؤ مع الشرّابة (مرجع المستخدم ab3bb2ac) ──────────
  Widget _counterTab(AppColors c, AppState s, _Dhikr dhikr, int target, int done) {
    return Column(
      children: [
        _ornateCard(
          c,
          crown: true,
          Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(child: CustomPaint(painter: _OrnamentPainter(gold: c.gold))),
              ),
              Column(
                children: [
                  const SizedBox(height: 6),
                  _plainDhikr(c, dhikr),
                  const SizedBox(height: 2),
                  _pearlRing(c, done, target),
                  const SizedBox(height: 2),
                  _targetChips(c, s, target),
                  const SizedBox(height: 8),
                  _resetPill(c),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (dhikr.virtues.isNotEmpty) ...[
          _hadithCard(c, dhikr, compact: true),
          const SizedBox(height: 8),
        ],
        _pressCard(c),
        const SizedBox(height: 10),
        _changeDhikr(c),
      ],
    );
  }

  Widget _plainDhikr(AppColors c, _Dhikr dhikr) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(dhikr.text,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: TextStyle(
              fontFamily: 'Naskh',
              fontSize: 25,
              height: 1.5,
              fontWeight: FontWeight.w700,
              color: c.isDark ? Color.lerp(c.gold, Colors.white, 0.42) : const Color(0xFF12365F))),
    );
  }

  Widget _pearlRing(AppColors c, int done, int target) {
    const s = 330.0;
    return SizedBox(
      width: s,
      height: s * 0.86,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _PearlRingPainter(gold: c.gold, dark: c.isDark)),
          ),
          Positioned(
            top: s * 0.38 - 70,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text('$done',
                    style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 100,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: c.isDark ? c.deep : const Color(0xFF12365F),
                        fontFeatures: const [FontFeature.tabularFigures()])),
                const SizedBox(height: 2),
                Text('من $target',
                    style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 16.5,
                        fontWeight: FontWeight.w600,
                        color: c.isDark ? c.deep.withValues(alpha: 0.75) : c.ink2)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pressCard(AppColors c) {
    return GestureDetector(
      onTap: _tap,
      child: _ornateCard(
        c,
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.primary.withValues(alpha: 0.11),
                ),
                child: Icon(Icons.touch_app_rounded, size: 32, color: c.primary),
              ),
              const SizedBox(height: 9),
              Text('اضغط للتسبيح',
                  style: TextStyle(
                      fontFamily: 'Plex',
                      fontSize: 17.5,
                      fontWeight: FontWeight.w700,
                      color: c.primary)),
              const SizedBox(height: 7),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(width: 46, height: 1, color: c.gold.withValues(alpha: 0.45)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Transform.rotate(
                      angle: 0.785,
                      child: Container(
                          width: 5, height: 5, color: c.gold.withValues(alpha: 0.75)),
                    ),
                  ),
                  Container(width: 46, height: 1, color: c.gold.withValues(alpha: 0.45)),
                ],
              ),
              const SizedBox(height: 6),
              Text('بكل سهولة وسلاسة',
                  style: TextStyle(
                      fontFamily: 'Plex',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: c.ink2)),
            ],
          ),
        ),
      ),
    );
  }

/// إطار ذهبي مزدوج كما في صور المستخدم.
  Widget _ornateCard(AppColors c, Widget child,
      {double radius = 26, EdgeInsets padding = const EdgeInsets.fromLTRB(10, 8, 10, 8), bool crown = false}) {
    final card = Container(
      padding: const EdgeInsets.all(4.5),
      decoration: BoxDecoration(
        color: c.isDark ? c.card : const Color(0xFFF4F8FE),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: c.gold.withValues(alpha: 0.80), width: 1.4),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: c.isDark ? 0.30 : 0.07),
              blurRadius: 18,
              offset: const Offset(0, 7)),
        ],
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius - 5),
          border: Border.all(color: c.gold.withValues(alpha: 0.45), width: 1.0),
        ),
        child: child,
      ),
    );
    if (!crown) return card;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        card,
        Positioned(
          top: -39,
          child: IgnorePointer(
            child: CustomPaint(
              size: const Size(86, 40),
              painter: _FinialPainter(gold: c.gold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _resetPill(AppColors c) {
    return GestureDetector(
      onTap: _reset,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: c.isDark ? c.card : Colors.white.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.line.withValues(alpha: c.isDark ? 0.8 : 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.refresh_rounded, size: 14, color: c.isDark ? c.ink2 : c.accent),
            const SizedBox(width: 4),
            Text(S.t('reset_word'),
                style: TextStyle(
                    fontFamily: 'Plex',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: c.isDark ? c.ink2 : c.accent)),
          ],
        ),
      ),
    );
  }

  Widget _targetChips(AppColors c, AppState s, int target) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final t in [33, 99, 100])
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: GestureDetector(
              onTap: () => s.setTasbihTarget(t),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 11),
                decoration: BoxDecoration(
                  color: target == t
                      ? c.primary
                      : (c.isDark ? c.card : Color.lerp(c.card, Colors.white, 0.55)),
                  borderRadius: BorderRadius.circular(21),
                  border: Border.all(
                      color: target == t
                          ? c.gold
                          : c.line.withValues(alpha: c.isDark ? 0.85 : 0.55),
                      width: target == t ? 2.2 : 1.0),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3)),
                  ],
                ),
                child: Text('$t',
                    style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: target == t
                            ? Colors.white
                            : (c.isDark ? c.ink : c.ink2))),
              ),
            ),
          ),
      ],
    );
  }
}

/// خيط الخرز: حبّات مستخرجة من صورة المستخدم، تنزلق حبّة واحدة مع كل تسبيحة.
class _BeadStrand extends StatelessWidget {
  const _BeadStrand({
    required this.c,
    required this.phase,
    this.bead = 40,
    this.spacing = 37,
    this.slope = 0.36,
  });

  final AppColors c;
  final double phase;
  final double bead;
  final double spacing;
  final double slope;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, cons) {
      final w = cons.maxWidth;
      final h = cons.maxHeight;
      final cx = w / 2;
      final cy = h / 2;
      final ang = math.atan(slope);
      final dx = math.cos(ang);
      final dy = math.sin(ang);
      final n = (w / spacing).ceil() + 4;
      final off = phase * spacing;
      final beads = <Widget>[];
      for (var i = -n; i <= n; i++) {
        final t = i * spacing - off;
        final x = cx + dx * t;
        final y = cy + dy * t;
        if (x < -bead || x > w + bead) continue;
        beads.add(Positioned(
          left: x - bead / 2,
          top: y - bead / 2,
          child: Image.asset('assets/sebha/bead.png',
              width: bead,
              height: bead,
              filterQuality: FilterQuality.medium),
        ));
      }
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: CustomPaint(painter: _CordPainter(c: c, slope: slope))),
          ...beads,
        ],
      );
    });
  }
}

class _CordPainter extends CustomPainter {
  _CordPainter({required this.c, required this.slope});
  final AppColors c;
  final double slope;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = c.primary.withValues(alpha: 0.75)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final cy = size.height / 2;
    final x0 = -40.0;
    final x1 = size.width + 40;
    canvas.drawLine(
      Offset(x0, cy + slope * (x0 - size.width / 2)),
      Offset(x1, cy + slope * (x1 - size.width / 2)),
      p,
    );
  }

  @override
  bool shouldRepaint(_CordPainter old) => old.c != c || old.slope != slope;
}
/// مسار موجة أسفل الرأس: قمّتان هادئتان كما في مرجع المستخدم.
Path _headerWavePath(Size s) {
  final w = s.width;
  final y = s.height - 20;
  return Path()
    ..moveTo(0, 0)
    ..lineTo(w, 0)
    ..lineTo(w, y - w * 0.008)
    ..cubicTo(w * 0.80, y + w * 0.026, w * 0.60, y + w * 0.030, w * 0.42, y + w * 0.004)
    ..cubicTo(w * 0.26, y - w * 0.022, w * 0.14, y - w * 0.012, 0, y + w * 0.018)
    ..close();
}

class _HeaderWaveClipper extends CustomClipper<Path> {
  const _HeaderWaveClipper();

  @override
  Path getClip(Size size) => _headerWavePath(size);

  @override
  bool shouldReclip(covariant _HeaderWaveClipper old) => false;
}

/// الخط الذهبي الرفيع على حدّ الموجة.
class _WaveLinePainter extends CustomPainter {
  _WaveLinePainter({required this.gold});

  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final y = size.height - 20;
    final p = Path()
      ..moveTo(0, y + w * 0.018)
      ..cubicTo(w * 0.14, y - w * 0.012, w * 0.26, y - w * 0.022, w * 0.42, y + w * 0.004)
      ..cubicTo(w * 0.60, y + w * 0.030, w * 0.80, y + w * 0.026, w, y - w * 0.008);
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            Color.lerp(gold, Colors.white, 0.45)!,
            gold,
            Color.lerp(gold, const Color(0xFF6B4A18), 0.35)!,
            gold,
          ],
        ).createShader(Rect.fromLTWH(0, y - w * 0.03, w, w * 0.08)),
    );
  }

  @override
  bool shouldRepaint(covariant _WaveLinePainter old) => old.gold != gold;
}

/// زخرفة تاج صغيرة مرصّعة فوق بطاقة العداد (كما في مرجعه).
class _FinialPainter extends CustomPainter {
  _FinialPainter({required this.gold});

  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = gold;
    final soft = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = gold.withValues(alpha: 0.55);

    // قوس صغير مدبّب.
    final arch = Path()
      ..moveTo(w * 0.5, h * 0.16)
      ..cubicTo(w * 0.62, h * 0.44, w * 0.80, h * 0.62, w * 0.90, h)
      ..lineTo(w * 0.10, h)
      ..cubicTo(w * 0.20, h * 0.62, w * 0.38, h * 0.44, w * 0.5, h * 0.16);
    canvas.drawPath(arch, stroke);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.5, h * 0.24)
        ..cubicTo(w * 0.60, h * 0.48, w * 0.74, h * 0.66, w * 0.82, h)
        ..lineTo(w * 0.18, h)
        ..cubicTo(w * 0.26, h * 0.66, w * 0.40, h * 0.48, w * 0.5, h * 0.24),
      soft,
    );

    // مرصّة عند القمة: معيّن صغير ونقطة فوقه.
    final top = Offset(w * 0.5, h * 0.10);
    canvas.drawCircle(top, 2.4, Paint()..color = gold);
    final diamond = Path()
      ..moveTo(w * 0.5, h * 0.02)
      ..lineTo(w * 0.5 + 3.2, h * 0.10)
      ..lineTo(w * 0.5, h * 0.18)
      ..lineTo(w * 0.5 - 3.2, h * 0.10)
      ..close();
    canvas.drawPath(diamond, stroke..strokeWidth = 1.1);
    canvas.drawPath(diamond, Paint()..color = gold.withValues(alpha: 0.18));
    // لمسة ذهبية على كتفَي القوس.
    canvas.drawCircle(Offset(w * 0.24, h * 0.74), 1.6, Paint()..color = gold.withValues(alpha: 0.8));
    canvas.drawCircle(Offset(w * 0.76, h * 0.74), 1.6, Paint()..color = gold.withValues(alpha: 0.8));
  }

  @override
  bool shouldRepaint(covariant _FinialPainter old) => old.gold != gold;
}

/// زخرفة خلفية باهتة جداً داخل البطاقة (كما في مرجعه).
class _OrnamentPainter extends CustomPainter {
  _OrnamentPainter({required this.gold});

  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.40);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = gold.withValues(alpha: 0.055);
    // وريدة من ٨ بتلات.
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(a);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(0, -size.width * 0.17), width: size.width * 0.20, height: size.width * 0.30),
        paint,
      );
      canvas.restore();
    }
    canvas.drawCircle(c, size.width * 0.07, paint);
    canvas.drawCircle(c, size.width * 0.13, paint..color = gold.withValues(alpha: 0.035));
  }

  @override
  bool shouldRepaint(covariant _OrnamentPainter old) => old.gold != gold;
}

/// قوس المحراب الذي يعلو بطاقة السبحة في صوره.
class _MihrabPainter extends CustomPainter {
  _MihrabPainter({required this.gold, required this.cream});
  final Color gold;
  final Color cream;

  Path _arch(Size s, double inset) {
    final w = s.width - inset * 2;
    final h = s.height - inset;
    final l = inset;
    final p = Path()
      ..moveTo(l, s.height)
      ..lineTo(l, inset + h * 0.74)
      ..cubicTo(l + w * 0.02, inset + h * 0.40, l + w * 0.30, inset + h * 0.10,
          l + w / 2, inset)
      ..cubicTo(l + w * 0.70, inset + h * 0.10, l + w * 0.98, inset + h * 0.40,
          l + w, inset + h * 0.74)
      ..lineTo(l + w, s.height);
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      _arch(size, 0),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = cream.withValues(alpha: 0.55),
    );
    canvas.drawPath(
      _arch(size, 5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = gold.withValues(alpha: 0.72),
    );
  }

  @override
  bool shouldRepaint(covariant _MihrabPainter old) => old.gold != gold || old.cream != cream;
}
/// حلقة اللؤلؤ والشرّابة مرسومة بالكود: لؤلؤ كرويّ بتدرّج وإضاءة، حلقة ذهبية،
/// وشرّابة حريرية تنزل من طربوشها. لا قصّ من صورة، فلا حواف مقطوعة ولا ضباب.
class _PearlRingPainter extends CustomPainter {
  _PearlRingPainter({required this.gold, this.dark = false});

  final Color gold;
  final bool dark;

  static const int _pearls = 24;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final center = Offset(s / 2, s * 0.38);
    final rGold = s * 0.310;
    final pearlR = s * 0.0212;
    final rPearl = rGold + s * 0.0060;
    final gL = Color.lerp(gold, Colors.white, 0.58)!;
    final gD = Color.lerp(gold, const Color(0xFF6B4A18), 0.42)!;

    // القرص الداخلي: أبيض لؤلؤي بتدرّج ناعم.
    final discRect = Rect.fromCircle(center: center, radius: rGold - s * 0.008);
    canvas.drawCircle(
      center,
      rGold - s * 0.008,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.30, -0.42),
          radius: 1.02,
          colors: dark
              ? const [Color(0xFFF3F7FC), Color(0xFFE7EEF7), Color(0xFFD4E0EE)]
              : const [Colors.white, Color(0xFFF6F9FC), Color(0xFFE6EDF5)],
          stops: const [0.0, 0.58, 1.0],
        ).createShader(discRect),
    );

    // الحلقة الذهبية.
    final ringRect = Rect.fromCircle(center: center, radius: rGold);
    canvas.drawCircle(
      center,
      rGold,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.015
        ..shader = SweepGradient(
          transform: const GradientRotation(-math.pi / 2),
          colors: [gL, gold, gD, gold, gL],
          stops: const [0.0, 0.26, 0.5, 0.74, 1.0],
        ).createShader(ringRect),
    );
    canvas.drawCircle(
      center,
      rGold - s * 0.012,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.0030
        ..color = Colors.white.withValues(alpha: 0.70),
    );

    // اللؤلؤ: خيط مفتوح من أسفل اليسار، يعلو فوق القوس، وينتهي عند الطربوش،
    // مع فجوة صغيرة عند ١٢ حيث يظهر الخيط الذهبي وحده (كما في مرجع المستخدم).
    for (var i = 0; i < _pearls; i++) {
      final deg = 136.0 + i * (240.0 / (_pearls - 1));
      final norm = deg % 360.0;
      if ((norm - 270.0).abs() < 13.0) continue;
      final a = deg * math.pi / 180.0;
      _pearl(canvas, center + Offset(math.cos(a), math.sin(a)) * rPearl, pearlR);
    }

    // الطربوش والشرّابة عند فتحة القوس.
    final capAngle = 12 * math.pi / 180;
    final cap = center +
        Offset(math.cos(capAngle), math.sin(capAngle)) * (rGold + s * 0.019);
    canvas.save();
    canvas.translate(cap.dx, cap.dy);
    canvas.rotate(-0.285);
    _tassel(canvas, s, gL, gD);
    canvas.restore();
  }

  void _pearl(Canvas canvas, Offset p, double r) {
    // ظل صغير أسفل اليمين يفصل اللؤلؤة عن جارتها (تدرّج بلا MaskFilter).
    final sh = p + Offset(r * 0.16, r * 0.30);
    canvas.drawCircle(
      sh,
      r * 1.22,
      Paint()
        ..shader = RadialGradient(
          colors: [const Color(0x4A2E4258), const Color(0x002E4258)],
          stops: const [0.55, 1.0],
        ).createShader(Rect.fromCircle(center: sh, radius: r * 1.22)),
    );
    // جسم اللؤلؤة: لؤلؤة كرويّة، لمعة أعلى اليسار وظل أزرق رمادي على الحافة.
    canvas.drawCircle(
      p,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.40, -0.46),
          radius: 0.95,
          colors: [
            Colors.white,
            Color(0xFFFBFDFF),
            Color(0xFFE3EBF5),
            Color(0xFFB9C8D8),
            Color(0xFF8B9FB6),
          ],
          stops: [0.0, 0.26, 0.56, 0.82, 1.0],
        ).createShader(Rect.fromCircle(center: p, radius: r)),
    );
    // لمعة حادّة صغيرة.
    canvas.drawCircle(
      p + Offset(-r * 0.34, -r * 0.40),
      r * 0.30,
      Paint()..color = Colors.white.withValues(alpha: 0.95),
    );
    // انعكاس ضوء خفيف في الأسفل.
    final b = p + Offset(r * 0.12, r * 0.46);
    canvas.drawCircle(
      b,
      r * 0.36,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white.withValues(alpha: 0.42), Colors.white.withValues(alpha: 0.0)],
        ).createShader(Rect.fromCircle(center: b, radius: r * 0.36)),
    );
  }

  void _tassel(Canvas canvas, double s, Color gL, Color gD) {
    final navy = dark ? const Color(0xFF24405F) : const Color(0xFF12294C);
    final navyMid = dark ? const Color(0xFF325A85) : const Color(0xFF1E3F70);
    final navyHi = dark ? const Color(0xFF6C9AC8) : const Color(0xFF3A6A9C);

    // الطربوش: قبة ذهبية ضيقة القاع، تجلس على حلقة السبحة.
    final bell = Path()
      ..moveTo(-s * 0.0255, s * 0.004)
      ..cubicTo(-s * 0.0260, -s * 0.011, -s * 0.0140, -s * 0.0205, 0, -s * 0.0205)
      ..cubicTo(s * 0.0140, -s * 0.0205, s * 0.0260, -s * 0.011, s * 0.0255, s * 0.004)
      ..lineTo(s * 0.0180, s * 0.026)
      ..lineTo(-s * 0.0180, s * 0.026)
      ..close();
    canvas.drawPath(
      bell,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [gL, gold, gD, gold],
          stops: const [0.0, 0.36, 0.76, 1.0],
        ).createShader(Rect.fromLTRB(-s * 0.026, -s * 0.021, s * 0.026, s * 0.026)),
    );
    // لمعة على القبة.
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(-s * 0.009, -s * 0.008),
          width: s * 0.013,
          height: s * 0.008),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.002),
    );
    // الفصّ الأزرق.
    canvas.drawCircle(
      Offset(0, s * 0.001),
      s * 0.0105,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.4, -0.5),
          radius: 1.0,
          colors: [Color(0xFF4C79B4), Color(0xFF17325A)],
        ).createShader(
            Rect.fromCircle(center: Offset(0, s * 0.001), radius: s * 0.0105)),
    );
    // طوق ذهبي عند فم الجرس.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(-s * 0.0195, s * 0.024, s * 0.0195, s * 0.036),
        Radius.circular(s * 0.004),
      ),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [gL, gold, gD],
        ).createShader(Rect.fromLTRB(-s * 0.0195, s * 0.024, s * 0.0195, s * 0.036)),
    );

    // الخيوط.
    final topY = s * 0.035;
    final botY = s * 0.360;
    final wTop = s * 0.0140;
    final wBot = s * 0.0950;

    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(0, botY + s * 0.004),
          width: wBot * 2.1,
          height: s * 0.018),
      Paint()
        ..color = const Color(0xFF2B3D55).withValues(alpha: 0.15)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.009),
    );

    final body = Path()
      ..moveTo(-wTop, topY)
      ..cubicTo(-wTop - s * 0.008, botY * 0.30, -wBot * 0.86, botY * 0.62, -wBot, botY)
      ..quadraticBezierTo(0, botY + s * 0.014, wBot, botY)
      ..cubicTo(wBot * 0.88, botY * 0.62, wTop + s * 0.007, botY * 0.30, wTop, topY)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [navyMid, navy, dark ? const Color(0xFF17293D) : const Color(0xFF0C1B33)],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromLTWH(-wBot, topY, wBot * 2, botY - topY)),
    );

    const strands = 13;
    for (var i = 0; i < strands; i++) {
      final t = i / (strands - 1);
      final x0 = -wTop + 2 * wTop * t;
      final x1 = -wBot + 2 * wBot * t;
      final bend = (t - 0.5) * s * 0.012;
      final path = Path()
        ..moveTo(x0, topY)
        ..cubicTo(x0 + bend * 0.4, botY * 0.32, x1 - bend, botY * 0.64, x1, botY);
      final shade = i.isEven ? navyHi : (i % 3 == 0 ? navyMid : navy);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * (0.0044 + 0.0020 * (1 - (t - 0.5).abs() * 2))
          ..strokeCap = StrokeCap.round
          ..color = shade.withValues(alpha: 0.50),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PearlRingPainter old) => old.gold != gold || old.dark != dark;
}
