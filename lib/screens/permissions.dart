import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../l10n.dart';
import '../theme.dart';
import '../widgets.dart';

/// صفحة الأذونات: حالة كل إذن وسببه، وزر لفتح إعدادات التطبيق.
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  Map<Permission, PermissionStatus> status = {};

  List<(Permission, String, String)> get _items => [
    (Permission.location, S.t('perm_location'), S.t('perm_location_why')),
    (Permission.notification, S.t('perm_notif'), S.t('perm_notif_why')),
    (Permission.scheduleExactAlarm, S.t('perm_exact'), S.t('perm_exact_why')),
    (Permission.ignoreBatteryOptimizations, S.t('perm_battery'), S.t('perm_battery_why')),
  ];

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final map = <Permission, PermissionStatus>{};
    for (final i in _items) {
      map[i.$1] = await i.$1.status;
    }
    if (!mounted) return;
    setState(() => status = map);
  }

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
        title: Text(S.t('permissions_title'),
            style: TextStyle(fontFamily: 'Plex', fontSize: 19, fontWeight: FontWeight.w600, color: c.ink)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Insets.screen, 6, Insets.screen, 20),
        children: [
          Text(S.t('perm_note'),
              style: TextStyle(fontFamily: 'Plex', fontSize: 13.5, height: 1.8, color: c.ink2)),
          const SizedBox(height: 14),
          for (final i in _items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MuinCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(i.$2,
                            style: TextStyle(
                                fontFamily: 'Plex',
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: c.ink)),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: 220,
                          child: Text(i.$3,
                              style: TextStyle(
                                  fontFamily: 'Plex', fontSize: 12, height: 1.7, color: c.ink2)),
                        ),
                      ],
                    ),
                    const Spacer(),
                    _badge(c, status[i.$1]),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 10),
          PrimaryButton(S.t('perm_open'), onPressed: openAppSettings),
          const SizedBox(height: 10),
          GhostButton(S.t('perm_recheck'), icon: Icons.refresh, onPressed: _check),
        ],
      ),
    );
  }

  Widget _badge(AppColors c, PermissionStatus? s) {
    final granted = s?.isGranted ?? false;
    final denied = s?.isDenied ?? false;
    final label = s == null ? '...' : (granted ? S.t('allowed') : (denied ? S.t('denied') : S.t('locked')));
    final color = granted ? c.primary : (denied ? const Color(0xFFB3261E) : c.ink2);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(10)),
      child: Text(label, style: TextStyle(fontFamily: 'Plex', fontSize: 12, color: color)),
    );
  }
}
