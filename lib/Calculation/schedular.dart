import 'dart:math';
import 'package:geolocator/geolocator.dart';

import 'calc.dart';

class Schedular {
  AngularCalculations angcalc = AngularCalculations();
  Position? currentPosition;
  double? currentInfo;
  Map<String, double> values = {};

  double degreeToRadians(double degrees) {
    return (degrees * pi / 180.0);
  }

  double radToDeg(double rad) => rad * 180.0 / pi;

  Future<double> findTValue(double alpha) async {
    currentInfo = await angcalc.initializeTimezone();
    currentPosition = await angcalc.determineLocation();
    values = angcalc.angularPosition();

    var D = values["D"]!;
    var L = currentPosition!.latitude;

    var num =
        -sin(degreeToRadians(alpha)) -
        sin(degreeToRadians(L)) * sin(degreeToRadians(D));

    var dom = cos(degreeToRadians(L)) * cos(degreeToRadians(D));

    double T_alpha = acos(num / dom);

    return radToDeg(T_alpha) / 15;
  }

  Future<double> findAValue(double alpha) async {
    values = angcalc.angularPosition();
    var D = values["D"]!;
    var L = currentPosition!.latitude;

    var aValue = -radToDeg(
      atan(1 / (alpha + tan(degreeToRadians((L - D).abs())))),
    );

    return await findTValue(aValue);
  }

  Future<Map<String, DateTime>> prayerSchedulerMWL() async {
    currentInfo = await angcalc.initializeTimezone();
    currentPosition = await angcalc.determineLocation();
    values = angcalc.angularPosition();

    // dhuhr is UTC solar noon: 12h - longitude_offset - equation_of_time.
    // Do NOT add timeZoneOffset here; solarToTimeStamp() treats the value
    // as UTC hours and offsets from UTC midnight, so adding the tz offset
    // would shift every prayer time forward by e.g. +5.5 h for IST.

    var dhuhr =
        12 -
        (currentPosition!.longitude) / 15 -
        values["eqt"]!;

    final sunrise = dhuhr - await findTValue(0.833);
    final sunset = dhuhr + await findTValue(0.833);

    final fajr = dhuhr - await findTValue(18);
    final isha = dhuhr + await findTValue(17);
    final maghrib = sunset + (6 / 60);

    final asr = dhuhr + await findAValue(1);
    final now = DateTime.now();
    final utcDate = DateTime.utc(now.year, now.month, now.day);

    final UTCFajr = solarToTimeStamp(fajr, utcDate);
    final UTCSunrise = solarToTimeStamp(sunrise, utcDate);
    final UTCDhuhr = solarToTimeStamp(dhuhr, utcDate);
    final UTCAsr = solarToTimeStamp(asr, utcDate);
    final UTCMaghrib = solarToTimeStamp(maghrib, utcDate);
    final UTCSunset = solarToTimeStamp(sunset, utcDate);
    final UTCIsha = solarToTimeStamp(isha, utcDate);

    return {
      "Fajr": UTCFajr,
      "Sunrise": UTCSunrise,
      "Dhuhr": UTCDhuhr,
      "Asr": UTCAsr,
      "Sunset": UTCSunset,
      "Maghrib": UTCMaghrib,
      "Isha": UTCIsha,
    };
  }

  Future<Map<String, DateTime>> prayerSchedulerKarachi() async {
    currentInfo = await angcalc.initializeTimezone();
    currentPosition = await angcalc.determineLocation();
    values = angcalc.angularPosition();

    // dhuhr is UTC solar noon (same fix as prayerSchedulerMWL).
    var dhuhr =
        12 -
        (currentPosition!.longitude) / 15 -
        values["eqt"]!;

    final sunrise = dhuhr - await findTValue(0.833);
    final sunset = dhuhr + await findTValue(0.833);

    final fajr = dhuhr - await findTValue(18);
    final isha = dhuhr + await findTValue(18);
    final maghrib = sunset + (6 / 60);

    final asr = dhuhr + await findAValue(1);
    final now = DateTime.now();
    final utcDate = DateTime.utc(now.year, now.month, now.day);

    final UTCFajr = solarToTimeStamp(fajr, utcDate);
    final UTCSunrise = solarToTimeStamp(sunrise, utcDate);
    final UTCDhuhr = solarToTimeStamp(dhuhr, utcDate);
    final UTCAsr = solarToTimeStamp(asr, utcDate);
    final UTCMaghrib = solarToTimeStamp(maghrib, utcDate);
    final UTCSunset = solarToTimeStamp(sunset, utcDate);
    final UTCIsha = solarToTimeStamp(isha, utcDate);

    return {
      "Fajr": UTCFajr,
      "Sunrise": UTCSunrise,
      "Dhuhr": UTCDhuhr,
      "Asr": UTCAsr,
      "Sunset": UTCSunset,
      "Maghrib": UTCMaghrib,
      "Isha": UTCIsha,
    };
  }

  DateTime solarToTimeStamp(double raw, DateTime utc) {
    final ms = utc.millisecondsSinceEpoch;
    raw = fixHour(raw);
    final timems = (raw * 3600000).floor();
    return DateTime.fromMillisecondsSinceEpoch(ms + timems, isUtc: true);
  }

  double fixHour(double h) {
    return (h % 24 + 24) % 24;
  }
}
