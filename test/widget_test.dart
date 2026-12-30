import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muin/screens/error_screen.dart';
import 'package:muin/theme.dart';

void main() {
  testWidgets('شاشة الخطأ تظهر بالعربية وبدون نصوص تقنية', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(AppColors.light),
        home: const ErrorScreen(),
      ),
    );
    expect(find.text('تعذّر إكمال العملية'), findsOneWidget);
    expect(find.text('حاول مرة أخرى'), findsOneWidget);
  });
}
