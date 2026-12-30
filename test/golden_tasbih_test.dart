import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:muin/app_state.dart';
import 'package:muin/screens/tasbih.dart';
import 'package:muin/theme.dart';

List<String> globIcons() {
  final root = Platform.environment['FLUTTER_ROOT'];
  final bases = <String>[
    if (root != null) '$root/bin/cache/artifacts/material_fonts',
    '/tmp/tc/flutter/bin/cache/artifacts/material_fonts',
  ];
  final out = <String>[];
  for (final b in bases) {
    if (Directory(b).existsSync()) {
      for (final f in Directory(b).listSync()) {
        if (f.path.endsWith('.otf') || f.path.endsWith('.ttf')) out.add(f.path);
      }
    }
  }
  return out;
}

Future<void> _loadFonts() async {
  Future<ByteData> read(String path) async {
    final bytes = await File(path).readAsBytes();
    return ByteData.view(bytes.buffer);
  }

  final plex = FontLoader('Plex');
  for (final f in [
    'IBMPlexSansArabic-Regular.ttf',
    'IBMPlexSansArabic-Medium.ttf',
    'IBMPlexSansArabic-SemiBold.ttf',
    'IBMPlexSansArabic-Bold.ttf',
  ]) {
    plex.addFont(read('assets/fonts/$f'));
  }
  await plex.load();

  final naskh = FontLoader('Naskh');
  naskh.addFont(read('assets/fonts/ScheherazadeNew-Regular.ttf'));
  naskh.addFont(read('assets/fonts/ScheherazadeNew-Bold.ttf'));
  await naskh.load();

  final icons = FontLoader('MaterialIcons');
  for (final path in globIcons()) {
    if (path.contains('MaterialIcons-Regular.otf')) icons.addFont(read(path));
  }
  await icons.load();
}

void main() {
  setUpAll(() async {
    await _loadFonts();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppState.instance.load();
  });

  Future<void> shot(WidgetTester tester, String name, String accent, bool dark,
      {bool counter = false}) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    tester.view.padding = const FakeViewPadding(top: 63, bottom: 0);
    addTearDown(tester.view.reset);

    final palette = AppColors.of(accent, dark);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(palette),
        home: Material(color: palette.bg, child: const TasbihScreen()),
        builder: (ctx, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 350)));
    await tester.pump(const Duration(milliseconds: 600));
    if (counter) {
      await tester.tap(find.text('العداد'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 350)));
      await tester.pump(const Duration(milliseconds: 500));
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('tasbih renders', (tester) async {
    await shot(tester, 'tasbih_blue', 'blue', false);
    await shot(tester, 'tasbih_counter_blue', 'blue', false, counter: true);
    await shot(tester, 'tasbih_purple_dark', 'purple', true);
    await shot(tester, 'tasbih_counter_dark', 'purple', true, counter: true);
  });
}
