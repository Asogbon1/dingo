import 'dart:async';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:dingo/main.dart'; // Access global supabase client

class TrackingProvider with ChangeNotifier {
  StreamSubscription<List<Map<String, dynamic>>>? _trackingSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _orderSubscription;

  LatLng? _driverLocation;
  double _driverHeading = 0.0;
  bool _isLive = false;
  bool _isDisposed = false;
  String _currentStatus = 'Preparing';

  // Distance calculator helper
  final Distance _distanceCalculator = const Distance();

  // Callback to emit toast/alert events to the UI
  void Function(String message, Color color)? onStatusAlert;

  LatLng? get driverLocation => _driverLocation;
  double get driverHeading => _driverHeading;
  bool get isLive => _isLive;
  String get currentStatus => _currentStatus;

  /// Safe notify listeners wrapper to prevent calling after disposal
  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  /// Start listening to real-time driver telemetry AND order status updates
  void startTracking(String orderId) {
    // Cancel any active streams before binding a new order
    stopTracking();

    // 1. Telemetry Stream (Location & Heading)
    _trackingSubscription = supabase
        .from('delivery_tracking')
        .stream(primaryKey: ['id'])
        .eq('order_id', orderId)
        .listen(
          (List<Map<String, dynamic>> data) {
            if (data.isNotEmpty) {
              final latest = data.first;
              final double lat = (latest['latitude'] as num).toDouble();
              final double lng = (latest['longitude'] as num).toDouble();
              final double heading =
                  (latest['heading'] as num?)?.toDouble() ?? 0.0;

              _driverLocation = LatLng(lat, lng);
              _driverHeading = heading;
              _isLive = true;

              notifyListeners();
            }
          },
          onError: (error) {
            debugPrint("Telemetry stream error: $error");
            _isLive = false;
            notifyListeners();
          },
        );

    // 2. Order Status Stream (Real-Time Updates & Toasts)
    _orderSubscription = supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('id', orderId)
        .listen(
          (List<Map<String, dynamic>> data) {
            if (data.isNotEmpty) {
              final String newStatus = data.first['status'] ?? 'Preparing';

              // Emit alert if status changed
              if (_currentStatus != newStatus) {
                _currentStatus = newStatus;
                notifyListeners();

                if (onStatusAlert != null) {
                  onStatusAlert!(
                    "Order Status: $newStatus",
                    const Color(0xFF8B68F0),
                  );
                }
              }
            }
          },
          onError: (error) {
            debugPrint("Order status stream error: $error");
          },
        );
  }

  /// Calculates distance in meters or kilometers
  String getDistanceTo(LatLng destination) {
    if (_driverLocation == null) return "Calculating...";
    final double meters = _distanceCalculator(_driverLocation!, destination);
    if (meters < 1000) {
      return "${meters.round()} m";
    }
    return "${(meters / 1000).toStringAsFixed(1)} km";
  }

  /// Calculates estimated time remaining based on average speed (25 km/h)
  String getETATo(LatLng destination) {
    if (_driverLocation == null) return "Calculating ETA...";
    final double meters = _distanceCalculator(_driverLocation!, destination);

    // 25 km/h = ~416.6 meters per minute
    final double speedMetersPerMinute = (25 * 1000) / 60;
    final int minutes = (meters / speedMetersPerMinute).ceil();

    if (minutes <= 1) return "Arriving now";
    return "$minutes mins away";
  }

  /// Stop listening when leaving the screen or ending tracking
  void stopTracking() {
    _trackingSubscription?.cancel();
    _trackingSubscription = null;

    _orderSubscription?.cancel();
    _orderSubscription = null;

    _isLive = false;
  }

  @override
  void dispose() {
    _isDisposed = true;
    onStatusAlert = null;
    stopTracking();
    super.dispose();
  }
}