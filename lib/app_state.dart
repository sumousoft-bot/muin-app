import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/adhan_scheduler.dart';

/// حالة التطبيق المشتركة: الإعدادات، الموقع، المظهر، عدّاد السبحة.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  static const defaultLat = 15.3694; // صنعاء، تُستبدل بموقع الجهاز
  static const defaultLng = 44.1910;

  ThemeMode themeMode = ThemeMode.system;
  /// لغة الواجهة: 'ar' أو 'en'.
  String language = 'ar';

  /// لون التطبيق الأساسي (مفتاح من AppColors.presets).
  String accent = 'blue';
  bool onboarded = false;
  double lat = defaultLat;
  double lng = defaultLng;
  bool hasLocation = false;
  String city = 'صنعاء';
  String method = 'أم القرى';
  int tasbihCount = 0;
  int tasbihRounds = 0;
  int tasbihTarget = 33;
  bool notificationsGranted = false;
  bool exactAlarmGranted = false;

  /// ورد اليوم: صفحات القرآن التي فُتحت اليوم، وهدف الصفحات.
  int wirdTarget = 4;
  Set<int> wirdPages = <int>{};
  String wirdDay = '';
  int lastQuranPage = 1;

  /// دقائق الإقامة لكل صلاة بعد الأذان.
  Map<String, int> iqama = {
    'الفجر': 18,
    'الظهر': 12,
    'العصر': 12,
    'المغرب': 5,
    'العشاء': 12,
  };

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    onboarded = p.getBool('onboarded') ?? false;
    final mode = p.getString('themeMode');
    themeMode = switch (mode) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
    language = p.getString('language') ?? 'ar';
    accent = p.getString('accent') ?? 'blue';
    lat = p.getDouble('lat') ?? defaultLat;
    lng = p.getDouble('lng') ?? defaultLng;
    hasLocation = p.getBool('hasLocation') ?? false;
    city = p.getString('city') ?? 'صنعاء';
    method = p.getString('method') ?? 'أم القرى';
    tasbihCount = p.getInt('tasbihCount') ?? 0;
    tasbihRounds = p.getInt('tasbihRounds') ?? 0;
    tasbihTarget = p.getInt('tasbihTarget') ?? 33;
    for (final k in iqama.keys.toList()) {
      iqama[k] = p.getInt('iqama_$k') ?? iqama[k]!;
    }
    wirdTarget = p.getInt('wirdTarget') ?? 4;
    lastQuranPage = p.getInt('lastQuranPage') ?? 1;
    wirdDay = p.getString('wirdDay') ?? '';
    wirdPages = (p.getStringList('wirdPages') ?? const <String>[]).map(int.tryParse).whereType<int>().toSet();
    _rollWirdDay();
    notifyListeners();
  }

  Future<void> _save(Future<void> Function(SharedPreferences) fn) async {
    final p = await SharedPreferences.getInstance();
    await fn(p);
    notifyListeners();
  }

  void setAccent(String id) {
    if (accent == id) return;
    accent = id;
    notifyListeners();
    _save((p) => p.setString('accent', id));
  }

  void setLanguage(String code) {
    if (language == code) return;
    language = code;
    notifyListeners();
    _save((p) => p.setString('language', code));
  }

  void setTheme(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
    _save((p) => p.setString('themeMode', mode.name));
  }

  void setOnboarded() {
    onboarded = true;
    notifyListeners();
    _save((p) => p.setBool('onboarded', true));
  }

  void resetOnboarding() {
    onboarded = false;
    notifyListeners();
    _save((p) => p.setBool('onboarded', false));
  }

  void setCity(String name) {
    city = name;
    notifyListeners();
    _save((p) => p.setString('city', name));
  }

  void setLocation(double newLat, double newLng, {String? newCity}) {
    lat = newLat;
    lng = newLng;
    hasLocation = true;
    if (newCity != null) city = newCity;
    notifyListeners();
    _save((p) async {
      await p.setDouble('lat', newLat);
      await p.setDouble('lng', newLng);
      await p.setBool('hasLocation', true);
      if (newCity != null) await p.setString('city', newCity);
    });
    AdhanScheduler.instance.rescheduleAll();
  }

  void setMethod(String m) {
    method = m;
    notifyListeners();
    _save((p) => p.setString('method', m));
    AdhanScheduler.instance.rescheduleAll();
  }

  void setTasbihTarget(int target) {
    tasbihTarget = target;
    notifyListeners();
    _save((p) => p.setInt('tasbihTarget', target));
  }

  void setIqama(String prayer, int minutes) {
    iqama[prayer] = minutes;
    notifyListeners();
    _save((p) => p.setInt('iqama_$prayer', minutes));
    AdhanScheduler.instance.rescheduleAll();
  }

  /// يصفّر ورد اليوم إذا تغيّر التاريخ.
  void _rollWirdDay() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (wirdDay != today) {
      wirdDay = today;
      wirdPages = <int>{};
    }
  }

  void markPageRead(int page) {
    _rollWirdDay();
    if (!wirdPages.add(page)) return;
    notifyListeners();
    _save((p) async {
      await p.setString('wirdDay', wirdDay);
      await p.setStringList('wirdPages', wirdPages.map((e) => '$e').toList());
    });
  }

  void setLastQuranPage(int page) {
    lastQuranPage = page;
    notifyListeners();
    _save((p) => p.setInt('lastQuranPage', page));
  }

  void setWirdTarget(int pages) {
    wirdTarget = pages;
    notifyListeners();
    _save((p) => p.setInt('wirdTarget', pages));
  }

  void bumpTasbih() {
    tasbihCount++;
    if (tasbihCount >= tasbihTarget) {
      tasbihCount = 0;
      tasbihRounds++;
    }
    notifyListeners();
    _save((p) async {
      await p.setInt('tasbihCount', tasbihCount);
      await p.setInt('tasbihRounds', tasbihRounds);
    });
  }

  void resetTasbih() {
    tasbihCount = 0;
    tasbihRounds = 0;
    notifyListeners();
    _save((p) async {
      await p.setInt('tasbihCount', 0);
      await p.setInt('tasbihRounds', 0);
    });
  }
}
