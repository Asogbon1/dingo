// 5. privacy_terms_screen.dart
import 'package:flutter/material.dart';

class PrivacyTermsScreen extends StatelessWidget {
  const PrivacyTermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1B1428) : Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: brandPurple),
        title: const Text(
          "Privacy & Terms",
          style: TextStyle(
            color: brandPurple,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1B1428) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: isDark ? Border.all(color: Colors.white24) : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Privacy Policy",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Last updated: August 2026\n\nAt Dingo, we respect your privacy and are committed to protecting your personal data. This privacy policy informs you about how we handle your information when you browse our app, make orders, and interact with live driver telemetry streams.",
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black54,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                Divider(color: isDark ? Colors.white24 : Colors.grey.shade200),
                const SizedBox(height: 20),
                Text(
                  "Terms of Service",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "By downloading, accessing, or using Dingo, you agree to be bound by these terms. Please read them carefully. Our platform connects you with local restaurant kitchens and delivery partners for prompt fulfillment.",
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black54,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}