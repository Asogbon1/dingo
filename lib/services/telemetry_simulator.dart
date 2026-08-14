import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:dingo/main.dart'; // Access global supabase client

class TelemetrySimulator {
  Timer? _timer;

  /// Starts publishing mock driver movement to Supabase every 3 seconds
  void startSimulation({
    required String orderId,
    required String driverId,
    required LatLng startLocation,
    required LatLng endLocation,
    int steps = 20,
  }) {
    stopSimulation();

    int currentStep = 0;
    
    // Calculate actual directional bearing toward destination in degrees
    final double bearing = _calculateBearing(startLocation, endLocation);

    _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      if (currentStep > steps) {
        stopSimulation();
        debugPrint("Simulation finished: Driver reached target location.");
        return;
      }

      // Linear interpolation between start and destination coordinates
      final double progress = currentStep / steps;
      final double lat = startLocation.latitude +
          (endLocation.latitude - startLocation.latitude) * progress;
      final double lng = startLocation.longitude +
          (endLocation.longitude - startLocation.longitude) * progress;

      currentStep++;

      try {
        await supabase.from('delivery_tracking').upsert({
          'order_id': orderId,
          'driver_id': driverId,
          'latitude': lat,
          'longitude': lng,
          'heading': bearing,
          'updated_at': DateTime.now().toIso8601String(),
        }, onConflict: 'order_id');

        debugPrint("Telemetry step ${currentStep - 1}/$steps pushed: ($lat, $lng)");
      } catch (e) {
        debugPrint("Telemetry push error: $e");
      }
    });
  }

  /// Calculates real bearing angle (0°-360°) from start to target coordinates
  double _calculateBearing(LatLng start, LatLng end) {
    final double startLat = start.latitudeInRad;
    final double startLng = start.longitudeInRad;
    final double endLat = end.latitudeInRad;
    final double endLng = end.longitudeInRad;

    final double dLng = endLng - startLng;
    final double y = math.sin(dLng) * math.cos(endLat);
    final double x = math.cos(startLat) * math.sin(endLat) -
        math.sin(startLat) * math.cos(endLat) * math.cos(dLng);

    final double bearing = math.atan2(y, x);
    return (bearing * (180 / math.pi) + 360) % 360;
  }

  void stopSimulation() {
    _timer?.cancel();
    _timer = null;
  }
}