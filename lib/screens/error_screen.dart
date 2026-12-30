import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';

/// شاشة خطأ صديقة: لا نصوص تقنية ولا أرقام أكواد.
class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Insets.screen),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(color: c.goldTint, borderRadius: BorderRadius.circular(28)),
                child: Icon(Icons.cloud_off_outlined, size: 38, color: c.gold),
              ),
              const SizedBox(height: 20),
              Text('تعذّر إكمال العملية',
                  style: TextStyle(
                      fontFamily: 'Plex', fontSize: 21, fontWeight: FontWeight.w600, color: c.ink)),
              const SizedBox(height: 10),
              Text('حدث شيء غير متوقع. جرّب مرة أخرى، وإن تكرر فأخبرنا من صفحة «حل المشاكل».',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'Plex', fontSize: 14, height: 1.8, color: c.ink2)),
              const SizedBox(height: 24),
              PrimaryButton('حاول مرة أخرى', onPressed: onRetry ?? () {}),
              const SizedBox(height: 10),
              GhostButton('العودة للرئيسية',
                  icon: Icons.home_outlined,
                  onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst)),
            ],
          ),
        ),
      ),
    );
  }
}
