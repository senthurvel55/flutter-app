import 'package:geolocator/geolocator.dart';

class LocationUtils {

  static Future<bool> isInsideRadius({
    required double officeLat,
    required double officeLng,
    double radiusInMeters = 50,
  }) async {

    // permission check
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    // current location
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    // distance calculation
    double distance = Geolocator.distanceBetween(
      officeLat,
      officeLng,
      position.latitude,
      position.longitude,
    );

    print("Distance => $distance meters");

    return distance <= radiusInMeters;
  }


}

