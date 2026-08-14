import 'package:flutter/material.dart';
import 'package:dingo/main.dart'; // Access global supabase client
import 'package:dingo/screens/restaurant/restaurant_dashboard_screen.dart';

class RestaurantSignupScreen extends StatefulWidget {
  const RestaurantSignupScreen({super.key});

  @override
  State<RestaurantSignupScreen> createState() => _RestaurantSignupScreenState();
}

class _RestaurantSignupScreenState extends State<RestaurantSignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _registerRestaurant() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // 1. Create auth user for the restaurant owner
      final authResponse = await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final user = authResponse.user;
      if (user == null) throw Exception("Failed to register restaurant account.");

      // 2. Insert into restaurants table linked to auth user id including phone
      await supabase.from('restaurants').insert({
        'id': user.id,
        'name': _nameController.text.trim(),
        'category': _categoryController.text.trim(),
        'address': _addressController.text.trim(),
        'phone': _phoneController.text.trim(),
        'is_active': true,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Restaurant registered successfully!")),
      );

      // Route directly to restaurant dashboard
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const RestaurantDashboardScreen()),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: brandPurple),
        title: const Text(
          "Restaurant Partner Portal",
          style: TextStyle(color: brandPurple, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Register Your Kitchen",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: brandPurple),
                ),
                const SizedBox(height: 8),
                Text(
                  "Join Dingo to receive instant orders and expand your customer reach.",
                  style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 14),
                ),
                const SizedBox(height: 24),
                
                _buildTextField(
                  controller: _nameController,
                  label: "Restaurant Name",
                  isDark: isDark,
                  validator: (val) => val == null || val.isEmpty ? 'Please enter restaurant name' : null,
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  controller: _categoryController,
                  label: "Cuisine Category (e.g., Fast Food, Continental)",
                  isDark: isDark,
                  validator: (val) => val == null || val.isEmpty ? 'Please enter category' : null,
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  controller: _addressController,
                  label: "Kitchen Address / Location",
                  isDark: isDark,
                  validator: (val) => val == null || val.isEmpty ? 'Please enter address' : null,
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  controller: _phoneController,
                  label: "Phone Number / Contact",
                  keyboardType: TextInputType.phone,
                  isDark: isDark,
                  validator: (val) => val == null || val.isEmpty ? 'Please enter contact phone number' : null,
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  controller: _emailController,
                  label: "Owner / Business Email",
                  keyboardType: TextInputType.emailAddress,
                  isDark: isDark,
                  validator: (val) => val == null || !val.contains('@') ? 'Valid email required' : null,
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  controller: _passwordController,
                  label: "Password",
                  obscureText: true,
                  isDark: isDark,
                  validator: (val) => val == null || val.length < 6 ? 'Password must be at least 6 characters' : null,
                ),
                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _registerRestaurant,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Register Restaurant", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    required bool isDark,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: isDark ? Colors.white60 : Colors.black54),
        filled: true,
        fillColor: isDark ? const Color(0xFF1B1428) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade400),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade400),
        ),
      ),
      validator: validator,
    );
  }
}