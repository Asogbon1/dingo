import 'package:flutter/material.dart';
import 'package:dingo/main.dart';
import 'package:dingo/screens/restaurant/restaurant_pending_screen.dart';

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

  final _cacNumberController = TextEditingController();
  final _healthCertController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _cacNumberController.dispose();
    _healthCertController.dispose();
    super.dispose();
  }

  Future<void> _registerRestaurant() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authResponse = await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final user = authResponse.user;
      if (user == null)
        throw Exception("Failed to register restaurant account.");

      await supabase.from('restaurants').upsert({
        'id': user.id,
        'name': _nameController.text.trim(),
        'category': _categoryController.text.trim(),
        'address': _addressController.text.trim(),
        'phone': _phoneController.text.trim(),
        'cac_number': _cacNumberController.text.trim(),
        'health_cert_number': _healthCertController.text.trim(),
        'verification_status': 'pending',
        'is_active': false,
      }, onConflict: 'id');
      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => RestaurantPendingScreen()),
        (route) => false,
      );
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.contains('user_already_exists')) {
        errorMessage =
            "This email is already registered. Please log in or use a different email.";
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red.shade600,
          duration: const Duration(seconds: 4),
        ),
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
        centerTitle: true,
        iconTheme: const IconThemeData(color: brandPurple),
        title: const Text(
          "Restaurant Partner Portal",
          style: TextStyle(
            color: brandPurple,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: brandPurple.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: brandPurple.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_user_rounded,
                        color: brandPurple,
                        size: 32,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Compliance & Vetting",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: brandPurple,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "All kitchens undergo regulatory checks before approval.",
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Colors.white60 : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                const Text(
                  "Business Information",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: brandPurple,
                  ),
                ),
                const SizedBox(height: 12),

                _buildTextField(
                  controller: _nameController,
                  label: "Restaurant / Kitchen Name",
                  icon: Icons.storefront,
                  isDark: isDark,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  controller: _categoryController,
                  label: "Cuisine Category (e.g., Local, Fast Food)",
                  icon: Icons.fastfood,
                  isDark: isDark,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  controller: _addressController,
                  label: "Kitchen Address Location",
                  icon: Icons.location_on,
                  isDark: isDark,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  controller: _phoneController,
                  label: "Business Phone Number",
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  isDark: isDark,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),

                const SizedBox(height: 24),
                const Text(
                  "Regulatory Credentials",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: brandPurple,
                  ),
                ),
                const SizedBox(height: 12),

                _buildTextField(
                  controller: _cacNumberController,
                  label: "CAC / Business Registration Number",
                  icon: Icons.badge,
                  isDark: isDark,
                  validator: (v) =>
                      v!.isEmpty ? 'CAC number is required' : null,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  controller: _healthCertController,
                  label: "Food Safety / Health Permit Number",
                  icon: Icons.health_and_safety,
                  isDark: isDark,
                  validator: (v) =>
                      v!.isEmpty ? 'Health permit is required' : null,
                ),

                const SizedBox(height: 24),
                const Text(
                  "Account Security",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: brandPurple,
                  ),
                ),
                const SizedBox(height: 12),

                _buildTextField(
                  controller: _emailController,
                  label: "Owner Email Address",
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  isDark: isDark,
                  validator: (v) =>
                      !v!.contains('@') ? 'Valid email required' : null,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  controller: _passwordController,
                  label: "Password (Min. 6 characters)",
                  icon: Icons.lock,
                  obscureText: true,
                  isDark: isDark,
                  validator: (v) => v!.length < 6 ? 'Min 6 characters' : null,
                ),

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _registerRestaurant,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandPurple,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(27),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            "Submit Application for Review",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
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
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    required bool isDark,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: TextStyle(
        color: isDark ? Colors.white : Colors.black87,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF8B68F0), size: 20),
        labelStyle: TextStyle(
          color: isDark ? Colors.white60 : Colors.black54,
          fontSize: 13,
        ),
        filled: true,
        fillColor: isDark ? const Color(0xFF1B1428) : Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? Colors.white12 : Colors.grey.shade300,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? Colors.white12 : Colors.grey.shade300,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF8B68F0), width: 1.5),
        ),
      ),
      validator: validator,
    );
  }
}
