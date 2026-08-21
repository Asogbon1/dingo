import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../auth/loginscreen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with TickerProviderStateMixin {
  final supabase = Supabase.instance.client;
  
  late TabController _mainCategoryController; // Restaurants vs Riders
  late TabController _restaurantTabController; // Pending, Approved, Declined
  late TabController _riderTabController; // Pending, Approved, Declined

  // Restaurant lists
  List<Map<String, dynamic>> pendingRestaurants = [];
  List<Map<String, dynamic>> approvedRestaurants = [];
  List<Map<String, dynamic>> declinedRestaurants = [];

  // Rider lists
  List<Map<String, dynamic>> pendingRiders = [];
  List<Map<String, dynamic>> approvedRiders = [];
  List<Map<String, dynamic>> declinedRiders = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _mainCategoryController = TabController(length: 2, vsync: this);
    _restaurantTabController = TabController(length: 3, vsync: this);
    _riderTabController = TabController(length: 3, vsync: this);
    _fetchAllData();
  }

  @override
  void dispose() {
    _mainCategoryController.dispose();
    _restaurantTabController.dispose();
    _riderTabController.dispose();
    super.dispose();
  }

  Future<void> _fetchAllData() async {
    setState(() => isLoading = true);
    try {
      // Fetch Restaurants
      final restaurantRes = await supabase.from('restaurants').select();
      final allRestaurants = List<Map<String, dynamic>>.from(restaurantRes);

      // Fetch Delivery Riders
      final riderRes = await supabase.from('delivery_riders').select();
      final allRiders = List<Map<String, dynamic>>.from(riderRes);

      setState(() {
        pendingRestaurants = allRestaurants.where((r) => r['verification_status'] == 'pending').toList();
        approvedRestaurants = allRestaurants.where((r) => r['verification_status'] == 'approved').toList();
        declinedRestaurants = allRestaurants.where((r) => r['verification_status'] == 'rejected').toList();

        pendingRiders = allRiders.where((rider) => rider['verification_status'] == 'pending').toList();
        approvedRiders = allRiders.where((rider) => rider['verification_status'] == 'approved').toList();
        declinedRiders = allRiders.where((rider) => rider['verification_status'] == 'rejected').toList();

        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading admin data: $e')),
      );
    }
  }

  Future<void> _updateRestaurantStatus(String id, String status, bool isActive) async {
    try {
      await supabase.from('restaurants').update({
        'verification_status': status,
        'is_active': isActive,
      }).eq('id', id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Restaurant $status successfully!')),
      );
      _fetchAllData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update restaurant: $e')),
      );
    }
  }

  Future<void> _updateRiderStatus(String id, String status, bool isActive) async {
    try {
      await supabase.from('delivery_riders').update({
        'verification_status': status,
        'is_active': isActive,
      }).eq('id', id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delivery Rider $status successfully!')),
      );
      _fetchAllData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update rider: $e')),
      );
    }
  }

  Future<void> _handleLogout() async {
    try {
      await supabase.auth.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error logging out: $e')),
      );
    }
  }

  void _showRestaurantDetailsModal(Map<String, dynamic> restaurant, bool isPending, bool isDeclinedTab) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          restaurant['name'] ?? 'Unnamed Kitchen',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                      ),
                      Chip(
                        label: Text(
                          (restaurant['verification_status'] ?? 'pending').toUpperCase(),
                          style: const TextStyle(fontSize: 10, color: Colors.white),
                        ),
                        backgroundColor: restaurant['verification_status'] == 'approved'
                            ? Colors.green
                            : restaurant['verification_status'] == 'rejected'
                                ? Colors.redAccent
                                : Colors.orange,
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _buildDetailRow(Icons.category_rounded, 'Category', restaurant['category']),
                  _buildDetailRow(Icons.location_on_rounded, 'Address', restaurant['address']),
                  _buildDetailRow(Icons.phone_rounded, 'Phone Number', restaurant['phone']),
                  _buildDetailRow(Icons.badge_rounded, 'CAC Registration', restaurant['cac_number']),
                  _buildDetailRow(Icons.health_and_safety_rounded, 'Health Certificate', restaurant['health_cert_number']),
                  _buildDetailRow(Icons.person_outline_rounded, 'Owner User ID', restaurant['user_id']),
                  _buildDetailRow(Icons.info_outline_rounded, 'Active Status', restaurant['is_active'] == true ? 'Active' : 'Inactive'),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      if (!isDeclinedTab)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _updateRestaurantStatus(restaurant['id'], 'rejected', false);
                            },
                            icon: const Icon(Icons.close_rounded, color: Colors.red),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            label: const Text('Deny', style: TextStyle(color: Colors.red, fontSize: 16)),
                          ),
                        ),
                      if (!isDeclinedTab && isPending) const SizedBox(width: 12),
                      if (isPending || isDeclinedTab)
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _updateRestaurantStatus(restaurant['id'], 'approved', true);
                            },
                            icon: const Icon(Icons.check_rounded),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            label: const Text('Approve', style: TextStyle(fontSize: 16)),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showRiderDetailsModal(Map<String, dynamic> rider, bool isPending, bool isDeclinedTab) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          rider['full_name'] ?? 'Unnamed Rider',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                      ),
                      Chip(
                        label: Text(
                          (rider['verification_status'] ?? 'pending').toUpperCase(),
                          style: const TextStyle(fontSize: 10, color: Colors.white),
                        ),
                        backgroundColor: rider['verification_status'] == 'approved'
                            ? Colors.green
                            : rider['verification_status'] == 'rejected'
                                ? Colors.redAccent
                                : Colors.orange,
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  
                  // Bike Photo Preview
                  if (rider['bike_photo_url'] != null && rider['bike_photo_url'].toString().isNotEmpty) ...[
                    const Text('Vehicle / Bike Photo', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        rider['bike_photo_url'],
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          height: 100,
                          color: Colors.grey[200],
                          child: const Center(child: Text('Failed to load image preview')),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  _buildDetailRow(Icons.phone_rounded, 'Phone Number', rider['phone']),
                  _buildDetailRow(Icons.directions_bike_rounded, 'Vehicle Type', rider['vehicle_type']),
                  _buildDetailRow(Icons.confirmation_number_rounded, 'Plate Number', rider['plate_number']),
                  _buildDetailRow(Icons.badge_rounded, 'License / ID Number', rider['license_number']),
                  _buildDetailRow(Icons.map_rounded, 'Operating Notes / Zone', rider['additional_notes']),
                  _buildDetailRow(Icons.info_outline_rounded, 'Active Status', rider['is_active'] == true ? 'Active' : 'Inactive'),
                  const SizedBox(height: 30),

                  Row(
                    children: [
                      if (!isDeclinedTab)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _updateRiderStatus(rider['id'], 'rejected', false);
                            },
                            icon: const Icon(Icons.close_rounded, color: Colors.red),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            label: const Text('Deny', style: TextStyle(color: Colors.red, fontSize: 16)),
                          ),
                        ),
                      if (!isDeclinedTab && isPending) const SizedBox(width: 12),
                      if (isPending || isDeclinedTab)
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _updateRiderStatus(rider['id'], 'approved', true);
                            },
                            icon: const Icon(Icons.check_rounded),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            label: const Text('Approve', style: TextStyle(fontSize: 16)),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF8B68F0)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 2),
                Text(
                  value?.toString().isNotEmpty == true ? value.toString() : 'N/A',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Command Center'),
        backgroundColor: brandPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _fetchAllData,
            tooltip: 'Refresh Lists',
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
        // Top-level switch between Restaurants and Delivery Riders
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            color: Colors.white.withValues(alpha: 0.1),
            child: TabBar(
              controller: _mainCategoryController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              tabs: const [
                Tab(icon: Icon(Icons.storefront_rounded, size: 18), text: 'Restaurants'),
                Tab(icon: Icon(Icons.delivery_dining_rounded, size: 18), text: 'Delivery Riders'),
              ],
            ),
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: brandPurple))
          : TabBarView(
              controller: _mainCategoryController,
              children: [
                // TAB 1: RESTAURANTS SUB-SECTION
                NestedScrollView(
                  headerSliverBuilder: (context, innerBoxIsScrolled) => [
                    SliverToBoxAdapter(
                      child: Container(
                        color: brandPurple.withValues(alpha: 0.08),
                        child: TabBar(
                          controller: _restaurantTabController,
                          labelColor: brandPurple,
                          unselectedLabelColor: Colors.grey,
                          indicatorColor: brandPurple,
                          tabs: [
                            Tab(text: 'Pending (${pendingRestaurants.length})'),
                            Tab(text: 'Approved (${approvedRestaurants.length})'),
                            Tab(text: 'Declined (${declinedRestaurants.length})'),
                          ],
                        ),
                      ),
                    ),
                  ],
                  body: TabBarView(
                    controller: _restaurantTabController,
                    children: [
                      _buildRestaurantList(pendingRestaurants, isPending: true),
                      _buildRestaurantList(approvedRestaurants, isPending: false),
                      _buildRestaurantList(declinedRestaurants, isPending: false, isDeclinedTab: true),
                    ],
                  ),
                ),

                // TAB 2: DELIVERY RIDERS SUB-SECTION
                NestedScrollView(
                  headerSliverBuilder: (context, innerBoxIsScrolled) => [
                    SliverToBoxAdapter(
                      child: Container(
                        color: brandPurple.withValues(alpha: 0.08),
                        child: TabBar(
                          controller: _riderTabController,
                          labelColor: brandPurple,
                          unselectedLabelColor: Colors.grey,
                          indicatorColor: brandPurple,
                          tabs: [
                            Tab(text: 'Pending (${pendingRiders.length})'),
                            Tab(text: 'Approved (${approvedRiders.length})'),
                            Tab(text: 'Declined (${declinedRiders.length})'),
                          ],
                        ),
                      ),
                    ),
                  ],
                  body: TabBarView(
                    controller: _riderTabController,
                    children: [
                      _buildRiderList(pendingRiders, isPending: true),
                      _buildRiderList(approvedRiders, isPending: false),
                      _buildRiderList(declinedRiders, isPending: false, isDeclinedTab: true),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildRestaurantList(List<Map<String, dynamic>> list, {required bool isPending, bool isDeclinedTab = false}) {
    if (list.isEmpty) {
      return Center(
        child: Text(
          isPending ? 'No pending restaurant requests.' : isDeclinedTab ? 'No declined restaurants.' : 'No approved restaurants.',
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final restaurant = list[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _showRestaurantDetailsModal(restaurant, isPending, isDeclinedTab),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          restaurant['name'] ?? 'Unnamed Kitchen',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (!isPending)
                        Chip(
                          label: Text(restaurant['verification_status']?.toUpperCase() ?? '', style: const TextStyle(fontSize: 9, color: Colors.white)),
                          backgroundColor: isDeclinedTab ? Colors.redAccent : Colors.green,
                          padding: EdgeInsets.zero,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Category: ${restaurant['category'] ?? 'N/A'}', style: const TextStyle(color: Colors.black54, fontSize: 13)),
                  Text('Phone: ${restaurant['phone'] ?? 'N/A'}', style: const TextStyle(color: Colors.black54, fontSize: 13)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Tap card for full info', style: TextStyle(fontSize: 11, color: Color(0xFF8B68F0), fontStyle: FontStyle.italic)),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isDeclinedTab)
                            TextButton.icon(
                              onPressed: () => _updateRestaurantStatus(restaurant['id'], 'rejected', false),
                              icon: const Icon(Icons.close_rounded, color: Colors.red, size: 16),
                              label: const Text('Deny', style: TextStyle(color: Colors.red)),
                            ),
                          if (isPending || isDeclinedTab) ...[
                            const SizedBox(width: 4),
                            ElevatedButton.icon(
                              onPressed: () => _updateRestaurantStatus(restaurant['id'], 'approved', true),
                              icon: const Icon(Icons.check_rounded, size: 16),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              ),
                              label: const Text('Approve'),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRiderList(List<Map<String, dynamic>> list, {required bool isPending, bool isDeclinedTab = false}) {
    if (list.isEmpty) {
      return Center(
        child: Text(
          isPending ? 'No pending delivery rider applications.' : isDeclinedTab ? 'No declined riders.' : 'No approved riders.',
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final rider = list[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _showRiderDetailsModal(rider, isPending, isDeclinedTab),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          rider['full_name'] ?? 'Unnamed Rider',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (!isPending)
                        Chip(
                          label: Text(rider['verification_status']?.toUpperCase() ?? '', style: const TextStyle(fontSize: 9, color: Colors.white)),
                          backgroundColor: isDeclinedTab ? Colors.redAccent : Colors.green,
                          padding: EdgeInsets.zero,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Vehicle: ${rider['vehicle_type'] ?? 'N/A'}', style: const TextStyle(color: Colors.black54, fontSize: 13)),
                  Text('Phone: ${rider['phone'] ?? 'N/A'}', style: const TextStyle(color: Colors.black54, fontSize: 13)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Tap card for full info', style: TextStyle(fontSize: 11, color: Color(0xFF8B68F0), fontStyle: FontStyle.italic)),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isDeclinedTab)
                            TextButton.icon(
                              onPressed: () => _updateRiderStatus(rider['id'], 'rejected', false),
                              icon: const Icon(Icons.close_rounded, color: Colors.red, size: 16),
                              label: const Text('Deny', style: TextStyle(color: Colors.red)),
                            ),
                          if (isPending || isDeclinedTab) ...[
                            const SizedBox(width: 4),
                            ElevatedButton.icon(
                              onPressed: () => _updateRiderStatus(rider['id'], 'approved', true),
                              icon: const Icon(Icons.check_rounded, size: 16),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              ),
                              label: const Text('Approve'),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}