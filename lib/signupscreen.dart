import 'package:flutter/material.dart';
import 'homepage.dart'; // Imported to enable navigation to HomePage
import 'loginscreen.dart'; // Imported to enable navigation targeting

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        // Removed the bottom safe area padding so the purple card can slide completely to the screen base
        bottom: false,
        child: SingleChildScrollView(
          // We removed the horizontal padding here so the purple container can expand edge-to-edge
          padding: const EdgeInsets.symmetric(vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Row (We wrapped this in Padding so the text still stays safe from screen edges)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () {
                        // This popUntil clears all stacked login pages and stops exactly at the first screen (WelcomeScreen)
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                      child: const Padding(
                        padding: EdgeInsets.only(top: 6.0),
                        child: Icon(
                          Icons.arrow_back_ios,
                          color: brandPurple,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 1),

                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Create Account",
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: brandPurple,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Signup to Get Started.",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // This pushes the purple container down further. Increased from 45 to 70!
              const SizedBox(height: 150),

              // 2. The Big Edge-to-Edge Purple Container
              Container(
                width: double.infinity,
                // Added 24px internal horizontal padding so your text inputs stay clean inside the card
                padding: const EdgeInsets.only(
                  left: 24.0,
                  right: 24.0,
                  top: 40.0,
                  bottom: 50.0,
                ),
                decoration: const BoxDecoration(
                  color: brandPurple,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(62),
                    topRight: Radius.circular(62),
                    // Removed the bottom corner rounding so it blends seamlessly into the bottom edge
                  ),
                ),
                child: Column(
                  children: [
                    // Email Input
                    _buildInputField(Icons.email_outlined, "Enter Your Email"),
                    const SizedBox(height: 16),

                    // Password Input
                    _buildInputField(
                      Icons.lock_outline,
                      "Enter Your Password",
                      isPassword: true,
                    ),
                    const SizedBox(height: 16),

                    // Firstname Input
                    _buildInputField(
                      Icons.person_outline,
                      "Enter Your Firstname",
                    ),
                    const SizedBox(height: 16),

                    // Lastname Input
                    _buildInputField(
                      Icons.person_outline,
                      "Enter Your Lastname",
                    ),
                    const SizedBox(height: 16),

                    // Phone Number Input
                    _buildInputField(
                      Icons.phone_outlined,
                      "Enter Your Phone Number",
                    ),
                    const SizedBox(height: 24),

                    // White Signup Button (Navigates to HomePage)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HomePage(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: brandPurple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const Text(
                          "Signup",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Divider line
                    const Row(
                      children: [
                        Expanded(child: Divider(color: Colors.white54)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            "or continue with",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: Colors.white54)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Social Buttons Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Google button stays default white
                        _buildSocialButton('G'),
                        const SizedBox(width: 16),
                        // Facebook button gets a custom blue background and white letter text
                        _buildSocialButton(
                          'f',
                          backgroundColor: const Color(0xFF1877F2),
                          textColor: Colors.white,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Footer text
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Changed this style color to Colors.black
                        const Text(
                          "Already have an account? ",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            // Replaces route with LoginScreen cleanly
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            "Login",
                            // Keep Login white/bold so it pops beautifully against the purple card
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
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
    );
  }

  Widget _buildInputField(
    IconData icon,
    String hint, {
    bool isPassword = false,
  }) {
    return TextField(
      obscureText: isPassword,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(icon, color: Colors.black45, size: 20),
        suffixIcon:
            isPassword
                ? const Icon(
                  Icons.visibility_off_outlined,
                  color: Colors.black45,
                  size: 20,
                )
                : null,
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // Updated helper with options for background and text colors
  Widget _buildSocialButton(
    String label, {
    Color backgroundColor = Colors.white,
    Color textColor = const Color(0xFF8B68F0),
  }) {
    return Container(
      width: 50,
      height: 45,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: textColor,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}