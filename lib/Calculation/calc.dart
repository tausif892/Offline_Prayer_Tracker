import 'package:geolocator/geolocator.dart';
import 'dart:math';

class AngularCalculations {
  double degToRad(double deg) => deg * pi / 180.0;
  double radToDeg(double rad) => rad * 180.0 / pi;

  Future<double> initializeTimezone() async {
    final TimeZoneOffset = DateTime.now().timeZoneOffset;
    return TimeZoneOffset.inMinutes / 60;
  }

  Future<Position>? determineLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      return Future.error('Location services are disabled');
    }

    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Location permissions are denied forever, we cannot request permissions',
      );
    }

    return await Geolocator.getCurrentPosition();
  }

  double julianDate() {
    final time = DateTime.now();

    var Y = time.year;
    var M = time.month;
    var D =
        time.day + time.hour / 24 + time.minute / 1440 + time.second / 86400;

    if (M <= 2) {
      Y -= 1;
      M += 12;
    }

    var A = (Y / 100);
    var B = 2 - A + (A / 4);

    var JD = (365.25 * (Y + 4716)) + (30.6001 * (M + 1)) + D + B - 1524.3;

    return JD;
  }

  Map<String, double> angularPosition() {
    var jd = julianDate();

    // d tells how many days have passes since J2000 epoch (for astronomical calculations)
    var d = jd - 2451545.0;

    //g is called mean anomaly, and tells where Earth is in the Sun's orbit
    var g = 357.529 + 0.98560028 * d;

    //This is mean longitude, and tells the Sun's position if the orbit were perfectly circular
    var q = 280.459 + 0.98564736 * d;

    q = (q % 360 + 360) % 360;

    //This "corrects" the Earth's orbit, adjusting to a circular orbit rather than en eliptical onne
    var L = q + 1.915 * sin(degToRad(g)) + 0.020 * sin(2 * degToRad(g));

    L = (L % 360 + 360) % 360;

    // This is the tilt of the Earth's axis
    var e = 23.439 - 0.00000036 * d;

    // This converts the Sun's position into equatorial co-ordinates
    var RA = radToDeg(
      atan2(cos(degToRad(e)) * sin(degToRad(L)), cos(degToRad(L))),
    );

    RA = (RA % 360 + 360) % 360;
    //Since the Earth rotates 360deg in 24 hours, it rotates 15deg in 1 hour. RA is simply the angles in terms of hours.
    RA = RA / 15;

    // It tells us how far South or North is from the Earth's celestial equator
    var D = radToDeg(asin(sin(degToRad(e)) * sin(degToRad(L))));

    // Relation between Solar time and Earth time.
    var eqt = q / 15 - RA;

    Map<String, double> values = {"D": D, "L": L, "eqt": eqt};

    return values;
  }
}
