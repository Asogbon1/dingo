import 'package:flutter/material.dart';
import 'package:dingo/main.dart'; // Access global supabase client
import 'package:dingo/screens/auth/loginscreen.dart';

class RestaurantDashboardScreen extends StatefulWidget {
  const RestaurantDashboardScreen({super.key});

  @override
  State<RestaurantDashboardScreen> createState() =>
      _RestaurantDashboardScreenState();
}

class _RestaurantDashboardScreenState extends State<RestaurantDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _orders = [];
  List<Map<String, dynamic>> _menuItems = [];
  bool _isLoading = true;
  String _restaurantName = 'Kitchen Dashboard';
  String? _restaurantId; // Store resolved restaurant UUID

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchVendorData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchVendorData() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      // 1. Fetch restaurant profile details mapping both primary id or user_id references
      final restaurantRes = await supabase
          .from('restaurants')
          .select('id, name')
          .or('id.eq.${user.id},user_id.eq.${user.id}')
          .maybeSingle();

      if (restaurantRes == null) {
        debugPrint("No restaurant profile found for current user: ${user.id}");
        setState(() => _isLoading = false);
        return;
      }

      _restaurantId = restaurantRes['id'].toString();

      setState(() {
        _restaurantName = restaurantRes['name'] ?? 'Kitchen Dashboard';
      });

      // 2. Fetch incoming orders filtered specifically for this restaurant ID
      final ordersRes = await supabase
          .from('orders')
          .select('*, order_items(*)')
          .eq('restaurant_id', _restaurantId!)
          .order('created_at', ascending: false);

      // 3. Fetch menu items for this specific restaurant ID
      final menuRes = await supabase
          .from('products')
          .select('*')
          .eq('restaurant_id', _restaurantId!);

      setState(() {
        _orders = List<Map<String, dynamic>>.from(ordersRes);
        _menuItems = List<Map<String, dynamic>>.from(menuRes);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching vendor data: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    try {
      await supabase
          .from('orders')
          .update({'status': newStatus})
          .eq('id', orderId);

      setState(() {
        final index = _orders.indexWhere((o) => o['id'].toString() == orderId);
        if (index >= 0) {
          _orders[index]['status'] = newStatus;
        }
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Order status updated to $newStatus",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFF8B68F0),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      debugPrint("Error updating order status: $e");
    }
  }

  Future<void> _addNewMenuItem(
    String name,
    double price,
    String category,
    String description,
  ) async {
    final user = supabase.auth.currentUser;
    if (user == null || _restaurantId == null) return;

    try {
      final res = await supabase
          .from('products')
          .insert({
            'restaurant_id': _restaurantId!, // Use correct resolved restaurant ID
            'name': name,
            'price': price,
            'category': category,
            'description': description,
            'image_url':
                'https://images.unsplash.com/photo-1546069901-ba9599a7e63c', // default placeholder
          })
          .select()
          .single();

      setState(() {
        _menuItems.insert(0, res);
      });

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            "Menu item added successfully!",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFF8B68F0),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      debugPrint("Error adding menu item: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  void _showAddMenuDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final categoryController = TextEditingController();
    final descController = TextEditingController();
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    const Color brandPurple = Color(0xFF8B68F0);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1B1428) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Add New Menu Item",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  labelText: "Item Name",
                  labelStyle: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade300),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  labelText: "Price",
                  labelStyle: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade300),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: categoryController,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  labelText: "Category",
                  labelStyle: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade300),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: "Description",
                  labelStyle: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade300),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              "Cancel",
              style: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: brandPurple,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              final price = double.tryParse(priceController.text) ?? 0.0;
              _addNewMenuItem(
                nameController.text,
                price,
                categoryController.text,
                descController.text,
              );
            },
            child: const Text(
              "Save Item",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? Theme.of(context).scaffoldBackgroundColor : brandPurple,
        elevation: 0,
        title: Text(
          _restaurantName,
          style: TextStyle(
            color: isDark ? brandPurple : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: isDark ? brandPurple : Colors.white),
            onPressed: () async {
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
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: brandPurple,
          labelColor: isDark ? brandPurple : Colors.white,
          unselectedLabelColor: isDark ? Colors.white60 : Colors.white60,
          tabs: const [
            Tab(icon: Icon(Icons.receipt_long), text: "Incoming Orders"),
            Tab(icon: Icon(Icons.restaurant_menu), text: "Menu Manager"),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: brandPurple))
          : TabBarView(
              controller: _tabController,
              children: [
                // TAB 1: INCOMING ORDERS
                _orders.isEmpty
                    ? Center(
                        child: Text(
                          "No incoming orders yet.",
                          style: TextStyle(
                            color: isDark ? Colors.white60 : Colors.grey,
                            fontSize: 15,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        physics: const BouncingScrollPhysics(),
                        itemCount: _orders.length,
                        itemBuilder: (context, index) {
                          final order = _orders[index];
                          final status = order['status'] ?? 'Preparing';
                          final total = order['total_amount'] ?? 0;
                          final items = order['order_items'] as List? ?? [];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Order ID: #${order['id'].toString().substring(0, 8)}",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: status == 'Preparing'
                                            ? Colors.orange.withValues(alpha: 0.15)
                                            : Colors.green.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        status,
                                        style: TextStyle(
                                          color: status == 'Preparing'
                                              ? Colors.orange
                                              : Colors.green,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Divider(
                                  height: 24,
                                  color: isDark ? Colors.white24 : Colors.grey.shade200,
                                ),
                                ...items.map(
                                  (i) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4.0,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "${i['quantity']}x ${i['product_name'] ?? 'Food Item'}",
                                          style: TextStyle(
                                            color: isDark ? Colors.white70 : Colors.black87,
                                          ),
                                        ),
                                        Text(
                                          "\$${i['price']}",
                                          style: TextStyle(
                                            color: isDark ? Colors.white70 : Colors.black87,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Total: \$$total",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                    if (status == 'Preparing')
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          elevation: 0,
                                        ),
                                        onPressed: () => _updateOrderStatus(
                                          order['id'].toString(),
                                          'Ready for Pickup',
                                        ),
                                        child: const Text(
                                          "Mark Ready",
                                          style: TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                // TAB 2: MENU MANAGER
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brandPurple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          onPressed: _showAddMenuDialog,
                          icon: const Icon(Icons.add),
                          label: const Text(
                            "Add New Menu Item",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: _menuItems.isEmpty
                          ? Center(
                              child: Text(
                                "No items in your menu yet.",
                                style: TextStyle(
                                  color: isDark ? Colors.white60 : Colors.grey,
                                  fontSize: 15,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              physics: const BouncingScrollPhysics(),
                              itemCount: _menuItems.length,
                              itemBuilder: (context, index) {
                                final item = _menuItems[index];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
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
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(10),
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        item['image_url'] ?? '',
                                        width: 55,
                                        height: 55,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            Container(
                                              width: 55,
                                              height: 55,
                                              color: brandPurple.withValues(alpha: 0.1),
                                              child: const Icon(
                                                Icons.fastfood,
                                                color: brandPurple,
                                                size: 24,
                                              ),
                                            ),
                                      ),
                                    ),
                                    title: Text(
                                      item['name'] ?? '',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                    subtitle: Text(
                                      "\$${item['price']} • ${item['category'] ?? ''}",
                                      style: TextStyle(
                                        color: isDark ? Colors.white60 : Colors.grey,
                                      ),
                                    ),
                                    trailing: const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}