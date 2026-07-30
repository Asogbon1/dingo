// lib/utils/telemetry_utils.dart

import 'package:latlong2/latlong.dart';

class TelemetryUtils {
  static const Distance _distanceCalculator = Distance();

  /// Calculate distance in Kilometers or Meters
  static String calculateDistance(LatLng driver, LatLng destination) {
    final double meters = _distanceCalculator(driver, destination);
    if (meters < 1000) {
      return "${meters.round()} m";
    }
    return "${(meters / 1000).toStringAsFixed(1)} km";
  }

  /// Estimate remaining travel time in minutes (assumes avg speed of 25 km/h)
  static String calculateETA(LatLng driver, LatLng destination) {
    final double meters = _distanceCalculator(driver, destination);
    final double speedMetersPerMinute = (25 * 1000) / 60; // 25 km/h in meters/min
    final int minutes = (meters / speedMetersPerMinute).ceil();

    if (minutes <= 1) return "Arriving now";
    return "$minutes mins away";
  }
}