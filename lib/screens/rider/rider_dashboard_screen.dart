import 'dart:async';
import 'package:flutter/material.dart';
import 'package:dingo/main.dart'; // Access global supabase client
import 'package:dingo/screens/auth/loginscreen.dart';
import 'package:geolocator/geolocator.dart'; // Make sure geolocator package is added to pubspec.yaml

class RiderDashboardScreen extends StatefulWidget {
  const RiderDashboardScreen({super.key});

  @override
  State<RiderDashboardScreen> createState() => _RiderDashboardScreenState();
}

class _RiderDashboardScreenState extends State<RiderDashboardScreen> {
  bool _isOnline = false;
  bool _isLoading = true;
  List<Map<String, dynamic>> _assignedOrders = [];
  String? _riderId;

  // Stream subscription for active telemetry broadcasting
  StreamSubscription<Position>? _positionStreamSubscription;
  String? _activeTelemetryOrderId;

  @override
  void initState() {
    super.initState();
    _fetchRiderProfileAndOrders();
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    super.dispose();
  }

  Future<void> _fetchRiderProfileAndOrders() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    _riderId = user.id;

    try {
      // 1. Fetch rider online status profile
      final riderRes = await supabase
          .from('delivery_riders')
          .select('is_online')
          .eq('id', _riderId!)
          .maybeSingle();

      if (riderRes != null) {
        setState(() {
          _isOnline = riderRes['is_online'] ?? false;
        });
      }

      // 2. Fetch orders assigned to this rider
      await _fetchAssignedOrders();
    } catch (e) {
      debugPrint("Error fetching rider data: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchAssignedOrders() async {
    if (_riderId == null) return;

    try {
      final ordersRes = await supabase
          .from('orders')
          .select('*, restaurants(name, address), order_items(*)')
          .eq('rider_id', _riderId!)
          .order('created_at', ascending: false);

      setState(() {
        _assignedOrders = List<Map<String, dynamic>>.from(ordersRes);
        _isLoading = false;
      });

      // Check if any fetched order is currently out for delivery, and resume tracking if needed
      for (var order in _assignedOrders) {
        if (order['status'] == 'Out for Delivery' && _positionStreamSubscription == null) {
          _startBroadcastingRiderLocation(order['id'].toString());
          break;
        }
      }
    } catch (e) {
      debugPrint("Error fetching assigned orders: $e");
      setState(() => _isLoading = false);
    }
  }

  // Start broadcasting live GPS coordinates to Supabase delivery_tracking table
  void _startBroadcastingRiderLocation(String orderId) {
    if (_activeTelemetryOrderId == orderId && _positionStreamSubscription != null) {
      return; // Already tracking this order
    }

    _positionStreamSubscription?.cancel();
    _activeTelemetryOrderId = orderId;

    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5, // Update every 5 meters moved
      ),
    ).listen((Position position) async {
      try {
        await supabase.from('delivery_tracking').upsert({
          'order_id': orderId,
          'rider_id': _riderId,
          'latitude': position.latitude,
          'longitude': position.longitude,
          'heading': position.heading,
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        debugPrint("Error pushing rider telemetry: $e");
      }
    }, onError: (error) {
      debugPrint("Position stream error: $error");
    });
  }

  // Stop broadcasting telemetry when order completes
  void _stopBroadcastingRiderLocation() {
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
    _activeTelemetryOrderId = null;
  }

  // Toggle Rider Online/Offline & Broadcast Location
  Future<void> _toggleOnlineStatus(bool value) async {
    if (_riderId == null) return;

    setState(() => _isOnline = value);

    try {
      Position? position;
      if (value) {
        // Request GPS permission and fetch current position
        LocationPermission permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          setState(() => _isOnline = false);
          return;
        }
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
      } else {
        // Stop telemetry if going offline
        _stopBroadcastingRiderLocation();
      }

      // Update Supabase with online status and live coordinates
      await supabase.from('delivery_riders').update({
        'is_online': value,
        if (position != null) 'current_lat': position.latitude,
        if (position != null) 'current_lng': position.longitude,
      }).eq('id', _riderId!);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(value ? "You are now Online & Ready" : "You are Offline"),
          backgroundColor: value ? Colors.green : Colors.grey,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      debugPrint("Error toggling status: $e");
    }
  }

  // Update order delivery progress status
  Future<void> _updateDeliveryStatus(String orderId, String newStatus) async {
    try {
      await supabase
          .from('orders')
          .update({'status': newStatus})
          .eq('id', orderId);

      if (newStatus == 'Out for Delivery') {
        _startBroadcastingRiderLocation(orderId);
      } else if (newStatus == 'Delivered') {
        _stopBroadcastingRiderLocation();
      }

      await _fetchAssignedOrders();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Order status updated to: $newStatus"),
          backgroundColor: const Color(0xFF8B68F0),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      debugPrint("Error updating delivery status: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? Theme.of(context).scaffoldBackgroundColor : brandPurple,
        title: Text(
          "Rider Dashboard",
          style: TextStyle(
            color: isDark ? brandPurple : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Online/Offline Switch
          Row(
            children: [
              Text(
                _isOnline ? "Online" : "Offline",
                style: TextStyle(
                  color: _isOnline ? Colors.green : Colors.white60,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              Switch(
                value: _isOnline,
                activeColor: Colors.green,
                onChanged: _toggleOnlineStatus,
              ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.logout, color: isDark ? brandPurple : Colors.white),
            onPressed: () async {
              _stopBroadcastingRiderLocation();
              await supabase.auth.signOut();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: brandPurple))
          : _assignedOrders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.delivery_dining, size: 64, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(
                        _isOnline
                            ? "Waiting for incoming dispatches..."
                            : "Go online to start receiving orders.",
                        style: TextStyle(
                          color: isDark ? Colors.white60 : Colors.grey,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _assignedOrders.length,
                  itemBuilder: (context, index) {
                    final order = _assignedOrders[index];
                    final status = order['status'] ?? 'Assigned';
                    final restaurant = order['restaurants'] ?? {};
                    final items = order['order_items'] as List? ?? [];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1B1428) : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: isDark ? Border.all(color: Colors.white24) : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Delivery #${order['id'].toString().substring(0, 8)}",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: brandPurple.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  status,
                                  style: const TextStyle(
                                    color: brandPurple,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Restaurant: ${restaurant['name'] ?? 'Kitchen'}",
                            style: TextStyle(
                              color: isDark ? Colors.white70 : Colors.black54,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Divider(height: 20, color: isDark ? Colors.white24 : Colors.grey.shade200),
                          ...items.map(
                            (i) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2.0),
                              child: Text(
                                "${i['quantity']}x ${i['product_name'] ?? 'Food Item'}",
                                style: TextStyle(color: isDark ? Colors.white60 : Colors.black87),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (status == 'Ready for Pickup')
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: brandPurple),
                                  onPressed: () => _updateDeliveryStatus(
                                    order['id'].toString(),
                                    'Out for Delivery',
                                  ),
                                  child: const Text("Picked Up", style: TextStyle(color: Colors.white)),
                                ),
                              if (status == 'Out for Delivery')
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                  onPressed: () => _updateDeliveryStatus(
                                    order['id'].toString(),
                                    'Delivered',
                                  ),
                                  child: const Text("Mark Delivered", style: TextStyle(color: Colors.white)),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}