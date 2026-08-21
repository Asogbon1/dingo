import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DeliverySignupScreen extends StatefulWidget {
  const DeliverySignupScreen({super.key});

  @override
  State<DeliverySignupScreen> createState() => _DeliverySignupScreenState();
}

class _DeliverySignupScreenState extends State<DeliverySignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final supabase = Supabase.instance.client;

  bool isLoading = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _plateController = TextEditingController();
  final TextEditingController _licenseController = TextEditingController();
  final TextEditingController _bikePhotoController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  
  String _selectedVehicle = 'Motorcycle';

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _plateController.dispose();
    _licenseController.dispose();
    _bikePhotoController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);
    try {
      // 1. Sign up the new user
      final authRes = await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (authRes.user == null) throw 'Failed to create account.';

      // 2. Insert the rider profile using the newly created ID
      await supabase.from('delivery_riders').insert({
        'id': authRes.user!.id,
        'user_id': authRes.user!.id,
        'full_name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'vehicle_type': _selectedVehicle,
        'plate_number': _plateController.text.trim(),
        'license_number': _licenseController.text.trim(),
        'bike_photo_url': _bikePhotoController.text.trim(),
        'additional_notes': _notesController.text.trim(),
        'verification_status': 'pending',
        'is_active': false,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created! Application submitted for approval.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Partner Vetting'),
        backgroundColor: brandPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [brandPurple, brandPurple.withValues(alpha: 0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.delivery_dining_rounded, color: Colors.white, size: 36),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Join the Dingo Fleet',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Submit your credentials for fast-track admin verification.',
                            style: TextStyle(fontSize: 12, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Section: Account Credentials
              const Text('Account Setup', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: const Icon(Icons.email_outlined, color: brandPurple),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                validator: (val) => val != null && val.contains('@') ? null : 'Please enter a valid email',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, color: brandPurple),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                validator: (val) => val != null && val.length >= 6 ? null : 'Password must be at least 6 characters',
              ),
              const SizedBox(height: 24),

              // Section: Personal Details
              const Text('Personal Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: const Icon(Icons.person_outline_rounded, color: brandPurple),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                validator: (val) => val!.isEmpty ? 'Please enter your full name' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone Number (WhatsApp preferred)',
                  prefixIcon: const Icon(Icons.phone_outlined, color: brandPurple),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                validator: (val) => val!.isEmpty ? 'Please enter your phone number' : null,
              ),
              const SizedBox(height: 24),

              // Section: Vehicle Details
              const Text('Vehicle & Documentation', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _selectedVehicle,
                decoration: InputDecoration(
                  labelText: 'Vehicle Type',
                  prefixIcon: const Icon(Icons.directions_bike_rounded, color: brandPurple),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                items: ['Motorcycle', 'Bicycle', 'Car']
                    .map((vehicle) => DropdownMenuItem(value: vehicle, child: Text(vehicle)))
                    .toList(),
                onChanged: (val) => setState(() => _selectedVehicle = val!),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _plateController,
                decoration: InputDecoration(
                  labelText: 'Plate Number / Registration Code',
                  prefixIcon: const Icon(Icons.confirmation_number_outlined, color: brandPurple),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                validator: (val) => val!.isEmpty ? 'Please enter your plate number' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _licenseController,
                decoration: InputDecoration(
                  labelText: "Driver's License / National ID Number",
                  prefixIcon: const Icon(Icons.badge_outlined, color: brandPurple),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                validator: (val) => val!.isEmpty ? 'Please enter your license or ID number' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _bikePhotoController,
                decoration: InputDecoration(
                  labelText: 'Bike/Vehicle Photo URL',
                  hintText: 'Paste image link of your bike or vehicle',
                  prefixIcon: const Icon(Icons.image_outlined, color: brandPurple),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                validator: (val) => val!.isEmpty ? 'Please provide a photo URL of your vehicle' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Additional Notes / Operating Zone',
                  hintText: 'e.g., Familiar with Ikorodu axis, available full-time',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 30),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _submitApplication,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 2,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Submit for Admin Review',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}