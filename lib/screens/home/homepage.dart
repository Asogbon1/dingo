import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dingo/screens/home/dashboardscreen.dart';
import 'package:dingo/screens/cart/cartscreen.dart';
import 'package:dingo/screens/home/category_detail_screen.dart';
import 'package:dingo/vendor/vendor_detail_screen.dart';
import 'package:dingo/vendor/restaurant_discovery_screen.dart';
import 'package:dingo/providers/cart_provider.dart';
import 'package:dingo/providers/theme_provider.dart';
import 'package:dingo/models/food_item.dart';
import 'package:dingo/models/category_model.dart';
import 'package:dingo/models/restaurant_model.dart';
import 'package:dingo/widgets/food_details_sheet.dart';
import 'package:dingo/widgets/ai_assistant_sheet.dart';
import 'package:dingo/services/product_service.dart';
import 'package:dingo/widgets/floating_nav_bar.dart';
import 'dart:async';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  // Localization State (Countries only)
  String _selectedCountry = 'Nigeria';
  String _selectedFlag = '🇳🇬';
  String _currencySymbol = '₦';
  double _currencyRate = 1200.0;

  // Main Sector & Sub Category State
  String _selectedSector = 'Food & Groceries';
  final List<String> _sectors = ['Food & Groceries', 'Medical & Pharmacy', 'Express Logistics'];

  // Banner rotation timer (Clean copy without country prefixes)
  late Timer _bannerTimer;
  int _bannerIndex = 0;
  final List<Map<String, String>> _banners = [
    {
      'country': 'Nigeria',
      'flag': '🇳🇬',
      'title': "Fresh Picks & Organic",
      'subtitle': "100% organic, delivered within 15mins",
      'image': 'assets/imagethirteen.jpg'
    },
    {
      'country': 'France',
      'flag': '🇫🇷',
      'title': "Bakery Specials",
      'subtitle': "Fresh artisanal croissants & pastries",
      'image': 'assets/imageseven.jpg'
    },
    {
      'country': 'Italy',
      'flag': '🇮🇹',
      'title': "Pasta Delights",
      'subtitle': "Authentic wood-fired pizzas & handmade pasta",
      'image': 'assets/imagethirteen.jpg'
    },
  ];

  // Bouncing Animation for AI Button
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    // Setup Banner Auto-scroll
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        setState(() {
          _bannerIndex = (_bannerIndex + 1) % _banners.length;
        });
      }
    });

    // Setup Bouncing AI Button
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: 0.0, end: -8.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bannerTimer.cancel();
    _bounceController.dispose();
    super.dispose();
  }

  void _updateLocation(String country, String flag, String symbol, double rate) {
    setState(() {
      _selectedCountry = country;
      _selectedFlag = flag;
      _currencySymbol = symbol;
      _currencyRate = rate;
    });
  }

  String _formatPrice(double baseUsdPrice) {
    double converted = baseUsdPrice * _currencyRate;
    if (_currencySymbol == '₦') {
      return '$_currencySymbol${converted.toStringAsFixed(0)}';
    } else {
      return '$_currencySymbol${converted.toStringAsFixed(2)}';
    }
  }

  // Borderless Flag-Only Country Selector Dropdown
  void _showCountrySelector(BuildContext context) {
    final List<Map<String, dynamic>> countries = [
      {'country': 'Nigeria', 'flag': '🇳🇬', 'symbol': '₦', 'rate': 1200.0},
      {'country': 'France', 'flag': '🇫🇷', 'symbol': '€', 'rate': 0.92},
      {'country': 'Italy', 'flag': '🇮🇹', 'symbol': '€', 'rate': 0.92},
      {'country': 'Spain', 'flag': '🇪🇸', 'symbol': '€', 'rate': 0.92},
      {'country': 'United Kingdom', 'flag': '🇬🇧', 'symbol': '£', 'rate': 0.78},
      {'country': 'United States', 'flag': '🇺🇸', 'symbol': '\$', 'rate': 1.0},
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Choose Your Country",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              ListView.builder(
                shrinkWrap: true,
                itemCount: countries.length,
                itemBuilder: (context, index) {
                  final c = countries[index];
                  return Material(
                    color: Colors.transparent,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Text(c['flag'], style: const TextStyle(fontSize: 22)),
                      title: Text(c['country'], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      trailing: _selectedCountry == c['country']
                          ? const Icon(Icons.check_circle, color: Color(0xFF8B68F0), size: 20)
                          : null,
                      onTap: () {
                        _updateLocation(c['country'], c['flag'], c['symbol'], c['rate']);
                        Navigator.pop(context);
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Define nearby restaurants list at state level with rich fallback content
  final List<Restaurant> nearbyRestaurants = [
    Restaurant(
      id: '1',
      name: 'KFC - Ikorodu Road',
      imageUrl: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=500',
      category: 'Fast Food • Chicken',
      rating: 4.5,
      deliveryTime: '20-30 mins',
      menu: [
        FoodItem(
          id: 'm1',
          name: 'Zinger Burger Meal',
          price: 6.50,
          imagePath: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=500',
          description: 'Spicy crunchy fillet burger with fries and drink.',
          category: 'Fast Food • Chicken',
        ),
      ],
    ),
    Restaurant(
      id: '2',
      name: 'Mega Chicken',
      imageUrl: 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=500',
      category: 'Local & Continental',
      rating: 4.3,
      deliveryTime: '25-40 mins',
      menu: [
        FoodItem(
          id: 'm3',
          name: 'Jollof Rice & Turkey',
          price: 5.00,
          imagePath: 'https://images.unsplash.com/photo-1594998893017-36147fc3e01a?w=500',
          description: 'Smoky party jollof rice served with fried plantain.',
          category: 'Local & Continental',
        ),
      ],
    ),
    Restaurant(
      id: '3',
      name: 'The Place Restaurant',
      imageUrl: 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=500',
      category: 'Nigerian • Grill',
      rating: 4.7,
      deliveryTime: '15-25 mins',
      menu: [
        FoodItem(
          id: 'm4',
          name: 'Ofada Rice & Special Sauce',
          price: 7.20,
          imagePath: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=500',
          description: 'Native ofada rice served with assorted meats and designer stew.',
          category: 'Nigerian • Grill',
        ),
      ],
    ),
  ];

  void _showFoodDetails(BuildContext context, FoodItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => FoodDetailsSheet(
        item: item,
        onAddToCart: (food, qty) {
          Provider.of<CartProvider>(context, listen: false).addItem(food, qty);

          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${food.name} added to cart!',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              backgroundColor: const Color(0xFF8B68F0),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.only(left: 20, right: 20, bottom: 105),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  void _openAIAssistant(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const AIAssistantSheet(),
    );
  }

  Widget _buildImageFallback(Color brandPurple) {
    return Container(
      height: 85,
      color: brandPurple.withValues(alpha: 0.1),
      child: Icon(Icons.fastfood, color: brandPurple),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final currentBanner = _banners[_bannerIndex];
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.themeMode == ThemeMode.dark ||
        (themeProvider.themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar with Borderless Flag Selector, Functional Theme Toggle, Cart & Notifications
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => _showCountrySelector(context),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_selectedFlag, style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 2),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: brandPurple),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Functional Theme Toggle Button
                      IconButton(
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        icon: Icon(
                          isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                          color: brandPurple,
                          size: 24,
                        ),
                        onPressed: () {
                          // Toggle between Light and Dark mode
                          ThemeMode newMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
                          themeProvider.setThemeMode(newMode);
                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Theme changed to ${newMode == ThemeMode.dark ? 'Dark' : 'Light'} mode"),
                              duration: const Duration(seconds: 1),
                              backgroundColor: brandPurple,
                            ),
                          );
                        },
                      ),
                      Consumer<CartProvider>(
                        builder: (context, cart, child) {
                          return Stack(
                            children: [
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                icon: const Icon(
                                  Icons.shopping_bag_outlined,
                                  color: brandPurple,
                                  size: 25,
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const CartScreen(),
                                    ),
                                  );
                                },
                              ),
                              if (cart.itemCount > 0)
                                Positioned(
                                  right: 4,
                                  top: 2,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${cart.itemCount}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(width: 2),
                      IconButton(
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.only(left: 6),
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          color: brandPurple,
                          size: 25,
                        ),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Search Bar Trigger
              GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DashboardScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: brandPurple.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.search,
                        color: brandPurple.withValues(alpha: 0.6),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Search meals or restaurants in $_selectedCountry...",
                        style: TextStyle(
                          color: brandPurple.withValues(alpha: 0.5),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Rotating Fresh Picks Banner (Clean title without country prefix)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                child: Container(
                  key: ValueKey<int>(_bannerIndex),
                  width: double.infinity,
                  height: 140,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    image: DecorationImage(
                      image: AssetImage(currentBanner['image']!),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.75),
                          Colors.transparent,
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Text(currentBanner['flag']!, style: const TextStyle(fontSize: 15)),
                            const SizedBox(width: 6),
                            Text(
                              currentBanner['title']!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentBanner['subtitle']!,
                          style: const TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF332927),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            "Shop Now",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // Categories Header with Sector Dropdown (FOOD, MEDICAL, etc.)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "CATEGORIES",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: Colors.grey,
                    ),
                  ),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedSector,
                      icon: const Icon(Icons.arrow_drop_down, color: brandPurple),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: brandPurple),
                      items: _sectors.map((String sector) {
                        return DropdownMenuItem<String>(
                          value: sector,
                          child: Text(sector.toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedSector = newValue;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Categories Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: appCategories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.0,
                ),
                itemBuilder: (context, index) {
                  final cat = appCategories[index];
                  return _buildCategoryTile(context, cat);
                },
              ),

              const SizedBox(height: 22),

              // Restaurants Section Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Restaurants in $_selectedCountry",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RestaurantDiscoveryScreen(),
                        ),
                      );
                    },
                    child: Row(
                      children: const [
                        Text(
                          "View All",
                          style: TextStyle(
                            fontSize: 13,
                            color: brandPurple,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: brandPurple,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Horizontal Restaurants List
              SizedBox(
                height: 160,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: nearbyRestaurants.length,
                  itemBuilder: (context, index) {
                    final restaurant = nearbyRestaurants[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VendorDetailScreen(restaurant: restaurant),
                          ),
                        );
                      },
                      child: Container(
                        width: 220,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: brandPurple.withValues(alpha: 0.3),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(15),
                              ),
                              child: Image.network(
                                restaurant.imageUrl,
                                height: 95,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (ctx, err, stack) => Container(
                                  height: 95,
                                  color: brandPurple.withValues(alpha: 0.1),
                                  child: const Icon(
                                    Icons.store,
                                    color: brandPurple,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    restaurant.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                        size: 13,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${restaurant.rating}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.access_time,
                                        color: Colors.grey,
                                        size: 13,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        restaurant.deliveryTime,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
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
                    );
                  },
                ),
              ),

              const SizedBox(height: 22),

              // Available Meals Header with View All navigation
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Available Meals",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CategoryDetailScreen(
                            category: appCategories.first,
                          ),
                        ),
                      );
                    },
                    child: Row(
                      children: const [
                        Text(
                          "View All",
                          style: TextStyle(
                            fontSize: 13,
                            color: brandPurple,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: brandPurple,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Redesigned Available Meals Section (Modern Horizontal Cards)
              FutureBuilder<List<FoodItem>>(
                future: ProductService.fetchProducts(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 24.0),
                        child: CircularProgressIndicator(color: brandPurple),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      child: Text(
                        "Failed to load meals: ${snapshot.error}",
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  final rawProducts = snapshot.data ?? [];
                  final products = rawProducts.isNotEmpty
                      ? rawProducts.take(7).toList()
                      : appCategories.expand((c) => c.items).take(7).toList();

                  if (products.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.0),
                      child: Text("No meals available right now."),
                    );
                  }

                  return SizedBox(
                    height: 215,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final item = products[index];
                        return GestureDetector(
                          onTap: () => _showFoodDetails(context, item),
                          child: Container(
                            width: 155,
                            margin: const EdgeInsets.only(right: 14),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: brandPurple.withValues(alpha: 0.25),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                  child: SizedBox(
                                    height: 110,
                                    width: double.infinity,
                                    child: item.imagePath.startsWith('http')
                                        ? Image.network(
                                            item.imagePath,
                                            fit: BoxFit.cover,
                                            errorBuilder: (ctx, err, stack) => _buildImageFallback(brandPurple),
                                          )
                                        : Image.asset(
                                            item.imagePath.isNotEmpty ? item.imagePath : "assets/imageseven.jpg",
                                            fit: BoxFit.cover,
                                            errorBuilder: (ctx, err, stack) => _buildImageFallback(brandPurple),
                                          ),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          item.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              _formatPrice(item.price),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                                color: brandPurple,
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: brandPurple.withValues(alpha: 0.1),
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.add,
                                                size: 16,
                                                color: brandPurple,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),

              const SizedBox(height: 110),
            ],
          ),
        ),
      ),
      // Bouncing AI Assistant Button
      floatingActionButton: AnimatedBuilder(
        animation: _bounceAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _bounceAnimation.value),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 70.0),
              child: FloatingActionButton(
                onPressed: () => _openAIAssistant(context),
                backgroundColor: brandPurple,
                elevation: 4,
                child: const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 26),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: const FloatingNavBar(selectedIndex: 0),
    );
  }

  Widget _buildCategoryTile(BuildContext context, CategoryData cat) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CategoryDetailScreen(category: cat),
                ),
              );
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  cat.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, stack) => Container(
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.category, color: Colors.grey),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.7),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      cat.name ?? '',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}