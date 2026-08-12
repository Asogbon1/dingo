import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:dingo/providers/tracking_provider.dart';
import 'package:dingo/widgets/order_status_timeline.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;
  final LatLng? destinationCoordinates;

  const OrderTrackingScreen({
    super.key,
    required this.orderId,
    this.destinationCoordinates,
  });

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final MapController _mapController = MapController();

  // Default fallback center (Ikeja, Lagos)
  static final LatLng _defaultCenter = LatLng(6.5244, 3.3792);

  // Dynamic destination target coordinates
  late final LatLng _customerDestination;

  @override
  void initState() {
    super.initState();
    _customerDestination = widget.destinationCoordinates ?? const LatLng(6.5350, 3.3900);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final trackingProvider = context.read<TrackingProvider>();

      // Listen for order status updates to show floating SnackBar notifications
      trackingProvider.onStatusAlert = (message, color) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: color,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      };

      // Start listening to driver's real-time coordinates & order status
      trackingProvider.startTracking(widget.orderId);
    });
  }

  @override
  void dispose() {
    context.read<TrackingProvider>().stopTracking();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final tracking = context.watch<TrackingProvider>();

    // Recenter map dynamically whenever a new driver location arrives
    if (tracking.driverLocation != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          _mapController.move(tracking.driverLocation!, 15.0);
        } catch (e) {
          debugPrint("MapController move deferred: $e");
        }
      });
    }

    // Calculate live ETA and distance
    final String etaText = tracking.getETATo(_customerDestination);
    final String distanceText = tracking.getDistanceTo(_customerDestination);

    // Safely format display order ID
    final String displayOrderId = widget.orderId.length > 8
        ? widget.orderId.substring(0, 8)
        : widget.orderId;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBFD),
      appBar: AppBar(
        title: Text("Order #$displayOrderId"),
        backgroundColor: brandPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // 1. OpenStreetMap Layer
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: tracking.driverLocation ?? _customerDestination,
              initialZoom: 15.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.dingo.app',
              ),
              
              // 2. Map Markers (Driver & Delivery Destination)
              MarkerLayer(
                markers: [
                  // Destination Pin
                  Marker(
                    point: _customerDestination,
                    width: 45,
                    height: 45,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                          )
                        ],
                      ),
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),

                  // Driver Location Marker
                  if (tracking.driverLocation != null)
                    Marker(
                      point: tracking.driverLocation!,
                      width: 50,
                      height: 50,
                      child: Transform.rotate(
                        angle: tracking.driverHeading * (3.1415926535897932 / 180),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: brandPurple,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 6,
                              )
                            ],
                          ),
                          child: const Icon(
                            Icons.directions_bike,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),

          // 3. Top Telemetry & Live ETA Overlay
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Column(
              children: [
                // Telemetry Connection Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 8),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        tracking.isLive ? Icons.sensors : Icons.sensors_off,
                        color: tracking.isLive ? Colors.green : Colors.red,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        tracking.isLive
                            ? "Live Telemetry Connected"
                            : "Waiting for Driver Signal...",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // ETA & Distance Banner
                if (tracking.isLive)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 8),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time_filled,
                              color: brandPurple,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              etaText,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          distanceText,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // 4. Bottom Order Status Timeline Widget
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: OrderStatusTimeline(
              currentStatus: tracking.currentStatus,
            ),
          ),
        ],
      ),
    );
  }
}