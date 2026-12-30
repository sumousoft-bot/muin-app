import 'package:flutter/material.dart';

/// لغات الواجهة. العربية والإنجليزية جاهزتان، والباقي يُضاف نصّه بعد تثبيت الواجهة.
enum Lang { ar, en, id, ms, ur, bn, tr, fr, fa }

class LangInfo {
  const LangInfo(this.lang, this.code, this.native, {this.rtl = false, this.ready = false});
  final Lang lang;
  final String code;
  final String native;
  final bool rtl;
  final bool ready;
}

const List<LangInfo> kLanguages = [
  LangInfo(Lang.ar, 'ar', 'العربية', rtl: true, ready: true),
  LangInfo(Lang.en, 'en', 'English', ready: true),
  LangInfo(Lang.id, 'id', 'Indonesia'),
  LangInfo(Lang.ms, 'ms', 'Melayu'),
  LangInfo(Lang.ur, 'ur', 'اردو', rtl: true),
  LangInfo(Lang.bn, 'bn', 'বাংলা'),
  LangInfo(Lang.tr, 'tr', 'Türkçe'),
  LangInfo(Lang.fr, 'fr', 'Français'),
  LangInfo(Lang.fa, 'fa', 'فارسی', rtl: true),
];

/// صف نص: [عربي، إنجليزي، إندونيسي، ملايوي، أردي، بنغالي، تركي، فرنسي، فارسي].
/// الخانة الفارغة تعني «لم تُترجم بعد» فيُستعمل الإنجليزي.
List<String?> _r(String ar, String en) => [ar, en, null, null, null, null, null, null, null];

