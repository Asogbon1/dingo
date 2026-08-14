import 'package:flutter/material.dart';
import 'package:dingo/screens/home/homepage.dart';
import 'package:dingo/screens/profile/profilescreen.dart';
import 'package:dingo/screens/home/dashboardscreen.dart';
import 'package:dingo/screens/cart/cartscreen.dart';

class FloatingNavBar extends StatelessWidget {
  final int selectedIndex;

  const FloatingNavBar({
    super.key,
    required this.selectedIndex,
  });

  void _onItemTapped(BuildContext context, int index) {
    if (index == selectedIndex) return;

    Widget targetScreen;
    switch (index) {
      case 0:
        targetScreen = const HomePage();
        break;
      case 1:
        targetScreen = const ProfileScreen();
        break;
      case 2:
        targetScreen = const DashboardScreen();
        break;
      case 3:
        targetScreen = const CartScreen();
        break;
      default:
        targetScreen = const HomePage();
    }

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) => targetScreen,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Padding(
        // Uniform positioning across ALL screens
        padding: const EdgeInsets.only(left: 28, right: 28, bottom: 20),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1B1428) : brandPurple,
            borderRadius: BorderRadius.circular(26),
            border: isDark ? Border.all(color: Colors.white24) : null,
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : brandPurple).withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // 0: Home
              IconButton(
                icon: Icon(
                  selectedIndex == 0 ? Icons.home : Icons.home_outlined,
                  color: selectedIndex == 0 ? Colors.white : Colors.white70,
                  size: selectedIndex == 0 ? 26 : 24,
                ),
                onPressed: () => _onItemTapped(context, 0),
              ),

              // 1: Profile
              IconButton(
                icon: Icon(
                  selectedIndex == 1 ? Icons.person : Icons.person_outline,
                  color: selectedIndex == 1 ? Colors.white : Colors.white70,
                  size: selectedIndex == 1 ? 26 : 24,
                ),
                onPressed: () => _onItemTapped(context, 1),
              ),

              // 2: Dashboard / Search
              IconButton(
                icon: Icon(
                  Icons.search,
                  color: selectedIndex == 2 ? Colors.white : Colors.white70,
                  size: selectedIndex == 2 ? 26 : 24,
                ),
                onPressed: () => _onItemTapped(context, 2),
              ),

              // 3: Cart
              IconButton(
                icon: Icon(
                  selectedIndex == 3 ? Icons.shopping_bag : Icons.shopping_bag_outlined,
                  color: selectedIndex == 3 ? Colors.white : Colors.white70,
                  size: selectedIndex == 3 ? 26 : 24,
                ),
                onPressed: () => _onItemTapped(context, 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}