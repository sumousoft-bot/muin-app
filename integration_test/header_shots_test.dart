import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:muin/screens/home.dart';
import 'package:muin/theme.dart';

/// صور سريعة لرأس الرئيسية فقط (خفيفة حتى تنجح على المحاكي).
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shoot(WidgetTester tester, String name, String accent, bool dark) async {
    final palette = AppColors.of(accent, dark);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(palette),
        home: Material(color: palette.bg, child: const HomeScreen()),
        builder: (ctx, child) => Directionality(textDirection: TextDirection.rtl, child: child ?? const SizedBox()),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 180));
    }
    await binding.takeScreenshot(name);
  }

  testWidgets('header', (tester) async {
    await binding.convertFlutterSurfaceToImage();
    await shoot(tester, 'head-blue', 'blue', false);
    await shoot(tester, 'head-teal', 'teal', false);
    await shoot(tester, 'head-purple-dark', 'purple', true);
    await shoot(tester, 'head-blue-dark', 'blue', true);
  });
}
