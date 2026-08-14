import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:dingo/providers/cart_provider.dart';
import 'package:dingo/screens/profile/profilescreen.dart';
import 'package:dingo/models/delivery_location_model.dart';
import 'package:dingo/screens/location/delivery_location_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedPaymentMethod = 'Cash on Delivery';
  DeliveryLocation? _selectedLocation;
  bool _isLoading = false;

  // Delivery fee constant to keep Cart and Checkout screens strictly in sync
  static const double _deliveryFee = 2.50;

  Future<void> _navigateToLocationPicker() async {
    final result = await Navigator.push<DeliveryLocation>(
      context,
      MaterialPageRoute(
        builder: (_) => const DeliveryLocationScreen(),
      ),
    );

    if (result != null) {
      setState(() {
        _selectedLocation = result;
      });
    }
  }

  Future<void> _handlePlaceOrder(
    BuildContext context,
    CartProvider cart,
    double totalAmountWithDelivery,
  ) async {
    if (cart.items.isEmpty) {
      _showErrorSnackBar("Your cart is empty!");
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Extract restaurantId with a guaranteed fallback to Globaltech Restaurant ID
      String? restaurantId = cart.items.isNotEmpty 
          ? cart.items.first.foodItem.restaurantId 
          : null;

      if (restaurantId == null || restaurantId.isEmpty) {
        restaurantId = '5b7c47d3-0467-4acf-8a99-a91bfc7f5bd9';
      }

      // 1. Save order to backend/state with grand total and restaurant ID included
      await cart.addOrder(
        cart.items, 
        totalAmountWithDelivery, 
        restaurantId: restaurantId,
      );

      // 2. Explicitly clear the cart items
      cart.clearCart();

      if (!mounted) return;
      setState(() => _isLoading = false);

      // 3. Launch Order Success Sheet
      showModalBottomSheet(
        context: context,
        isDismissible: false,
        enableDrag: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (ctx) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B68F0).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF8B68F0),
                  size: 60,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Order Placed Successfully!",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "Your order is being prepared. You can manage or cancel it within the next 2 minutes.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B68F0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx); // Dismiss modal sheet
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                      (route) => route.isFirst,
                    );
                  },
                  child: const Text(
                    "Track Active Order",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } on SocketException catch (e) {
      debugPrint("Network error during checkout: $e");
      if (mounted) {
        setState(() => _isLoading = false);
        _showErrorSnackBar("Connection dropped. Please check your network and try again.");
      }
    } on http.ClientException catch (e) {
      debugPrint("Client connection reset error: $e");
      if (mounted) {
        setState(() => _isLoading = false);
        _showErrorSnackBar("Server connection reset. Please tap Place Order again.");
      }
    } catch (e) {
      debugPrint("Unhandled checkout error: $e");
      if (mounted) {
        setState(() => _isLoading = false);
        _showErrorSnackBar("Failed to place order. Please try again.");
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final cart = Provider.of<CartProvider>(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // Calculate item subtotal and combined total amount
    final double itemsSubtotal = cart.totalAmount;
    final double grandTotal =
        itemsSubtotal > 0 ? (itemsSubtotal + _deliveryFee) : 0.0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: brandPurple),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Checkout",
          style: TextStyle(color: brandPurple, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Delivery Address Section
                    Text(
                      "Delivery Location",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildDeliveryTile(brandPurple, isDark),

                    const SizedBox(height: 24),

                    // Payment Method Options
                    Text(
                      "Payment Method",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildPaymentTile(
                      title: "Cash on Delivery",
                      subtitle: "Pay when your food arrives",
                      icon: Icons.payments_outlined,
                      brandPurple: brandPurple,
                      isDark: isDark,
                    ),
                    _buildPaymentTile(
                      title: "Card Payment",
                      subtitle: "Visa / Mastercard / Verve",
                      icon: Icons.credit_card,
                      brandPurple: brandPurple,
                      isDark: isDark,
                    ),

                    const SizedBox(height: 24),

                    // Order Summary Breakdown
                    Text(
                      "Order Summary",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1B1428) : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: isDark ? Border.all(color: Colors.white24) : null,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Items Total",
                                style: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
                              ),
                              Text(
                                "\$${itemsSubtotal.toStringAsFixed(2)}",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Delivery Fee",
                                style: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
                              ),
                              Text(
                                "\$${_deliveryFee.toStringAsFixed(2)}",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Total",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              Text(
                                "\$${grandTotal.toStringAsFixed(2)}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: brandPurple,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Place Order Button Area
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B1428) : Theme.of(context).cardColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                border: isDark ? const Border(top: BorderSide(color: Colors.white24)) : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  onPressed: _isLoading
                      ? null
                      : () => _handlePlaceOrder(context, cart, grandTotal),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "Place Order",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryTile(Color brandPurple, bool isDark) {
    final bool isThirdParty = _selectedLocation?.isForSomeoneElse ?? false;
    final String title = isThirdParty
        ? "Order for Someone Else"
        : (_selectedLocation == null ? "Home Address" : "Order for Myself");

    String subtitle = "Chief Dlamini • Dingo Station";
    if (_selectedLocation != null) {
      final loc = _selectedLocation!;
      if (isThirdParty) {
        subtitle =
            "Recipient: ${loc.recipientName ?? 'N/A'} (${loc.recipientPhone ?? 'N/A'})\n${loc.streetAddress}, ${loc.lga}, ${loc.state}";
      } else {
        subtitle = "${loc.streetAddress}, ${loc.lga}, ${loc.state}";
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1428) : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: Colors.white24) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            isThirdParty ? Icons.card_giftcard : Icons.location_on,
            color: brandPurple,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: isDark ? Colors.white60 : Colors.grey,
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.edit_outlined,
              color: brandPurple,
              size: 20,
            ),
            onPressed: _navigateToLocationPicker,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color brandPurple,
    required bool isDark,
  }) {
    final bool isSelected = _selectedPaymentMethod == title;

    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentMethod = title),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1B1428) : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? brandPurple : (isDark ? Colors.white24 : Colors.transparent),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? brandPurple : (isDark ? Colors.white60 : Colors.grey),
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: isDark ? Colors.white60 : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: title,
              groupValue: _selectedPaymentMethod,
              activeColor: brandPurple,
              onChanged: (val) {
                if (val != null) setState(() => _selectedPaymentMethod = val);
              },
            ),
          ],
        ),
      ),
    );
  }
}