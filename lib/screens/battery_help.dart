import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../theme.dart';
import '../widgets.dart';

class BatteryHelpScreen extends StatelessWidget {
  const BatteryHelpScreen({super.key});

  static const _vendors = [
    ('شاومي / ريدمي', 'الإعدادات › التطبيقات › مُعين › التوفير › بلا قيود، ثم فعّل «بدء تلقائي»'),
    ('هواوي / أونر', 'الإعدادات › البطارية › تشغيل التطبيقات في الخلفية › مُعين › إدارة يدويًا (السماح بالكل)'),
    ('أوبو / ون بلس', 'الإعدادات › البطارية › تحسين البطارية › مُعين › لا تُحسّن'),
    ('فيفو', 'الإعدادات › البطارية › استهلاك خلفي عالٍ › مُعين › اسمح'),
    ('ريلمي', 'الإعدادات › البطارية › تحسين البطارية › مُعين › لا تُحسّن'),
    ('سامسونج', 'الإعدادات › العناية بالبطارية › الحدود › التطبيقات النائمة › أزل مُعين من القائمة'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        leading: IconButton(
          icon: Icon(Icons.arrow_forward, color: c.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('بطارية الجهاز',
            style: TextStyle(fontFamily: 'Plex', fontSize: 19, fontWeight: FontWeight.w600, color: c.ink)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Insets.screen, 4, Insets.screen, 20),
        children: [
          Text('بعض الأجهزة توقف التطبيقات لتوفير البطارية، فيفوت الأذان. اضبط جهازك مرة واحدة:',
              style: TextStyle(fontFamily: 'Plex', fontSize: 14, height: 1.8, color: c.ink2)),
          const SizedBox(height: 14),
          for (final v in _vendors)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MuinCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(v.$1,
                        style: TextStyle(
                            fontFamily: 'Plex', fontSize: 15, fontWeight: FontWeight.w600, color: c.ink)),
                    const SizedBox(height: 6),
                    Text(v.$2, style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, height: 1.8, color: c.ink2)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 6),
          PrimaryButton('افتح إعدادات التطبيق', onPressed: openAppSettings),
          const SizedBox(height: 12),
          Text('تفاصيل إضافية لكل جهاز على dontkillmyapp.com',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Plex', fontSize: 12, color: c.ink2)),
        ],
      ),
    );
  }
}
