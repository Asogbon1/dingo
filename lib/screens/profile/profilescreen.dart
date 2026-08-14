import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dingo/providers/cart_provider.dart';
import 'package:dingo/screens/tracking/order_tracking_screen.dart';
import 'package:dingo/widgets/floating_nav_bar.dart';
import 'package:dingo/widgets/settings_bottom_sheet.dart'; // Make sure this import matches your project file structure

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  /// Helper method to safely extract name, price, and quantity from dynamic items
  Map<String, dynamic> _parseItemDetails(dynamic dynamicItem) {
    String name = "Food Item";
    double price = 0.0;
    int quantity = 1;

    if (dynamicItem is Map) {
      name = dynamicItem['title'] ??
          dynamicItem['name'] ??
          dynamicItem['food']?['name'] ??
          name;
      price = ((dynamicItem['price'] ?? dynamicItem['unitPrice'] ?? 0) as num)
          .toDouble();
      quantity = (dynamicItem['quantity'] as num?)?.toInt() ?? 1;
    } else {
      try {
        name = dynamicItem.foodItem.name;
        price = (dynamicItem.foodItem.price as num).toDouble();
      } catch (_) {
        try {
          name = dynamicItem.food.name;
          price = (dynamicItem.food.price as num).toDouble();
        } catch (_) {
          try {
            name = dynamicItem.name ?? name;
            price = (dynamicItem.price as num).toDouble();
          } catch (_) {}
        }
      }
      try {
        quantity = dynamicItem.quantity ?? 1;
      } catch (_) {}
    }

    return {'name': name, 'price': price, 'quantity': quantity};
  }

  void _showOrderDetails(
      BuildContext context, OrderItem order, Color brandPurple) {
    final bool canCancel = order.status != 'Cancelled' &&
        DateTime.now().difference(order.dateTime).inSeconds <= 120;
    final bool isActive =
        order.status != 'Cancelled' && order.status != 'Delivered';

    final formattedDate =
        "${order.dateTime.day.toString().padLeft(2, '0')}/${order.dateTime.month.toString().padLeft(2, '0')}/${order.dateTime.year}";
    final formattedTime =
        "${order.dateTime.hour}:${order.dateTime.minute.toString().padLeft(2, '0')}";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Order #${order.id.length > 6 ? order.id.substring(order.id.length - 6) : order.id}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  Text(
                    "$formattedDate at $formattedTime",
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 12),

                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: order.status == 'Cancelled'
                          ? Colors.red.withOpacity(0.1)
                          : brandPurple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          order.status == 'Cancelled'
                              ? Icons.cancel_outlined
                              : Icons.access_time_filled,
                          size: 16,
                          color: order.status == 'Cancelled'
                              ? Colors.red
                              : brandPurple,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          order.status,
                          style: TextStyle(
                            color: order.status == 'Cancelled'
                                ? Colors.red
                                : brandPurple,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  const Text(
                    "Items Ordered",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),

                  // Flexible Items List
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: order.items.length,
                      itemBuilder: (context, index) {
                        final parsed = _parseItemDetails(order.items[index]);
                        final String name = parsed['name'];
                        final double price = parsed['price'];
                        final int qty = parsed['quantity'];

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  "${qty}x  $name",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                "\$${(price * qty).toStringAsFixed(2)}",
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  const Divider(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total Paid",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(
                        "\$${order.totalAmount.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: brandPurple,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Track Order Button
                  if (isActive) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brandPurple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.location_on_rounded, size: 18),
                        label: const Text(
                          "Track Order Live",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  OrderTrackingScreen(orderId: order.id),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],

                  if (canCancel) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.cancel_outlined,
                            color: Colors.red),
                        label: const Text(
                          "Cancel Order (Within 2 Mins)",
                          style: TextStyle(
                              color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                        onPressed: () {
                          Provider.of<CartProvider>(context, listen: false)
                              .cancelOrder(order.id);
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Order cancelled successfully."),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final supabase = Supabase.instance.client;

    final User? user = supabase.auth.currentUser;
    final userMeta = user?.userMetadata;
    final String firstName = userMeta?['first_name'] ?? '';
    final String lastName = userMeta?['last_name'] ?? '';
    final String userEmail = user?.email ?? 'user@dingo.app';

    final String displayName = ('$firstName $lastName').trim().isNotEmpty
        ? '$firstName $lastName'.trim()
        : (userMeta?['full_name'] ?? 'Dingo User');

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row with Settings & Logout
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Profile",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: brandPurple,
                    ),
                  ),
                  Row(
                    children: [
                      // Settings Gear Button (Using brandPurple instead of black87)
                      IconButton(
                        icon: const Icon(Icons.settings_outlined, color: brandPurple),
                        tooltip: "Settings",
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                            ),
                            builder: (context) => const SettingsBottomSheet(),
                          );
                        },
                      ),
                      const SizedBox(width: 4),
                      // Log Out Button
                      IconButton(
                        icon: const Icon(Icons.logout_rounded,
                            color: Colors.redAccent),
                        tooltip: "Log Out",
                        onPressed: () async {
                          await supabase.auth.signOut();
                          if (!context.mounted) return;
                          Navigator.pushNamedAndRemoveUntil(
                              context, '/', (route) => false);
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // User Info Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: brandPurple.withOpacity(0.15),
                      child: const Icon(Icons.person,
                          color: brandPurple, size: 36),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            userEmail,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // My Orders Section Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "My Orders",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Consumer<CartProvider>(
                    builder: (context, cart, child) => Text(
                      "${cart.orders.length} Total",
                      style:
                          const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Orders List
              Consumer<CartProvider>(
                builder: (context, cart, child) {
                  if (cart.orders.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 36, horizontal: 20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 54,
                            color: brandPurple.withOpacity(0.4),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "No orders placed yet",
                            style: TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cart.orders.length,
                    itemBuilder: (context, index) {
                      final order = cart.orders[index];
                      final isCancelled = order.status == 'Cancelled';
                      final isActive =
                          !isCancelled && order.status != 'Delivered';

                      return GestureDetector(
                        onTap: () =>
                            _showOrderDetails(context, order, brandPurple),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: isCancelled
                                          ? Colors.red.withOpacity(0.1)
                                          : brandPurple.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isCancelled
                                          ? Icons.cancel_outlined
                                          : Icons.fastfood_rounded,
                                      color: isCancelled
                                          ? Colors.red
                                          : brandPurple,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "${order.items.length} Item(s)",
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "${order.dateTime.day}/${order.dateTime.month}/${order.dateTime.year} • ${order.status}",
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isCancelled
                                                ? Colors.red
                                                : Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    "\$${order.totalAmount.toStringAsFixed(2)}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isCancelled
                                          ? Colors.red
                                          : brandPurple,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.arrow_forward_ios_rounded,
                                      size: 14, color: Colors.grey),
                                ],
                              ),
                              if (isActive) ...[
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  height: 38,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => OrderTrackingScreen(
                                              orderId: order.id),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.location_on_rounded,
                                        size: 16),
                                    label: const Text(
                                      "Track Order Live",
                                      style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: brandPurple,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 110),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const FloatingNavBar(selectedIndex: 1),
    );
  }
}