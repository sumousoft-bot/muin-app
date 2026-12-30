import 'package:flutter/material.dart';

import '../widgets.dart';
import 'home.dart';
import 'quran.dart';
import 'adhkar.dart';
import 'more.dart';
import 'qibla.dart';

/// الهيكل الرئيسي: خمسة أقسام مع شريط سفلي.
/// كل قسم يُبنى أول مرة يُفتح فيها فقط، حتى لا يُحمَّل المصحف والأذكار مع فتح التطبيق.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  final Set<int> _opened = {0};

  void _go(int i) {
    setState(() {
      _opened.add(i);
      index = i;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: IndexedStack(
        index: index,
        children: [
          HomeScreen(onOpenTab: _go),
          _opened.contains(1) ? const QuranScreen() : const SizedBox.shrink(),
          _opened.contains(2) ? const AdhkarScreen() : const SizedBox.shrink(),
          _opened.contains(3) ? const QiblaScreen() : const SizedBox.shrink(),
          _opened.contains(4) ? const MoreScreen() : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: MuinTabBar(index: index, onTap: _go),
    );
  }
}
