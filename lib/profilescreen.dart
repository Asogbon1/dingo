import 'package:flutter/material.dart';
import 'dashboardscreen.dart';
import 'homepage.dart';
import 'loginscreen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    const Color buttonBgColor = Color(
      0xFFE8E3FA,
    ); // Light soft purple card background

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBFD),
      body: SafeArea(
        child: Stack(
          children: [
            // Scrollable Content
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(
                left: 20.0,
                right: 20.0,
                top: 20.0,
                bottom: 110.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1. User Avatar Image
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      image: const DecorationImage(
                        image: AssetImage(
                          "assets/imageone.jpg",
                        ), // Avatar asset image
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 2. User Name
                  const Text(
                    "Dlamini Dla-mini",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 2),

                  // 3. User Email
                  Text(
                    "dlamini-mini@icloud.com",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // 4. Settings List Buttons
                  _buildProfileTile(
                    icon: Icons.person_outline_rounded,
                    title: "Personal Information",
                    bgColor: buttonBgColor,
                    purpleColor: brandPurple,
                    onTap: () {},
                  ),
                  _buildProfileTile(
                    icon: Icons.local_offer_outlined,
                    title: "My Orders",
                    bgColor: buttonBgColor,
                    purpleColor: brandPurple,
                    onTap: () {},
                  ),
                  _buildProfileTile(
                    icon: Icons.location_on_outlined,
                    title: "Addresses",
                    bgColor: buttonBgColor,
                    purpleColor: brandPurple,
                    onTap: () {},
                  ),
                  _buildProfileTile(
                    icon: Icons.account_balance_wallet_outlined,
                    title: "Payment Methods",
                    bgColor: buttonBgColor,
                    purpleColor: brandPurple,
                    onTap: () {},
                  ),
                  _buildProfileTile(
                    icon: Icons.settings_outlined,
                    title: "Settings",
                    bgColor: buttonBgColor,
                    purpleColor: brandPurple,
                    onTap: () {},
                  ),
                  _buildProfileTile(
                    icon: Icons.help_outline_rounded,
                    title: "Help & Support",
                    bgColor: buttonBgColor,
                    purpleColor: brandPurple,
                    onTap: () {},
                  ),
                  // Logout Button (Redirects to Login Screen)
                  _buildProfileTile(
                    icon: Icons.logout_rounded,
                    title: "Logout",
                    bgColor: buttonBgColor,
                    purpleColor: brandPurple,
                    onTap: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),

            // 5. Floating Navigation Bar (Profile Tab Active)
            Positioned(
              bottom: 25,
              left: 28,
              right: 28,
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: brandPurple,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: brandPurple.withOpacity(0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Home Icon Button
                    IconButton(
                      icon: const Icon(
                        Icons.home_outlined,
                        color: Colors.white70,
                        size: 24,
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HomePage(),
                          ),
                        );
                      },
                    ),

                    // Active Person Profile Icon with White Circular Highlight
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        color: brandPurple,
                        size: 20,
                      ),
                    ),

                    // Search Icon Button
                    IconButton(
                      icon: const Icon(
                        Icons.search,
                        color: Colors.white70,
                        size: 24,
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DashboardScreen(),
                          ),
                        );
                      },
                    ),

                    // Menu Icon Button
                    IconButton(
                      icon: const Icon(
                        Icons.menu,
                        color: Colors.white70,
                        size: 24,
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method for reusable menu list items
  Widget _buildProfileTile({
    required IconData icon,
    required String title,
    required Color bgColor,
    required Color purpleColor,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 2,
        ),
        leading: Icon(icon, color: purpleColor, size: 22),
        title: Text(
          title,
          style: TextStyle(
            color: purpleColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: purpleColor,
          size: 22,
        ),
      ),
    );
  }
}