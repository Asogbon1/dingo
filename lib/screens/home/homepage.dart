import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:dingo/screens/home/dashboardscreen.dart';
import 'package:dingo/screens/cart/cartscreen.dart';
import 'package:dingo/screens/home/category_detail_screen.dart';
import 'package:dingo/screens/notifications/notifications_screen.dart';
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

// Import your modular service screens
import 'services/grocery_service_screen.dart';
import 'services/shops_service_screen.dart';
import 'services/pharmacy_service_screen.dart';
import 'services/beauty_service_screen.dart';
import 'services/package_delivery_screen.dart';
import 'services/party_order_screen.dart';

import 'dart:async';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  final String _selectedCountry = 'Nigeria';
  final String _selectedFlag = '🇳🇬';
  final String _currencySymbol = '₦';
  final double _currencyRate = 1200.0;

  String _currentAddress = "Detecting location...";
  bool _isLoadingLocation = true;

  String _selectedService = 'Food';
  final List<Map<String, dynamic>> _services = [
    {'name': 'Food', 'icon': Icons.fastfood_rounded},
    {'name': 'Groceries', 'icon': Icons.local_grocery_store_rounded},
    {'name': 'Shops', 'icon': Icons.storefront_rounded},
    {'name': 'Pharmacy', 'icon': Icons.local_pharmacy_rounded},
    {'name': 'Beauty', 'icon': Icons.spa_rounded},
    {'name': 'Package Delivery', 'icon': Icons.local_shipping_rounded},
    {'name': 'Party Order', 'icon': Icons.celebration_rounded},
  ];

  final PageController _servicesPageController = PageController(viewportFraction: 0.38);
  final PageController _restaurantsPageController = PageController(viewportFraction: 0.75);
  final PageController _mealsPageController = PageController(viewportFraction: 0.48);

  int _servicesCurrentIndex = 0;
  int _restaurantsCurrentIndex = 0;
  int _mealsCurrentIndex = 0;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSearching = false;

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

  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  late Future<List<FoodItem>> _availableMealsFuture;

  @override
  void initState() {
    super.initState();
    
    _searchController.clear();
    _searchQuery = '';
    _isSearching = false;

    _availableMealsFuture = ProductService.fetchProducts();
    _determineUserLocation();

    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        setState(() {
          _bannerIndex = (_bannerIndex + 1) % _banners.length;
        });
      }
    });

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: 0.0, end: -8.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  Future<void> _determineUserLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _currentAddress = "Location disabled";
          _isLoadingLocation = false;
        });
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _currentAddress = "Permission denied";
            _isLoadingLocation = false;
          });
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _currentAddress = "Location restricted";
          _isLoadingLocation = false;
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          String? street = place.street;
          String? thoroughfare = place.thoroughfare;
          String? subLocality = place.subLocality;
          String? locality = place.locality;

          if (street != null && street.isNotEmpty) {
            _currentAddress = street;
          } else if (thoroughfare != null && thoroughfare.isNotEmpty) {
            _currentAddress = thoroughfare;
          } else if (subLocality != null && subLocality.isNotEmpty) {
            _currentAddress = subLocality;
          } else {
            _currentAddress = locality ?? 'Current Location';
          }

          if (locality != null && locality.isNotEmpty && _currentAddress != locality) {
            _currentAddress = "$_currentAddress, $locality";
          }

          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      setState(() {
        _currentAddress = "Ikorodu, Lagos"; 
        _isLoadingLocation = false;
      });
    }
  }

  @override
  void dispose() {
    _bannerTimer.cancel();
    _bounceController.dispose();
    _searchController.dispose();
    _servicesPageController.dispose();
    _restaurantsPageController.dispose();
    _mealsPageController.dispose();
    super.dispose();
  }

  String _formatPrice(double baseUsdPrice) {
    double converted = baseUsdPrice * _currencyRate;
    if (_currencySymbol == '₦') {
      return '$_currencySymbol${converted.toStringAsFixed(0)}';
    } else {
      return '$_currencySymbol${converted.toStringAsFixed(2)}';
    }
  }

  void _navigateToServicePage(String serviceName) {
    setState(() {
      _selectedService = serviceName;
    });

    Widget destinationScreen;

    switch (serviceName) {
      case 'Food':
        destinationScreen = const RestaurantDiscoveryScreen();
        break;
      case 'Groceries':
        destinationScreen = GroceryServiceScreen();
        break;
      case 'Shops':
        destinationScreen = ShopsServiceScreen();
        break;
      case 'Pharmacy':
        destinationScreen = PharmacyServiceScreen();
        break;
      case 'Beauty':
        destinationScreen = BeautyServiceScreen();
        break;
      case 'Package Delivery':
        destinationScreen = const PackageDeliveryScreen();
        break;
      case 'Party Order':
        destinationScreen = const PartyOrderScreen();
        break;
      default:
        destinationScreen = const RestaurantDiscoveryScreen();
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => destinationScreen),
    );
  }

  final List<Restaurant> nearbyRestaurants = [
    Restaurant(
      id: '1',
      name: 'KFC - Ikorodu Road',
      imageUrl: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=500',
      category: 'Fast Food • Chicken',
      rating: 4.5,
      deliveryTime: '20-30 mins',
      menu: [],
    ),
    Restaurant(
      id: '2',
      name: 'Mega Chicken',
      imageUrl: 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=500',
      category: 'Local & Continental',
      rating: 4.3,
      deliveryTime: '25-40 mins',
      menu: [],
    ),
    Restaurant(
      id: '3',
      name: 'The Place Restaurant',
      imageUrl: 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=500',
      category: 'Nigerian • Grill',
      rating: 4.7,
      deliveryTime: '15-25 mins',
      menu: [],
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
              margin: const EdgeInsets.only(left: 20, right: 20, bottom: 95),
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

  Widget _buildTappableDotIndicator(int itemCount, int currentIndex, Color activeColor, Function(int) onTapDot) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(itemCount, (index) {
        return GestureDetector(
          onTap: () => onTapDot(index),
          child: Container(
            width: currentIndex == index ? 16 : 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              color: currentIndex == index
                  ? activeColor
                  : activeColor.withValues(alpha: 0.25),
            ),
          ),
        );
      }),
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
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _isLoadingLocation = true);
                            _determineUserLocation(); 
                          },
                          child: Row(
                            children: [
                              const Icon(Icons.location_on_rounded, color: brandPurple, size: 22),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Delivering to",
                                      style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500),
                                    ),
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            _currentAddress,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: isDarkMode ? Colors.white : Colors.black87,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 2),
                                        if (_isLoadingLocation)
                                          const SizedBox(
                                            width: 10,
                                            height: 10,
                                            child: CircularProgressIndicator(strokeWidth: 2, color: brandPurple),
                                          )
                                        else
                                          const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: brandPurple),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            icon: Icon(
                              isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                              color: brandPurple,
                              size: 24,
                            ),
                            onPressed: () {
                              ThemeMode newMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
                              themeProvider.setThemeMode(newMode);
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
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const NotificationsScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Instant Live Search Bar
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: brandPurple.withValues(alpha: 0.5),
                      ),
                      color: Theme.of(context).cardColor,
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value.trim().toLowerCase();
                          _isSearching = _searchQuery.isNotEmpty;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: "Search meals or categories...",
                        hintStyle: TextStyle(
                          color: brandPurple.withValues(alpha: 0.5),
                          fontSize: 14,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: brandPurple.withValues(alpha: 0.6),
                          size: 20,
                        ),
                        suffixIcon: _isSearching
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                                onPressed: () {
                                  setState(() {
                                    _searchController.clear();
                                    _searchQuery = '';
                                    _isSearching = false;
                                  });
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (_isSearching) ...[
                    const Text(
                      "SEARCH RESULTS",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder<List<FoodItem>>(
                      future: ProductService.fetchProducts(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator(color: brandPurple));
                        }

                        final allProducts = snapshot.data ?? [];
                        final matchedProducts = allProducts.where((item) {
                          return item.name.toLowerCase().contains(_searchQuery) ||
                              item.category.toLowerCase().contains(_searchQuery) ||
                              item.description.toLowerCase().contains(_searchQuery);
                        }).toList();

                        if (matchedProducts.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            alignment: Alignment.center,
                            child: Text(
                              "No results found for '$_searchQuery'",
                              style: const TextStyle(color: Colors.grey, fontSize: 13),
                            ),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: matchedProducts.length,
                          itemBuilder: (context, index) {
                            final food = matchedProducts[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: brandPurple.withValues(alpha: 0.2)),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    food.imagePath.startsWith('http') ? food.imagePath : '',
                                    width: 45,
                                    height: 45,
                                    fit: BoxFit.cover,
                                    errorBuilder: (c, e, s) => Image.asset(
                                      food.imagePath.isNotEmpty && !food.imagePath.startsWith('http')
                                          ? food.imagePath
                                          : 'assets/imageseven.jpg',
                                      width: 45,
                                      height: 45,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                title: Text(food.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                subtitle: Text('${food.category} • ${_formatPrice(food.price)}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                trailing: const Icon(Icons.chevron_right, size: 18, color: brandPurple),
                                onTap: () => _showFoodDetails(context, food),
                              ),
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 24),
                  ],

                  // Rotating Fresh Picks Banner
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

                  const SizedBox(height: 8),

                  _buildTappableDotIndicator(_banners.length, _bannerIndex, brandPurple, (index) {
                    setState(() => _bannerIndex = index);
                  }),

                  const SizedBox(height: 18),

                  const Text(
                    "EXPLORE SERVICES",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 10),

                  SizedBox(
                    height: 90,
                    child: PageView.builder(
                      controller: _servicesPageController,
                      padEnds: false,
                      onPageChanged: (index) => setState(() => _servicesCurrentIndex = index),
                      itemCount: _services.length,
                      itemBuilder: (context, index) {
                        final service = _services[index];
                        final isSelected = _selectedService == service['name'];
                        return Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: GestureDetector(
                            onTap: () => _navigateToServicePage(service['name']),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                              decoration: BoxDecoration(
                                color: isSelected ? brandPurple : (isDarkMode ? const Color(0xFF1E1E1E) : Colors.white),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected ? brandPurple : brandPurple.withValues(alpha: 0.2),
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
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    service['icon'],
                                    color: isSelected ? Colors.white : brandPurple,
                                    size: 26,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    service['name'],
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildTappableDotIndicator(_services.length, _servicesCurrentIndex, brandPurple, (index) {
                    _servicesPageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }),

                  const SizedBox(height: 18),

                  const Text(
                    "CATEGORIES",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 10),

                  GridView.builder(
                    padding: EdgeInsets.zero, 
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

                  // 🔥 Spacing specifically adjusted to 7
                  const SizedBox(height: 7),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Restaurants near you",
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

                  const SizedBox(height: 10),

                  SizedBox(
                    height: 160,
                    child: PageView.builder(
                      controller: _restaurantsPageController,
                      padEnds: false,
                      onPageChanged: (index) => setState(() => _restaurantsCurrentIndex = index),
                      itemCount: nearbyRestaurants.length,
                      itemBuilder: (context, index) {
                        final restaurant = nearbyRestaurants[index];
                        return Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => VendorDetailScreen(restaurant: restaurant),
                                ),
                              );
                            },
                            child: Container(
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
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildTappableDotIndicator(nearbyRestaurants.length, _restaurantsCurrentIndex, brandPurple, (index) {
                    _restaurantsPageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }),

                  const SizedBox(height: 12),

                  // Available Meals Header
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
                              builder: (_) => const DashboardScreen(),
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

                  const SizedBox(height: 10),

                  FutureBuilder<List<FoodItem>>(
                    future: _availableMealsFuture, 
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 24.0),
                            child: CircularProgressIndicator(color: brandPurple),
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
                        child: PageView.builder(
                          controller: _mealsPageController,
                          padEnds: false,
                          onPageChanged: (index) => setState(() => _mealsCurrentIndex = index),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final item = products[index];
                            return Padding(
                              padding: const EdgeInsets.only(right: 12.0),
                              child: GestureDetector(
                                onTap: () => _showFoodDetails(context, item),
                                child: Container(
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
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _buildTappableDotIndicator(7, _mealsCurrentIndex, brandPurple, (index) {
                    _mealsPageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }),

                  const SizedBox(height: 0),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _bounceAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _bounceAnimation.value),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 0.0),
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