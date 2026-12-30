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
                      _sky(c),
                      const SizedBox(height: 8),
                      _tabs(c),
                      const SizedBox(height: 12),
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

  // ── الرأس: رجوع، عنوان، إعدادات، وموجة ذهبية ───────────────────────────────
  Widget _header(BuildContext context, AppColors c) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: c.headerGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(Insets.screen, top + 8, Insets.screen, 6),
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
          Container(height: 1.4, color: c.gold.withValues(alpha: 0.55)),
          SizedBox(
            height: 18,
            width: double.infinity,
            child: Image.asset('assets/sebha/wave.jpg', fit: BoxFit.fill),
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

  // ── شريط المسجد: ملتصق بالرأس بلا فراغ ─────────────────────────────────────
  Widget _sky(AppColors c) {
    final tint = Color.lerp(c.hdrMid, Colors.white, c.isDark ? 0.18 : 0.5)!;
    return SizedBox(
      height: 84,
      child: ClipRect(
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
          Align(
            alignment: Alignment.topCenter,
            child: CustomPaint(
              size: const Size(150, 74),
              painter: _MihrabPainter(gold: c.gold, cream: Color.lerp(c.hdrMid, Colors.white, 0.86)!),
            ),
          ),
        ],
        ),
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
                fontFamily: 'Amiri',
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
                          fontFamily: 'Amiri', fontSize: 16, height: 1.7, color: c.ink)),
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
              gradient: RadialGradient(colors: [
                Color.lerp(c.card, Colors.white, c.isDark ? 0.82 : 0.35)!,
                Color.lerp(c.tint, Colors.white, c.isDark ? 0.70 : 0.25)!,
              ]),
              border: Border.all(
                  color: (c.isDark ? Color.lerp(c.primary, Colors.white, 0.30)! : c.primary)
                      .withValues(alpha: 0.85),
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
                        color: c.isDark ? c.deep : c.primary,
                        fontFeatures: const [FontFeature.tabularFigures()])),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: _reset,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.refresh_rounded, size: 15, color: c.accent),
                      const SizedBox(width: 4),
                      Text(S.t('reset_word'),
                          style: TextStyle(
                              fontFamily: 'Plex',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: c.accent)),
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
                          fontSize: 16.5,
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
          Column(
            children: [
              _plainDhikr(c, dhikr),
              const SizedBox(height: 4),
              _pearlRing(c, done, target),
              const SizedBox(height: 10),
              _targetChips(c, s, target),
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
    return Text(dhikr.text,
        textAlign: TextAlign.center,
        style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 25,
            height: 1.6,
            fontWeight: FontWeight.w700,
            color: c.primary));
  }

  Widget _pearlRing(AppColors c, int done, int target) {
    const w = 244.0;
    const h = 182.0;
    return SizedBox(
      width: 262,
      height: 202,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: 0,
            child: Image.asset('assets/sebha/pearls.png', width: w, height: h, fit: BoxFit.fill),
          ),
          if (c.isDark)
            Positioned(
              top: 34,
              child: Container(
                width: 114,
                height: 114,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    Color.lerp(c.card, Colors.white, 0.94)!,
                    Color.lerp(c.card, Colors.white, 0.84)!,
                  ]),
                ),
              ),
            ),
          Positioned(
            top: 40,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text('$done',
                    style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 56,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: c.isDark ? c.deep : c.primary,
                        fontFeatures: const [FontFeature.tabularFigures()])),
                const SizedBox(height: 5),
                Text('من $target',
                    style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.isDark ? c.deep.withValues(alpha: 0.75) : c.ink2)),
                const SizedBox(height: 1),
                GestureDetector(
                  onTap: _reset,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.refresh_rounded, size: 13, color: c.isDark ? c.deep : c.accent),
                      const SizedBox(width: 3),
                      Text(S.t('reset_word'),
                          style: TextStyle(
                              fontFamily: 'Plex',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: c.isDark ? c.deep : c.accent)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 112,
            right: 0,
            child: Transform.rotate(
              angle: 0.08,
              alignment: Alignment.topCenter,
              child: Image.asset('assets/sebha/tassel.png', width: 56),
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
      {double radius = 26, EdgeInsets padding = const EdgeInsets.fromLTRB(12, 10, 12, 10)}) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Color.lerp(c.card, Colors.white, c.isDark ? 0.0 : 0.30),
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
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                decoration: BoxDecoration(
                  color: target == t ? c.primary : c.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                      color: target == t ? c.gold : c.line,
                      width: target == t ? 1.8 : 1.3),
                ),
                child: Text('$t',
                    style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: target == t ? Colors.white : c.ink2)),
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
      ..lineTo(l, inset + h * 0.52)
      ..quadraticBezierTo(l + w * 0.10, inset + h * 0.07, l + w / 2, inset)
      ..quadraticBezierTo(l + w * 0.90, inset + h * 0.07, l + w, inset + h * 0.52)
      ..lineTo(l + w, s.height);
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      _arch(size, 0),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = cream.withValues(alpha: 0.62),
    );
    canvas.drawPath(
      _arch(size, 5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = gold.withValues(alpha: 0.50),
    );
  }

  @override
  bool shouldRepaint(covariant _MihrabPainter old) => old.gold != gold || old.cream != cream;
}
