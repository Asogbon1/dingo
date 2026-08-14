import 'dart:async';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:dingo/main.dart'; // Access global supabase client
import '../models/cart_item.dart';
import '../models/food_item.dart';
import '../services/telemetry_simulator.dart';

class OrderItem {
  final String id;
  final List<CartItem> items;
  final double totalAmount;
  final DateTime dateTime;
  String status;

  OrderItem({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.dateTime,
    this.status = 'Preparing',
  });
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];
  List<OrderItem> _orders = [];
  Timer? _statusTimer;
  bool _isDisposed = false;

  CartProvider() {
    // 1. Fetch user's persistent orders on startup
    fetchUserOrders();

    // 2. Start periodic check to advance order statuses automatically
    _statusTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _updateOrderStatuses();
    });
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _statusTimer?.cancel();
    _statusTimer = null;
    super.dispose();
  }

  List<CartItem> get items => List.unmodifiable(_items);
  List<OrderItem> get orders => List.unmodifiable(_orders);

  // Active Order for the Cart Screen Banner (latest active order)
  OrderItem? get activeOrder {
    try {
      return _orders.firstWhere(
        (order) => order.status != 'Cancelled' && order.status != 'Delivered',
      );
    } catch (_) {
      return null;
    }
  }

  int get itemCount {
    int total = 0;
    for (var item in _items) {
      total += item.quantity;
    }
    return total;
  }

  double get totalAmount {
    double total = 0.0;
    for (var item in _items) {
      total += item.totalPrice;
    }
    return total;
  }

  void addItem(FoodItem foodItem, int quantity) {
    int index = _items.indexWhere((item) => item.foodItem.id == foodItem.id);
    if (index >= 0) {
      _items[index].quantity += quantity;
    } else {
      _items.add(CartItem(foodItem: foodItem, quantity: quantity));
    }
    notifyListeners();
  }

  void removeItem(String foodId) {
    _items.removeWhere((item) => item.foodItem.id == foodId);
    notifyListeners();
  }

  void updateQuantity(String foodId, int quantity) {
    int index = _items.indexWhere((item) => item.foodItem.id == foodId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  // --- SUPABASE DATABASE SYNC ---

  /// Fetch user orders directly from Supabase
  Future<void> fetchUserOrders() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final response = await supabase
          .from('orders')
          .select('*, order_items(*, products(*))')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final List<OrderItem> loadedOrders = [];

      for (var orderData in response as List) {
        final List<CartItem> orderCartItems = [];
        final itemsData = orderData['order_items'] as List? ?? [];

        for (var item in itemsData) {
          final product = item['products'];

          final foodItem = FoodItem(
            id: item['product_id']?.toString() ?? product?['id']?.toString() ?? '',
            name: item['product_name'] ?? product?['name'] ?? 'Food Item',
            description: product?['description'] ?? '',
            price: double.tryParse((item['price'] ?? item['unit_price'] ?? product?['price'] ?? 0).toString()) ?? 0.0,
            imagePath: product?['image_url'] ?? product?['imagePath'] ?? '',
            category: product?['category'] ?? 'General',
            rating: double.tryParse((product?['rating'] ?? 4.5).toString()) ?? 4.5,
          );

          orderCartItems.add(
            CartItem(foodItem: foodItem, quantity: (item['quantity'] as num?)?.toInt() ?? 1),
          );
        }

        loadedOrders.add(
          OrderItem(
            id: orderData['id'].toString(),
            items: orderCartItems,
            totalAmount: double.tryParse((orderData['total_amount'] ?? 0).toString()) ?? 0.0,
            dateTime: DateTime.tryParse(orderData['created_at'] ?? '') ?? DateTime.now(),
            status: orderData['status'] ?? 'Preparing',
          ),
        );
      }

      _orders = loadedOrders;
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching orders from Supabase: $e");
    }
  }

  /// Create Order in Supabase and Sync Locally
  Future<void> addOrder(List<CartItem> cartItems, double total, {String? restaurantId}) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception("User is not authenticated.");

    try {
      // 1. Insert master order row including restaurantId
      final orderResponse = await supabase
          .from('orders')
          .insert({
            'user_id': user.id,
            'total_amount': total,
            'status': 'Preparing',
            'restaurant_id': restaurantId,
          })
          .select()
          .single();

      final String orderId = orderResponse['id'].toString();

      // 2. Prepare child order items safely with exact UUID validation
      final List<Map<String, dynamic>> itemsToInsert = cartItems.map((item) {
        final Map<String, dynamic> row = {
          'order_id': orderId,
          'price': item.foodItem.price,
          'unit_price': item.foodItem.price,
          'quantity': item.quantity,
          'product_name': item.foodItem.name,
        };
        
        // Strict UUID regex check to match Supabase's uuid product.id column format
        final String foodId = item.foodItem.id;
        final uuidRegex = RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$');
        
        if (uuidRegex.hasMatch(foodId)) {
          row['product_id'] = foodId;
        }

        return row;
      }).toList();

      // 3. Insert child order_items rows
      await supabase.from('order_items').insert(itemsToInsert);

      // 4. Update local state
      _orders.insert(
        0,
        OrderItem(
          id: orderId,
          items: List.from(cartItems),
          totalAmount: total,
          dateTime: DateTime.now(),
          status: 'Preparing',
        ),
      );

      // 5. Trigger Telemetry Simulation for Live Driver Tracking
      final simulator = TelemetrySimulator();
      simulator.startSimulation(
        orderId: orderId,
        driverId: user.id,
        startLocation: const LatLng(6.5244, 3.3792),
        endLocation: const LatLng(6.5350, 3.3900),
      );

      _items.clear();
      notifyListeners();
    } catch (e) {
      debugPrint("Error creating order in Supabase: $e");
      rethrow;
    }
  }

  /// Cancel Order both locally and in Supabase
  Future<void> cancelOrder(String orderId) async {
    int index = _orders.indexWhere((order) => order.id == orderId);
    if (index >= 0) {
      OrderItem order = _orders[index];
      if (DateTime.now().difference(order.dateTime).inSeconds <= 120) {
        _orders[index].status = 'Cancelled';
        notifyListeners();

        try {
          await supabase
              .from('orders')
              .update({'status': 'Cancelled'})
              .eq('id', orderId);
        } catch (e) {
          debugPrint("Error updating cancellation status: $e");
        }
      }
    }
  }

  // Pipeline Handler: Auto-advance status locally & sync to Supabase
  void _updateOrderStatuses() async {
    bool hasChanges = false;
    final now = DateTime.now();

    for (int i = 0; i < _orders.length; i++) {
      final order = _orders[i];
      if (order.status == 'Cancelled' || order.status == 'Delivered') continue;

      final elapsedSeconds = now.difference(order.dateTime).inSeconds;
      String? newStatus;

      if (elapsedSeconds >= 600 && order.status != 'Delivered') {
        newStatus = 'Delivered';
      } else if (elapsedSeconds >= 120 && order.status == 'Preparing') {
        newStatus = 'On the Way';
      }

      if (newStatus != null) {
        _orders[i].status = newStatus;
        hasChanges = true;

        // Push status change to backend
        try {
          await supabase
              .from('orders')
              .update({'status': newStatus})
              .eq('id', order.id);
        } catch (e) {
          debugPrint("Error updating order status in backend: $e");
        }
      }
    }

    if (hasChanges) {
      notifyListeners();
    }
  }
}