import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dingo/providers/cart_provider.dart';
import 'package:dingo/providers/tracking_provider.dart';
import 'package:dingo/providers/theme_provider.dart';
import 'package:dingo/screens/auth/signupscreen.dart';
import 'package:dingo/screens/auth/loginscreen.dart';
import 'package:dingo/screens/auth/restaurant_signup_screen.dart';
import 'package:dingo/screens/auth/delivery_signup_screen.dart';
import 'package:dingo/screens/home/dashboardscreen.dart';
import 'package:dingo/screens/home/homepage.dart'; // 🔥 Import your true HomePage file here
import 'package:dingo/screens/restaurant/restaurant_dashboard_screen.dart';
import 'package:dingo/screens/admin/admin_dashboard_screen.dart';

void main() async {
  // Ensure Flutter engine bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://txojgwyazdudzfhuqvsu.supabase.co',
    anonKey: 'sb_publishable_yNh65aDQD8Mvs7CKk2YmAQ_hYGA6UUu',
  );

  // When Google/Apple sign-in returns to the app via the deep link,
  // restart at WelcomeScreen, which routes the user by role.
  supabase.auth.onAuthStateChange.listen((data) {
    if (data.event == AuthChangeEvent.signedIn && oauthSignInPending) {
      oauthSignInPending = false;
      navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        (route) => false,
      );
    }
  });

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => TrackingProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const DingoApp(),
    ),
  );
}

// Global reference for easy database access
final supabase = Supabase.instance.client;

// Root navigator, used to route the user after an OAuth sign-in completes
final navigatorKey = GlobalKey<NavigatorState>();

// Set to true just before launching Google/Apple sign-in
bool oauthSignInPending = false;

class DingoApp extends StatelessWidget {
  const DingoApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen to global theme state changes
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Dingo',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF8B68F0),
        scaffoldBackgroundColor: const Color(0xFFFDFBFD),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B68F0),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF8B68F0),
        scaffoldBackgroundColor: const Color(0xFF121212),
        cardColor: const Color(0xFF1E1E1E),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B68F0),
          brightness: Brightness.dark,
          surface: const Color(0xFF1E1E1E),
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _isCheckingAuth = true;

  @override
  void initState() {
    super.initState();
    _checkUserAndRedirect();
  }

  Future<void> _checkUserAndRedirect() async {
    final session = supabase.auth.currentSession;
    if (session == null) {
      setState(() => _isCheckingAuth = false);
      return;
    }

    try {
      final user = session.user;

      // 1. Check if the user is an admin
      final profileRes = await supabase
          .from('profiles')
          .select('is_admin')
          .eq('id', user.id)
          .maybeSingle();

      if (!mounted) return;

      if (profileRes != null && profileRes['is_admin'] == true) {
        // Route directly to Admin Dashboard!
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
        );
        return;
      }

      // 2. Check if this user owns a restaurant
      final restaurantRes = await supabase
          .from('restaurants')
          .select('id')
          .or('id.eq.${user.id},user_id.eq.${user.id}')
          .maybeSingle();

      if (!mounted) return;

      if (restaurantRes != null) {
        // It's a vendor/restaurant owner! Route to Kitchen Dashboard
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const RestaurantDashboardScreen()),
        );
      } else {
        // Regular customer, route straight to the actual Homepage instead of search/catalog!
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      }
    } catch (e) {
      debugPrint("Error checking user role: $e");
      setState(() => _isCheckingAuth = false);
    }
  }

  // Bottom Sheet Modal to choose partner type
  void _showPartnerSelectionSheet(BuildContext context, bool isDark, Color brandPurple) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Partner with Dingo",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Choose how you would like to grow your business or earn with us.",
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
              const SizedBox(height: 24),
              
              // Option 1: Restaurant Partner
              _buildPartnerOptionTile(
                context: context,
                icon: Icons.storefront_rounded,
                title: "Restaurant Partner",
                subtitle: "List your menu, manage orders, and reach more food lovers.",
                isDark: isDark,
                brandPurple: brandPurple,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RestaurantSignupScreen()),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Option 2: Delivery Partner
              _buildPartnerOptionTile(
                context: context,
                icon: Icons.delivery_dining_rounded,
                title: "Delivery Partner",
                subtitle: "Deliver orders flexibly and earn on your own schedule.",
                isDark: isDark,
                brandPurple: brandPurple,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DeliverySignupScreen()),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPartnerOptionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
    required Color brandPurple,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2C2C2C) : brandPurple.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: brandPurple.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: brandPurple.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: brandPurple, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: isDark ? Colors.white54 : Colors.black45,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingAuth) {
      return Scaffold(
        body: const Center(
          child: CircularProgressIndicator(color: Color(0xFF8B68F0)),
        ),
      );
    }

    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),
              Center(
                child: Image.asset(
                  'assets/dingoimage.png',
                  height: 250,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Container(
                    height: 200,
                    width: 200,
                    decoration: BoxDecoration(
                      color: brandPurple.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.fastfood_rounded, size: 80, color: brandPurple),
                  ),
                ),
              ),
              const Spacer(),

              const Text(
                "Let’s Get Started",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: brandPurple,
                ),
              ),
              const SizedBox(height: 12),

              Text(
                "Quick, Reliable, And Delicious Food Delivered Fast",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: const Text(
                    "Login",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SignupScreen(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: brandPurple,
                    side: const BorderSide(color: brandPurple, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: const Text(
                    "Register",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Center(
                child: TextButton(
                  onPressed: () => _showPartnerSelectionSheet(context, isDark, brandPurple),
                  style: TextButton.styleFrom(
                    foregroundColor: isDark ? Colors.white70 : Colors.black87,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.handshake_rounded, size: 18, color: brandPurple),
                      const SizedBox(width: 8),
                      Text(
                        "Want to partner with us?",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_up_rounded,
                        size: 16,
                        color: isDark ? Colors.white54 : Colors.black54,
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}