final Map<String, List<String?>> _strings = {
  'app_name': _r('مُعين', "Mu'een"),
  'tab_home': _r('الرئيسية', 'Home'),
  'tab_quran': _r('المصحف', 'Mushaf'),
  'tab_adhkar': _r('الأذكار', 'Adhkar'),
  'tab_qibla': _r('القبلة', 'Qibla'),
  'tab_more': _r('المزيد', 'More'),
  'soon': _r('قريبًا في تحديث قادم', 'Coming in a later update'),
  'done': _r('تم', 'Done'),
  'no_results': _r('لا نتائج', 'No results'),
  'search': _r('بحث', 'Search'),

  'fajr': _r('الفجر', 'Fajr'),
  'sunrise': _r('الشروق', 'Sunrise'),
  'dhuhr': _r('الظهر', 'Dhuhr'),
  'asr': _r('العصر', 'Asr'),
  'maghrib': _r('المغرب', 'Maghrib'),
  'isha': _r('العشاء', 'Isha'),
  'ah': _r('هـ', 'AH'),
  'pm': _r('م', 'PM'),
  'mushaf_title': _r('المصحف', 'Mushaf'),
  'index': _r('الفهرس', 'Index'),
  'close': _r('إغلاق', 'Close'),
  'source': _r('المصدر', 'Source'),
  'next_prayer': _r('الصلاة القادمة', 'Next prayer'),
  'remaining': _r('متبقٍ {t}', '{t} left'),
  'iqama': _r('الإقامة {t}', 'Iqama {t}'),
  'dur_1h_m': _r('ساعة و{m} دقيقة', '1h {m}m'),
  'dur_h_m': _r('{h} ساعة و{m} دقيقة', '{h}h {m}m'),
  'dur_m': _r('{m} دقيقة', '{m}m'),
  'services': _r('خدماتك', 'Your services'),
  'all': _r('الكل', 'All'),
  'wird_today': _r('ورد اليوم', "Today's wird"),
  'wird_of': _r('من {n} صفحات', 'of {n} pages'),
  'tasbih_today': _r('سبحة اليوم', "Today's tasbih"),
  'tasbiha': _r('تسبيحة', 'tasbih'),
  'prohibited_now': _r('وقت نهي الآن', 'Prohibited time now'),
  'between_times': _r('بين {a} و {b}', 'Between {a} and {b}'),

  'svc_adhkar': _r('الأذكار', 'Adhkar'),
  'svc_hisn': _r('حصن المسلم', 'Hisn al-Muslim'),
  'svc_mushaf': _r('المصحف', 'Mushaf'),
  'svc_qibla': _r('القبلة', 'Qibla'),
  'svc_times': _r('مواقيت الصلاة', 'Prayer times'),
  'svc_tasbih': _r('السبحة', 'Tasbih'),
  'svc_hijri': _r('التقويم الهجري', 'Hijri calendar'),
  'svc_fawaid': _r('الفوائد', 'Fawaid'),

  'hisn_title': _r('حصن المسلم', 'Hisn al-Muslim'),
  'hisn_sub': _r('{s} بابًا · {i} ذكرًا بأدلّتها', '{s} chapters · {i} adhkar with sources'),
  'search_hint': _r('ابحث في الأذكار أو الأبواب', 'Search adhkar or chapters'),
  'section_meta': _r('{i} ذكرًا · {d} مكتمل', '{i} adhkar · {d} done'),
  'once': _r('مرة واحدة', 'Once'),
  'of_n': _r('{t} من {n}', '{t} of {n}'),

  'tasbih_title': _r('السبحة', 'Tasbih'),
  'counter_tab': _r('العداد', 'Counter'),
  'adhkar_tab': _r('الأذكار', 'Adhkar'),
  'of_word': _r('من', 'of'),
  'reset_word': _r('إعادة', 'Reset'),
  'virtue_title': _r('فضل الذكر', 'Virtue of the dhikr'),
  'tasbih_target': _r('الهدف', 'Target'),
  'tasbih_rounds': _r('الدورات', 'Rounds'),
  'tasbih_reset': _r('تصفير', 'Reset'),
  'tasbih_other': _r('أذكار أخرى', 'Other adhkar'),

  'qibla_title': _r('القبلة', 'Qibla'),
  'qibla_bearing': _r('زاوية القبلة', 'Qibla angle'),
  'qibla_distance': _r('المسافة إلى مكة', 'Distance to Makkah'),
  'qibla_km': _r('كم', 'km'),
  'qibla_aligned': _r('أنت على القبلة', 'You are facing the Qibla'),
  'qibla_turn_right': _r('أدر الجوال يمينًا {d}°', 'Turn the phone right {d}°'),
  'qibla_turn_left': _r('أدر الجوال يسارًا {d}°', 'Turn the phone left {d}°'),
  'qibla_no_sensor': _r('الجهاز لا يوفّر حساس البوصلة', 'This device has no compass sensor'),

  'board_title': _r('لوحة المسجد', 'Mosque board'),
  'mosque_local': _r('مسجد الحي', 'Neighborhood mosque'),
  'remaining_adhan': _r('متبقٍ على الأذان', 'Time to adhan'),
  'adhan': _r('الأذان', 'Adhan'),
  'iqama_word': _r('الإقامة', 'Iqama'),
  'board_dua': _r('اللهم اجعلنا من المقيمين للصلاة', 'O Allah, make us among those who establish prayer'),
  'haramain': _r('تلاوات الحرمين', 'Haram recitations'),
  'makkah': _r('الحرم المكي', 'Makkah'),
  'live_recitation': _r('بث مباشر · تلاوة', 'Live · recitation'),
  'audio_unavailable': _r('الصوت غير متاح في هذه النسخة', "Audio isn't available in this build"),
  'audio_note': _r('ننتظر إذنًا مكتوبًا من تسجيلات الحرمين قبل إضافة البث. لن نضع صوتًا من مصدر غير مرخّص.',
      'We are waiting for written permission from the Haram recordings before adding the stream. We will not use audio from an unlicensed source.'),
  'back': _r('العودة', 'Back'),
  'permissions_title': _r('الأذونات', 'Permissions'),
  'perm_location': _r('الموقع', 'Location'),
  'perm_location_why': _r('لحساب مواقيت الصلاة واتجاه القبلة. لا يعمل في الخلفية.', 'For prayer times and the qibla direction. Not used in the background.'),
  'perm_notif': _r('الإشعارات', 'Notifications'),
  'perm_notif_why': _r('ليصل تنبيه الأذان في وقته.', 'So the adhan alert arrives on time.'),
  'perm_exact': _r('المنبه الدقيق', 'Exact alarm'),
  'perm_exact_why': _r('بدونه قد يتأخر الأذان دقائق.', 'Without it the adhan may be a few minutes late.'),
  'perm_battery': _r('استثناء البطارية', 'Battery exemption'),
  'perm_battery_why': _r('حتى لا يوقف النظام التطبيق.', 'So the system does not stop the app.'),
  'perm_note': _r('مُعين لا يطلب إلا ما يحتاجه. يمكنك سحب أي إذن من إعدادات الجهاز في أي وقت، والتطبيق يظل يعمل.',
      "Mu'een asks only for what it needs. You can withdraw any permission from the device settings at any time, and the app keeps working."),
  'perm_open': _r('افتح إعدادات التطبيق', 'Open app settings'),
  'perm_recheck': _r('أعد الفحص', 'Check again'),
  'allowed': _r('مسموح', 'Allowed'),
  'denied': _r('مرفوض', 'Denied'),
  'locked': _r('مقفل', 'Blocked'),
  'adhan_of': _r('أذان {p}', 'Adhan {p}'),
  'adhan_now': _r('حان الآن وقت صلاة {p}', 'It is time for {p} prayer'),
  'iqama_at': _r('الإقامة {t}', 'Iqama {t}'),
  'next_at': _r('التالية {p} {t}', 'Next {p} {t}'),
  'pray_now': _r('صلِّ الآن', 'Pray now'),
  'am': _r('ص', 'AM'),
  'more_title': _r('المزيد', 'More'),
  'appearance': _r('المظهر', 'Appearance'),
  'theme_system': _r('النظام', 'System'),
  'theme_light': _r('فاتح', 'Light'),
  'theme_dark': _r('داكن', 'Dark'),
  'language': _r('اللغة', 'Language'),
  'language_soon': _r('تُضاف هذه اللغة بعد تثبيت نصوص الواجهة', 'This language is added once the UI text settles'),
};

class S {
  static Lang lang = Lang.ar;

  static bool get isAr => lang == Lang.ar;

  static LangInfo get info => kLanguages.firstWhere((l) => l.lang == lang, orElse: () => kLanguages.first);

  static Lang langFromCode(String code) =>
      kLanguages.firstWhere((l) => l.code == code, orElse: () => kLanguages.first).lang;

  static String t(String key) {
    final row = _strings[key];
    if (row == null) return key;
    final i = lang.index;
    final v = (i < row.length ? row[i] : null) ?? row[Lang.en.index] ?? row[Lang.ar.index];
    return v ?? key;
  }

  /// نص فيه {placeholders}.
  static String f(String key, Map<String, String> values) {
    var out = t(key);
    values.forEach((k, v) => out = out.replaceAll('{$k}', v));
    return out;
  }

  /// اسم الصلاة بالعربية ← مترجم حسب اللغة.
  static String prayer(String ar) => switch (ar) {
        'الفجر' => t('fajr'),
        'الشروق' => t('sunrise'),
        'الظهر' => t('dhuhr'),
        'العصر' => t('asr'),
        'المغرب' => t('maghrib'),
        'العشاء' => t('isha'),
        _ => ar,
      };

  static Locale get locale => Locale(info.code);
  static TextDirection get direction => info.rtl ? TextDirection.rtl : TextDirection.ltr;
}
