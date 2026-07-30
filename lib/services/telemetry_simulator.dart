import 'dart:async';
import 'package:flutter/material.dart';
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

      // Simple heading angle calculation
      final double heading = (progress * 360) % 360;

      try {
        await supabase.from('delivery_tracking').upsert({
          'order_id': orderId,
          'driver_id': driverId,
          'latitude': lat,
          'longitude': lng,
          'heading': heading,
          'updated_at': DateTime.now().toIso8601String(),
        });

        debugPrint("Telemetry step $currentStep/$steps pushed: ($lat, $lng)");
      } catch (e) {
        debugPrint("Telemetry push error: $e");
      }

      currentStep++;
    });
  }

  void stopSimulation() {
    _timer?.cancel();
    _timer = null;
  }
}