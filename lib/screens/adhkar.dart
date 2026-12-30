import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../services/adhkar_store.dart';
import '../theme.dart';
import '../widgets.dart';

/// حصن المسلم: الأبواب مجمّعة، وداخل كل باب أذكار بنصّها وعددها ومصدرها.
class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  String group = '';
  bool loading = true;
  String query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await AdhkarStore.instance.load();
    if (!mounted) return;
    setState(() {
      loading = false;
      group = AdhkarStore.instance.groups.firstWhere(
        (g) => AdhkarStore.instance.sectionsOf(g).isNotEmpty,
        orElse: () => '',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final store = AdhkarStore.instance;
    if (loading) {
      return Center(
        child: CircularProgressIndicator(strokeWidth: 2, color: c.primary),
      );
    }

    final q = query.trim();
    final results = q.isEmpty
        ? store.sectionsOf(group)
        : store.sections
              .where(
                (s) =>
                    s.title.contains(q) ||
                    s.items.any((i) => i.text.contains(q)),
              )
              .toList();

    return Scaffold(
      backgroundColor: c.bg,
      body: Column(
        children: [
          BlueHeader(
            bottom: 12,
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.t('hisn_title'),
                      style: const TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      S.f('hisn_sub', {
                        's': '${store.totalSections}',
                        'i': '${store.totalItems}',
                      }),
                      style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        size: 15,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${store.totalDone}',
                        style: const TextStyle(
                          fontFamily: 'Plex',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Insets.screen,
                12,
                Insets.screen,
                16,
              ),
              children: [
                TextField(
                  onChanged: (v) => setState(() => query = v),
                  style: TextStyle(
                    fontFamily: 'Plex',
                    fontSize: 14,
                    color: c.ink,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: S.t('search_hint'),
                    hintStyle: TextStyle(
                      fontFamily: 'Plex',
                      fontSize: 13,
                      color: c.ink2,
                    ),
                    prefixIcon: Icon(Icons.search, size: 19, color: c.ink2),
                    filled: true,
                    fillColor: c.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: c.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: c.line),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (q.isEmpty) ...[
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: store.groups.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final g = store.groups[i];
                        final on = g == group;
                        return GestureDetector(
                          onTap: () => setState(() => group = g),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: on ? c.primary : c.card,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: on ? c.primary : c.line,
                              ),
                            ),
                            child: Text(
                              g,
                              style: TextStyle(
                                fontFamily: 'Plex',
                                fontSize: 12.5,
                                fontWeight: on
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: on ? Colors.white : c.ink2,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (results.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    child: Center(
                      child: Text(
                        S.t('no_results'),
                        style: TextStyle(
                          fontFamily: 'Plex',
                          fontSize: 13,
                          color: c.ink2,
                        ),
                      ),
                    ),
                  ),
                for (final s in results)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GestureDetector(
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => HisnSectionScreen(section: s),
                          ),
                        );
                        if (mounted) setState(() {});
                      },
                      child: MuinCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: c.tint,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.menu_book_outlined,
                                size: 19,
                                color: c.accent,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Plex',
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                      color: c.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    S.f('section_meta', {
                                      'i': '${s.items.length}',
                                      'd': '${store.doneOf(s)}',
                                    }),
                                    style: TextStyle(
                                      fontFamily: 'Plex',
                                      fontSize: 11.5,
                                      color: c.ink2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_left, size: 20, color: c.ink2),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// باب واحد: كل ذكر في بطاقة، والضغط عليه يُتمّ عدده.
class HisnSectionScreen extends StatefulWidget {
  const HisnSectionScreen({super.key, required this.section});
  final HisnSection section;

  @override
  State<HisnSectionScreen> createState() => _HisnSectionScreenState();
}

class _HisnSectionScreenState extends State<HisnSectionScreen> {
  late List<int> taps = List<int>.filled(widget.section.items.length, 0);

  @override
  void initState() {
    super.initState();
    final done = AdhkarStore.instance.doneOf(widget.section);
    for (var i = 0; i < done && i < taps.length; i++) {
      taps[i] = widget.section.items[i].count;
    }
  }

  void _tap(int i) {
    final item = widget.section.items[i];
    if (taps[i] >= item.count) return;
    HapticFeedback.selectionClick();
    setState(() => taps[i]++);
    if (taps[i] >= item.count) {
      final done = taps.where((t) => t > 0).length;
      AdhkarStore.instance.setDone(widget.section, done);
    }
  }

  void _showRef(BuildContext context, String ref) {
    final c = colorsOf(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.card,
        title: Text(
          S.t('source'),
          style: TextStyle(
            fontFamily: 'Plex',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: c.ink,
          ),
        ),
        content: SingleChildScrollView(
          child: Text(
            ref,
            style: TextStyle(
              fontFamily: 'Plex',
              fontSize: 13.5,
              height: 1.9,
              color: c.ink2,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              S.t('close'),
              style: TextStyle(
                fontFamily: 'Plex',
                fontSize: 14,
                color: c.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final s = widget.section;
    return Scaffold(
      backgroundColor: c.bg,
      body: Column(
        children: [
          BlueHeader(
            bottom: 12,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.arrow_forward,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    s.title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Plex',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 34),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                Insets.screen,
                10,
                Insets.screen,
                24,
              ),
              itemCount: s.items.length,
              itemBuilder: (_, i) {
                final d = s.items[i];
                final t = taps[i];
                final done = t >= d.count;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GestureDetector(
                    onTap: () => _tap(i),
                    child: MuinCard(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            d.text,
                            style: TextStyle(
                              fontFamily: 'Naskh',
                              fontSize: 20,
                              height: 2.0,
                              color: done ? c.ink2 : c.ink,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: done ? c.tint : c.goldTint,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Text(
                                  done
                                      ? S.t('done')
                                      : (d.count == 1
                                            ? S.t('once')
                                            : S.f('of_n', {
                                                't': '$t',
                                                'n': '${d.count}',
                                              })),
                                  style: TextStyle(
                                    fontFamily: 'Plex',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: done ? c.accent : c.gold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (done)
                                Icon(
                                  Icons.check_circle,
                                  size: 16,
                                  color: c.accent,
                                ),
                              const Spacer(),
                              if (d.ref.isNotEmpty)
                                Flexible(
                                  child: GestureDetector(
                                    onTap: () => _showRef(context, d.ref),
                                    child: Text(
                                      d.ref,
                                      textAlign: TextAlign.left,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Plex',
                                        fontSize: 10.5,
                                        color: c.ink2,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
