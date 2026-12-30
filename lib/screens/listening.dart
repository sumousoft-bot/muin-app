import 'package:flutter/material.dart';

import '../l10n.dart';
import '../theme.dart';
import '../widgets.dart';

/// مشغّل تلاوات الحرمين — الشكل جاهز، والصوت ينتظر إذن التسجيلات.
class ListeningScreen extends StatefulWidget {
  const ListeningScreen({super.key});

  @override
  State<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends State<ListeningScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _wave =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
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
        title: Text(S.t('haramain'),
            style: TextStyle(fontFamily: 'Plex', fontSize: 19, fontWeight: FontWeight.w600, color: c.ink)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          SizedBox(
            width: 280,
            height: 340,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(280, 340),
                  painter: ArchPainter(color: c.gold, fill: c.tint, strokeWidth: 1.6),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                          color: c.card, shape: BoxShape.circle, border: Border.all(color: c.gold)),
                      child: Icon(Icons.mosque_outlined, size: 34, color: c.accent),
                    ),
                    const SizedBox(height: 14),
                    Text(S.t('makkah'),
                        style: TextStyle(
                            fontFamily: 'Plex', fontSize: 18, fontWeight: FontWeight.w600, color: c.ink)),
                    const SizedBox(height: 4),
                    Text(S.t('live_recitation'),
                        style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, color: c.ink2)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AnimatedBuilder(
            animation: _wave,
            builder: (context, _) {
              return Opacity(
                opacity: 0.35,
                child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(21, (i) {
                  final h = 10 + ((i % 7) + 1) * 4.0 * (0.4 + _wave.value * 0.6);
                  return Container(
                    width: 3.5,
                    height: h,
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    decoration: BoxDecoration(
                      color: i % 3 == 0 ? c.gold : c.primary.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                }),
              ));
            },
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.screen),
            child: MuinCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Text(S.t('audio_unavailable'),
                      style: TextStyle(
                          fontFamily: 'Plex',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: c.ink)),
                  const SizedBox(height: 6),
                  Text(
                      S.t('audio_note'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'Plex', fontSize: 12.5, height: 1.8, color: c.ink2)),
                ],
              ),
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.screen, 0, Insets.screen, 20),
            child: GhostButton(S.t('back'), icon: Icons.arrow_back, onPressed: () => Navigator.of(context).pop()),
          ),
        ],
      ),
    );
  }
}
