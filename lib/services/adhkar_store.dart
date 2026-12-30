import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

/// ذكر واحد داخل باب: نصّه، عدده، ومصدره من كتاب حصن المسلم.
class Dhikr {
  Dhikr({required this.text, required this.count, required this.ref});
  final String text;
  final int count;
  final String ref;
}

/// باب من أبواب حصن المسلم.
class HisnSection {
  HisnSection({required this.title, required this.group, required this.items});
  final String title;
  final String group;
  final List<Dhikr> items;
}

/// حصن المسلم كاملًا: يُقرأ من الأصول، ويُحفظ تقدّم كل باب على الجهاز.
class AdhkarStore {
  AdhkarStore._();
  static final AdhkarStore instance = AdhkarStore._();

  List<String> groups = const [];
  List<HisnSection> sections = const [];
  bool loaded = false;

  /// تقدّم كل باب: عنوان الباب ← عدد الأذكار المكتملة.
  final Map<String, int> progress = {};

  Future<void> load() async {
    if (loaded) return;
    final raw = await rootBundle.loadString('assets/adhkar/hisn.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    groups = (data['groups'] as List).cast<String>();
    sections = (data['sections'] as List).map((s) {
      final m = s as Map<String, dynamic>;
      return HisnSection(
        title: m['title'] as String,
        group: m['group'] as String,
        items: (m['items'] as List).map((i) {
          final d = i as Map<String, dynamic>;
          return Dhikr(
            text: d['text'] as String,
            count: (d['count'] as num?)?.toInt() ?? 1,
            ref: (d['ref'] as String?) ?? '',
          );
        }).toList(),
      );
    }).toList();

    final p = await SharedPreferences.getInstance();
    for (final s in sections) {
      progress[s.title] = p.getInt('hisn_${s.title}') ?? 0;
    }
    loaded = true;
  }

  List<HisnSection> sectionsOf(String group) => sections.where((s) => s.group == group).toList();

  int doneOf(HisnSection s) => (progress[s.title] ?? 0).clamp(0, s.items.length);

  Future<void> setDone(HisnSection s, int done) async {
    progress[s.title] = done.clamp(0, s.items.length);
    final p = await SharedPreferences.getInstance();
    await p.setInt('hisn_${s.title}', progress[s.title]!);
  }

  int get totalSections => sections.length;
  int get totalItems => sections.fold(0, (a, s) => a + s.items.length);
  int get totalDone => sections.fold(0, (a, s) => a + doneOf(s));
}
