import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dingo/providers/cart_provider.dart';
import 'package:dingo/providers/tracking_provider.dart';
import 'package:dingo/providers/theme_provider.dart'; // Import your theme provider
import 'package:dingo/screens/auth/signupscreen.dart';
import 'package:dingo/screens/auth/loginscreen.dart';
import 'package:dingo/screens/auth/restaurant_signup_screen.dart';
import 'package:dingo/screens/home/dashboardscreen.dart';
import 'package:dingo/screens/restaurant/restaurant_dashboard_screen.dart';

void main() async {
  // Ensure Flutter engine bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://txojgwyazdudzfhuqvsu.supabase.co',
    anonKey: 'sb_publishable_yNh65aDQD8Mvs7CKk2YmAQ_hYGA6UUu',
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => TrackingProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()), // Added ThemeProvider here
      ],
      child: const DingoApp(),
    ),
  );
}

// Global reference for easy database access
final supabase = Supabase.instance.client;

class DingoApp extends StatelessWidget {
  const DingoApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen to global theme state changes
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode, // Controlled dynamically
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
        scaffoldBackgroundColor: const Color(0xFF121212), // Global dark background
        cardColor: const Color(0xFF1E1E1E), // Global dark card color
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
      // Check if this user owns a restaurant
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
        // Regular customer, route to customer dashboard
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
      }
    } catch (e) {
      debugPrint("Error checking user role: $e");
      setState(() => _isCheckingAuth = false);
    }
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
              // Top illustration asset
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
                  color: isDark ? Colors.white70 : Colors.black54, // Dynamic subtitle visibility
                ),
              ),
              const Spacer(),

              // Solid Login Button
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

              // Outlined Register Button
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

              // Minimalist Concept: Compact Text Button for Restaurant Partner (Fixed Visibility)
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RestaurantSignupScreen(),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: isDark ? Colors.white70 : Colors.black87,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.storefront_rounded, size: 18, color: brandPurple),
                      const SizedBox(width: 8),
                      Text(
                        "Want to partner as a restaurant?",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 12,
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