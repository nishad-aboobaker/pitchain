import 'package:geolocator/geolocator.dart';

class DistanceCalculator {
  /// Calculates the distance between two points in kilometers.
  static double calculateDistance(
    double startLat,
    double startLong,
    double endLat,
    double endLong,
  ) {
    // Geolocator.distanceBetween returns distance in meters
    double distanceInMeters = Geolocator.distanceBetween(
      startLat,
      startLong,
      endLat,
      endLong,
    );
    return distanceInMeters / 1000;
  }
}
