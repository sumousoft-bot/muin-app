import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:muin/screens/adhkar.dart';
import 'package:muin/services/adhkar_store.dart';
import 'package:muin/widgets.dart';

/// ضغط الذكر داخل الباب يُحتسب في التقدّم — يُفحص هنا على المضيف لأن شاشة
/// الباب على المحاكي تُجمّد العرض (نصوص طويلة بخط نسخ) ولا تُكمل الاختبار.
void main() {
  testWidgets('ضغط الذكر في الباب يُحتسب في التقدّم', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final section = HisnSection(
      title: 'باب اختبار',
      group: 'اختبار',
      items: [
        Dhikr(text: 'سُبْحَانَ اللهِ وَبِحَمْدِهِ', count: 2, ref: 'متفق عليه'),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(home: HisnSectionScreen(section: section)),
    );
    await tester.pump();
    expect(find.byType(MuinCard), findsWidgets, reason: 'لم تُبنَ بطاقة الذكر');

    final before = AdhkarStore.instance.doneOf(section);
    await tester.tap(find.byType(MuinCard).first);
    await tester.pump();
    await tester.tap(find.byType(MuinCard).first);
    await tester.pump();

    expect(
      AdhkarStore.instance.doneOf(section),
      greaterThan(before),
      reason: 'ضغط الذكر لا يُحتسب في التقدّم',
    );
  });
}
