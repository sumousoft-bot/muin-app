import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/quran_store.dart';

import '../app_state.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets.dart';

/// مصحف المدينة: 604 صفحة تُنزَّل عند الطلب وتُحفظ على الجهاز للقراءة بلا إنترنت.
class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  static const totalPages = 604;
  late final PageController controller =
      PageController(initialPage: (AppState.instance.lastQuranPage - 1).clamp(0, totalPages - 1));
  int page = (AppState.instance.lastQuranPage - 1).clamp(0, totalPages - 1);
  List<Map<String, dynamic>> chapters = [];

  @override
  void initState() {
    super.initState();
    _loadIndex();
  }

  Future<void> _loadIndex() async {
    try {
      final raw = await rootBundle.loadString('assets/quran/chapters.json');
      final data = jsonDecode(raw);
      final list = (data is Map ? data['chapters'] : data) as List;
      if (!mounted) return;
      setState(() => chapters = list.cast<Map<String, dynamic>>());
    } catch (_) {
      // الفهرس اختياري؛ القراءة تعمل بدونه.
    }
  }

  void _goTo(int target) {
    controller.jumpToPage((target - 1).clamp(0, totalPages - 1));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Column(
      children: [
        BlueHeader(
          bottom: 12,
          child: Row(
            children: [
              Text(S.t('mushaf_title'),
                  style: const TextStyle(
                      fontFamily: 'Plex', fontSize: 21, fontWeight: FontWeight.w700, color: Colors.white)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text('${page + 1} / $totalPages',
                    style: const TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFeatures: [FontFeature.tabularFigures()])),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _openIndex(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.list, size: 16, color: Colors.white),
                      const SizedBox(width: 5),
                      Text(S.t('index'),
                          style: const TextStyle(fontFamily: 'Plex', fontSize: 13, color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
          Expanded(
            child: PageView.builder(
              controller: controller,
              itemCount: totalPages,
              onPageChanged: (i) {
                setState(() => page = i);
                AppState.instance.setLastQuranPage(i + 1);
                AppState.instance.markPageRead(i + 1);
              },
              itemBuilder: (context, i) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(Insets.screen, 4, Insets.screen, 4),
                  child: Container(
                    decoration: BoxDecoration(
                      color: c.isDark ? const Color(0xFF0B1416) : const Color(0xFFFBF6E9),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.gold, width: 1.4),
                    ),
                    padding: const EdgeInsets.all(6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: FutureBuilder<Uint8List>(
                          future: _page(i + 1),
                          builder: (context, snap) {
                            if (snap.hasError) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.cloud_off, size: 26, color: c.ink2),
                                    const SizedBox(height: 8),
                                    Text('تعذّر تنزيل الصفحة ${i + 1}',
                                        style: TextStyle(fontFamily: 'Plex', fontSize: 13, color: c.ink2)),
                                    const SizedBox(height: 4),
                                    Text('تحتاج الصفحة اتصالاً مرة واحدة فقط',
                                        style: TextStyle(fontFamily: 'Plex', fontSize: 11.5, color: c.ink2)),
                                    const SizedBox(height: 10),
                                    TextButton(
                                      onPressed: () => setState(() {}),
                                      child: Text('حاول مرة أخرى',
                                          style: TextStyle(fontFamily: 'Plex', color: c.accent)),
                                    ),
                                  ],
                                ),
                              );
                            }
                            final data = snap.data;
                            if (data == null) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 26,
                                      height: 26,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: c.primary),
                                    ),
                                    const SizedBox(height: 14),
                                    Text('جارٍ تحميل الصفحة ${i + 1}',
                                        style: TextStyle(fontFamily: 'Plex', fontSize: 13, color: c.ink2)),
                                    const SizedBox(height: 6),
                                    Text('تُنزَّل مرة واحدة ثم تُحفظ على جهازك',
                                        style: TextStyle(fontFamily: 'Plex', fontSize: 11.5, color: c.ink2)),
                                  ],
                                ),
                              );
                            }
                            return _paperize(
                              c,
                              Image.memory(
                                data,
                                fit: BoxFit.contain,
                                cacheWidth: (MediaQuery.of(context).size.width *
                                        MediaQuery.of(context).devicePixelRatio)
                                    .round(),
                                filterQuality: FilterQuality.medium,
                                gaplessPlayback: true,
                              ),
                            );
                          },
                        ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10, top: 4),
            child: Text('${page + 1} من $totalPages',
                style: TextStyle(
                    fontFamily: 'Plex',
                    fontSize: 13,
                    color: c.ink2,
                    fontFeatures: const [FontFeature.tabularFigures()])),
          ),
        ],
    );
  }

  Future<Uint8List> _page(int page) => QuranStore.instance.bytes(page);

  /// يحوّل صفحة المصحف (حبر فاتح على خلفية داكنة) إلى ورق كريمي وحبر غامق.
  Widget _paperize(AppColors c, Widget child) {
    // صفحات المصحف مصمّمة داكنة: خلفية رمادية، دوائر سوداء، ونص فاتح.
    // نحوّل سطوع الصفحة إلى شفافية: يبقى الحبر الفاتح وحده ويظهر على خلفية
    // البطاقة، فتصير الصفحة موحّدة بلا مستطيل رمادي ولا دوائر سوداء.
    const double k = 1.5; // 255 / (255 - 85): الرمادي 85 يصبح شفافاً تماماً
    const double b = -127.5;
    final double r = c.isDark ? 241 : 26;
    final double g = c.isDark ? 237 : 28;
    final double bl = c.isDark ? 227 : 30;
    return ColorFiltered(
      colorFilter: ColorFilter.matrix(<double>[
        0, 0, 0, 0, r,
        0, 0, 0, 0, g,
        0, 0, 0, 0, bl,
        k * 0.299, k * 0.587, k * 0.114, 0, b,
      ]),
      child: child,
    );
  }

  void _openIndex(BuildContext context) {
    final c = colorsOf(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          builder: (ctx, scroll) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.go,
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'اذهب إلى صفحة (1-604)',
                          hintStyle: TextStyle(fontFamily: 'Plex', fontSize: 13, color: c.ink2),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: c.line),
                          ),
                        ),
                        style: TextStyle(fontFamily: 'Plex', fontSize: 14, color: c.ink),
                        onSubmitted: (v) {
                          final n = int.tryParse(v.trim());
                          if (n != null && n >= 1 && n <= totalPages) _goTo(n);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Row(
                  children: [
                    Text('السور',
                        style: TextStyle(
                            fontFamily: 'Plex', fontSize: 18, fontWeight: FontWeight.w600, color: c.ink)),
                    const Spacer(),
                    Text('${chapters.length} سورة',
                        style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, color: c.ink2)),
                  ],
                ),
              ),
              Expanded(
                child: chapters.isEmpty
                    ? Center(
                        child: Text('الفهرس غير متاح في هذه النسخة',
                            style: TextStyle(fontFamily: 'Plex', fontSize: 13, color: c.ink2)),
                      )
                    : ListView.separated(
                        controller: scroll,
                        itemCount: chapters.length,
                        separatorBuilder: (_, __) => Divider(height: 1, color: c.line),
                        itemBuilder: (ctx, i) {
                          final ch = chapters[i];
                          final name = (ch['name_arabic'] ?? ch['name'] ?? '') as String;
                          final start = (ch['pages'] is List && (ch['pages'] as List).isNotEmpty)
                              ? (ch['pages'] as List).first as int
                              : (ch['page'] as int? ?? 1);
                          return ListTile(
                            onTap: () => _goTo(start),
                            title: Text(name,
                                style: TextStyle(fontFamily: 'Plex', fontSize: 15, color: c.ink)),
                            trailing: Text('ص $start',
                                style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, color: c.ink2)),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
