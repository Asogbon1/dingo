import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../auth/loginscreen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  final supabase = Supabase.instance.client;
  late TabController _tabController;

  List<Map<String, dynamic>> pendingRestaurants = [];
  List<Map<String, dynamic>> approvedRestaurants = [];
  List<Map<String, dynamic>> declinedRestaurants = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchAllRestaurants();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchAllRestaurants() async {
    setState(() => isLoading = true);
    try {
      final response = await supabase.from('restaurants').select();
      final allData = List<Map<String, dynamic>>.from(response);

      setState(() {
        pendingRestaurants = allData.where((r) => r['verification_status'] == 'pending').toList();
        approvedRestaurants = allData.where((r) => r['verification_status'] == 'approved').toList();
        declinedRestaurants = allData.where((r) => r['verification_status'] == 'rejected').toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading requests: $e')),
      );
    }
  }

  Future<void> _updateStatus(String restaurantId, String status, bool isActive) async {
    try {
      debugPrint("Updating restaurant $restaurantId to status: $status");

      final response = await supabase.from('restaurants').update({
        'verification_status': status,
        'is_active': isActive,
      }).eq('id', restaurantId).select();

      debugPrint("Update response: $response");

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Restaurant $status successfully!')),
      );
      _fetchAllRestaurants();
    } catch (e) {
      debugPrint("Error updating restaurant status: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update: $e')),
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
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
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
                  _buildDetailRow(Icons.category, 'Category', restaurant['category']),
                  _buildDetailRow(Icons.location_on, 'Address', restaurant['address']),
                  _buildDetailRow(Icons.phone, 'Phone Number', restaurant['phone']),
                  _buildDetailRow(Icons.badge, 'CAC Registration Number', restaurant['cac_number']),
                  _buildDetailRow(Icons.health_and_safety, 'Health Certificate Number', restaurant['health_cert_number']),
                  _buildDetailRow(Icons.email, 'Owner Email / ID', restaurant['user_id']),
                  _buildDetailRow(Icons.info, 'Active Status', restaurant['is_active'] == true ? 'Active' : 'Inactive'),
                  
                  const SizedBox(height: 30),
                  
                  // Action Buttons inside Modal
                  Row(
                    children: [
                      if (!isDeclinedTab)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _updateStatus(restaurant['id'], 'rejected', false);
                            },
                            icon: const Icon(Icons.close, color: Colors.red),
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
                              _updateStatus(restaurant['id'], 'approved', true);
                            },
                            icon: const Icon(Icons.check),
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
        title: const Text('Admin Dashboard'),
        backgroundColor: brandPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchAllRestaurants,
            tooltip: 'Refresh Lists',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: 'Pending (${pendingRestaurants.length})'),
            Tab(text: 'Approved (${approvedRestaurants.length})'),
            Tab(text: 'Declined (${declinedRestaurants.length})'),
          ],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: brandPurple))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildRestaurantList(pendingRestaurants, isPending: true),
                _buildRestaurantList(approvedRestaurants, isPending: false),
                _buildRestaurantList(declinedRestaurants, isPending: false, isDeclinedTab: true),
              ],
            ),
    );
  }

  Widget _buildRestaurantList(List<Map<String, dynamic>> list, {required bool isPending, bool isDeclinedTab = false}) {
    if (list.isEmpty) {
      return Center(
        child: Text(
          isPending
              ? 'No pending restaurant requests.'
              : isDeclinedTab
                  ? 'No declined restaurants.'
                  : 'No approved restaurants.',
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        final restaurant = list[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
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
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (!isPending)
                        Chip(
                          label: Text(
                            restaurant['verification_status']?.toUpperCase() ?? '',
                            style: const TextStyle(fontSize: 10, color: Colors.white),
                          ),
                          backgroundColor: isDeclinedTab ? Colors.redAccent : Colors.green,
                          padding: EdgeInsets.zero,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Category: ${restaurant['category'] ?? 'N/A'}'),
                  Text('Address: ${restaurant['address'] ?? 'N/A'}'),
                  Text('Phone: ${restaurant['phone'] ?? 'N/A'}'),
                  const SizedBox(height: 12),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tap card for full info',
                        style: TextStyle(fontSize: 12, color: Colors.purple, fontStyle: FontStyle.italic),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isDeclinedTab)
                            TextButton.icon(
                              onPressed: () => _updateStatus(restaurant['id'], 'rejected', false),
                              icon: const Icon(Icons.close, color: Colors.red, size: 18),
                              label: const Text('Deny', style: TextStyle(color: Colors.red)),
                            ),
                          if (isPending || isDeclinedTab) ...[
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () => _updateStatus(restaurant['id'], 'approved', true),
                              icon: const Icon(Icons.check, size: 18),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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