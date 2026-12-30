import 'dart:math' as math;

/// حساب مواقيت الصلاة والقبلة محليًا، بدون أي خدمة خارجية.
/// الخوارزمية: موضع الشمس (NOAA) — دقة دقيقة تقريبًا.
class PrayerTimes {
  PrayerTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  static const kaabaLat = 21.4225;
  static const kaabaLng = 39.8262;

  /// زاوية الفجر والعشاء حسب الطريقة المختارة.
  static const Map<String, List<double>> methods = {
    'أم القرى': [18.5, 90.0], // العشاء بعد المغرب 90 دقيقة
    'رابطة العالم الإسلامي': [18.0, 17.0],
    'الهيئة المصرية': [19.5, 17.5],
    'جامعة أمريكا الشمالية': [15.0, 15.0],
  };

  static PrayerTimes compute({
    required DateTime date,
    required double lat,
    required double lng,
    String method = 'أم القرى',
    double asrFactor = 1.0,
  }) {
    final angles = methods[method] ?? methods['أم القرى']!;
    final fajrAngle = angles[0];
    final ishaAngle = angles[1];
    final tz = date.timeZoneOffset.inMinutes / 60.0;

    final jd = _julian(date.year, date.month, date.day);
    final sun = _sunPosition(jd + 0.5 - tz / 24.0);

    final dhuhrHours = 12.0 + tz - lng / 15.0 - sun.eqTime / 60.0;
    final decl = sun.declination;

    double hourAngleForAltitude(double altitude) {
      final latR = _rad(lat);
      final dR = _rad(decl);
      final aR = _rad(altitude);
      final cosH = (math.sin(aR) - math.sin(latR) * math.sin(dR)) / (math.cos(latR) * math.cos(dR));
      if (cosH > 1 || cosH < -1) return double.nan;
      return _deg(math.acos(cosH)) / 15.0;
    }

    final sunriseHA = hourAngleForAltitude(-0.833);
    final fajrHA = hourAngleForAltitude(-fajrAngle);
    final asrAlt = _deg(math.atan(1.0 / (asrFactor + math.tan(_rad((lat - decl).abs())))));
    final asrHA = hourAngleForAltitude(asrAlt);

    DateTime at(double hours) {
      if (hours.isNaN || hours.isInfinite) {
        return DateTime(date.year, date.month, date.day, 0, 0);
      }
      final totalMinutes = (hours * 60).round();
      return DateTime(date.year, date.month, date.day).add(Duration(minutes: totalMinutes));
    }

    final maghrib = at(dhuhrHours + sunriseHA);
    DateTime isha;
    if (ishaAngle >= 90) {
      isha = maghrib.add(Duration(minutes: ishaAngle.round()));
    } else {
      isha = at(dhuhrHours + hourAngleForAltitude(-ishaAngle));
    }

    return PrayerTimes(
      fajr: at(dhuhrHours - fajrHA),
      sunrise: at(dhuhrHours - sunriseHA),
      dhuhr: at(dhuhrHours),
      asr: at(dhuhrHours + asrHA),
      maghrib: maghrib,
      isha: isha,
    );
  }

  /// اتجاه القبلة بالدرجات من الشمال الحقيقي (في اتجاه عقارب الساعة).
  static double qiblaBearing(double lat, double lng) {
    final latR = _rad(lat);
    final kaabaR = _rad(kaabaLat);
    final dLng = _rad(kaabaLng - lng);
    final y = math.sin(dLng);
    final x = math.cos(latR) * math.tan(kaabaR) - math.sin(latR) * math.cos(dLng);
    final deg = _deg(math.atan2(y, x));
    return (deg + 360) % 360;
  }

  /// المسافة إلى مكة بالكيلومترات.
  static double distanceToKaaba(double lat, double lng) {
    const r = 6371.0;
    final dLat = _rad(kaabaLat - lat);
    final dLng = _rad(kaabaLng - lng);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(lat)) * math.cos(_rad(kaabaLat)) * math.sin(dLng / 2) * math.sin(dLng / 2);
    return 2 * r * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  /// الصلاة القادمة مع وقتها.
  (String, DateTime) next(DateTime now) {
    final list = <(String, DateTime)>[
      ('الفجر', fajr),
      ('الظهر', dhuhr),
      ('العصر', asr),
      ('المغرب', maghrib),
      ('العشاء', isha),
    ];
    for (final p in list) {
      if (p.$2.isAfter(now)) return p;
    }
    return ('الفجر', fajr.add(const Duration(days: 1)));
  }

  static double _rad(double d) => d * math.pi / 180.0;
  static double _deg(double r) => r * 180.0 / math.pi;

  static double _julian(int y, int m, int d) {
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() + (30.6001 * (m + 1)).floor() + d + b - 1524.5;
  }

  static _Sun _sunPosition(double jd) {
    final t = (jd - 2451545.0) / 36525.0;
    final l0 = (280.46646 + t * (36000.76983 + t * 0.0003032)) % 360.0;
    final m = 357.52911 + t * (35999.05029 - 0.0001537 * t);
    final e = 0.016708634 - t * (0.000042037 + 0.0000001267 * t);
    final c = math.sin(_rad(m)) * (1.914602 - t * (0.004817 + 0.000014 * t)) +
        math.sin(_rad(2 * m)) * (0.019993 - 0.000101 * t) +
        math.sin(_rad(3 * m)) * 0.000289;
    final trueLong = l0 + c;
    final omega = 125.04 - 1934.136 * t;
    final lambda = trueLong - 0.00569 - 0.00478 * math.sin(_rad(omega));
    final seconds = 21.448 - t * (46.815 + t * (0.00059 - t * 0.001813));
    final e0 = 23 + (26 + seconds / 60.0) / 60.0;
    final obliquity = e0 + 0.00256 * math.cos(_rad(omega));
    final declination = _deg(math.asin(math.sin(_rad(obliquity)) * math.sin(_rad(lambda))));
    final y = math.tan(_rad(obliquity / 2)) * math.tan(_rad(obliquity / 2));
    final eqTime = 4 *
        _deg(y * math.sin(2 * _rad(l0)) -
            2 * e * math.sin(_rad(m)) +
            4 * e * y * math.sin(_rad(m)) * math.cos(2 * _rad(l0)) -
            0.5 * y * y * math.sin(4 * _rad(l0)) -
            1.25 * e * e * math.sin(2 * _rad(m)));
    return _Sun(declination, eqTime);
  }
}

class _Sun {
  const _Sun(this.declination, this.eqTime);
  final double declination;
  final double eqTime;
}
