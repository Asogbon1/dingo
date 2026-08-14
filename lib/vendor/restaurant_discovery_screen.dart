import 'package:dingo/models/food_item.dart';
import 'package:flutter/material.dart';
import 'package:dingo/main.dart'; // Access global supabase client
import 'package:dingo/models/restaurant_model.dart';
import 'package:dingo/vendor/vendor_detail_screen.dart';

class RestaurantDiscoveryScreen extends StatefulWidget {
  const RestaurantDiscoveryScreen({super.key});

  @override
  State<RestaurantDiscoveryScreen> createState() => _RestaurantDiscoveryScreenState();
}

class _RestaurantDiscoveryScreenState extends State<RestaurantDiscoveryScreen> {
  // Filter & Search States
  String selectedState = 'Lagos';
  String selectedLga = 'Ikorodu';
  double closenessRadius = 5.0; // in kilometers
  String searchQuery = '';
  
  bool _isLoading = true;
  List<Restaurant> _restaurants = [];

  // Mock data for States and LGAs in Nigeria
  final Map<String, List<String>> nigeriaLocations = {
    'Lagos': ['Ikorodu', 'Ikeja', 'Lekki', 'Surulere', 'Yaba', 'Eti-Osa'],
    'Ogun': ['Abeokuta North', 'Abeokuta South', 'Sagamu', 'Ota'],
    'Oyo': ['Ibadan North', 'Ibadan South-West', 'Egbeda'],
  };

  @override
  void initState() {
    super.initState();
    _fetchRestaurantsAndMenus();
  }

  Future<void> _fetchRestaurantsAndMenus() async {
    try {
      // 1. Fetch live restaurants from Supabase
      final resList = await supabase.from('restaurants').select('*');
      
      // 2. Fetch live products/meals from Supabase
      final productList = await supabase.from('products').select('*');

      List<Restaurant> loadedRestaurants = [];

      for (var r in resList) {
        String restId = r['id'].toString();
        
        // Filter products belonging to this restaurant if you have a restaurant_id on products, 
        // otherwise map all products or map accordingly
        // Map products to FoodItem objects
        List<FoodItem> restProducts = productList
            .where((p) => p['restaurant_id'] == restId || p['restaurant_id'] == null)
            .map((p) => FoodItem(
                  id: p['id']?.toString() ?? '',
                  name: p['name']?.toString() ?? 'Meal',
                  description: p['description']?.toString() ?? '',
                  price: double.tryParse((p['price'] ?? 0.0).toString()) ?? 0.0,
                  imagePath: p['image_url']?.toString() ?? r['image_url'] ?? '',
                  category: p['category']?.toString() ?? r['category'] ?? '',
                  restaurantId: p['restaurant_id']?.toString(),
                ))
            .toList();

        loadedRestaurants.add(
          Restaurant(
            id: restId,
            name: r['name'] ?? 'Kitchen Partner',
            imageUrl: r['image_url'] ?? 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=500',
            category: r['category'] ?? 'General • Meals',
            rating: 4.5,
            deliveryTime: '20-30 mins',
            menu: restProducts, // Matches List<FoodItem> perfectly!
          ),
        );
      }

      setState(() {
        _restaurants = loadedRestaurants;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching discovery data: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // Filter list based on search query
    final filteredRestaurants = _restaurants.where((r) {
      return r.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
             r.category.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: brandPurple),
        title: Text(
          "Select Location & Restaurants",
          style: TextStyle(
            color: isDark ? brandPurple : brandPurple,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: brandPurple))
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                // Search Bar Container
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1B1428) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: isDark ? Border.all(color: Colors.white24) : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: TextField(
                    onChanged: (val) => setState(() => searchQuery = val),
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(
                      hintText: "Search restaurants or cuisines...",
                      hintStyle: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
                      prefixIcon: const Icon(Icons.search, color: brandPurple),
                      border: InputBorder.none,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Facebook-style Composer / Filter Card Container
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1B1428) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: isDark ? Border.all(color: Colors.white24) : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: brandPurple.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.tune_rounded, color: brandPurple, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "Filter by Proximity & Area",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Divider(
                          height: 1,
                          color: isDark ? Colors.white24 : const Color(0xFFEEEEEE),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedState,
                              isExpanded: true,
                              dropdownColor: isDark ? const Color(0xFF251C37) : Colors.white,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                              decoration: InputDecoration(
                                labelText: 'State',
                                labelStyle: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? Colors.white60 : Colors.grey,
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                filled: true,
                                fillColor: isDark ? const Color(0xFF110C1D) : const Color(0xFFF7F8FA),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: isDark
                                      ? BorderSide(color: Colors.white24)
                                      : BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: isDark
                                      ? BorderSide(color: Colors.white24)
                                      : BorderSide.none,
                                ),
                              ),
                              items: nigeriaLocations.keys.map((state) {
                                return DropdownMenuItem(
                                  value: state,
                                  child: Text(
                                    state,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() {
                                  selectedState = val!;
                                  selectedLga = nigeriaLocations[selectedState]!.first;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedLga,
                              isExpanded: true,
                              dropdownColor: isDark ? const Color(0xFF251C37) : Colors.white,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                              decoration: InputDecoration(
                                labelText: 'LGA / Area',
                                labelStyle: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? Colors.white60 : Colors.grey,
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                filled: true,
                                fillColor: isDark ? const Color(0xFF110C1D) : const Color(0xFFF7F8FA),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: isDark
                                      ? BorderSide(color: Colors.white24)
                                      : BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: isDark
                                      ? BorderSide(color: Colors.white24)
                                      : BorderSide.none,
                                ),
                              ),
                              items: (nigeriaLocations[selectedState] ?? []).map((lga) {
                                return DropdownMenuItem(
                                  value: lga,
                                  child: Text(
                                    lga,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() {
                                  selectedLga = val!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Closeness Radius",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: brandPurple.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              "${closenessRadius.toStringAsFixed(1)} km",
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: brandPurple,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 4,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                        ),
                        child: Slider(
                          value: closenessRadius,
                          min: 1.0,
                          max: 20.0,
                          divisions: 19,
                          activeColor: brandPurple,
                          inactiveColor: brandPurple.withValues(alpha: 0.2),
                          onChanged: (val) {
                            setState(() {
                              closenessRadius = val;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Restaurants in $selectedLga, $selectedState (Within ${closenessRadius.toStringAsFixed(0)}km)",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                      const Icon(Icons.feed_outlined, size: 16, color: Colors.grey),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // Dynamic Restaurant Feed Stream
                filteredRestaurants.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Center(
                          child: Text(
                            "No restaurants found matching your search.",
                            style: TextStyle(
                              color: isDark ? Colors.white60 : Colors.grey,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredRestaurants.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final restaurant = filteredRestaurants[index];
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1B1428) : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: isDark ? Border.all(color: Colors.white24) : null,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 20,
                                        backgroundColor: brandPurple.withValues(alpha: 0.1),
                                        backgroundImage: NetworkImage(restaurant.imageUrl),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              restaurant.name,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: isDark ? Colors.white : Colors.black87,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              restaurant.category,
                                              style: TextStyle(
                                                color: isDark ? Colors.white60 : Colors.grey.shade600,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.star, color: Colors.amber, size: 12),
                                            const SizedBox(width: 3),
                                            Text(
                                              '${restaurant.rating}',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: isDark ? Colors.white : Colors.black87,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => VendorDetailScreen(restaurant: restaurant),
                                      ),
                                    );
                                  },
                                  child: Stack(
                                    alignment: Alignment.bottomRight,
                                    children: [
                                      Image.network(
                                        restaurant.imageUrl,
                                        height: 200,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (ctx, err, stack) => Container(
                                          height: 200,
                                          color: brandPurple.withValues(alpha: 0.1),
                                          child: const Center(
                                            child: Icon(Icons.store, color: brandPurple, size: 48),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        margin: const EdgeInsets.all(10),
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.7),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.access_time_rounded, color: Colors.white, size: 12),
                                            const SizedBox(width: 4),
                                            Text(
                                              restaurant.deliveryTime,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Divider(
                                  height: 1,
                                  color: isDark ? Colors.white24 : const Color(0xFFEEEEEE),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: TextButton.icon(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => VendorDetailScreen(restaurant: restaurant),
                                              ),
                                            );
                                          },
                                          icon: const Icon(Icons.restaurant_menu_rounded, size: 18, color: brandPurple),
                                          label: const Text(
                                            "View Menu",
                                            style: TextStyle(
                                              color: brandPurple,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        height: 20,
                                        width: 1,
                                        color: isDark ? Colors.white24 : const Color(0xFFEEEEEE),
                                      ),
                                      Expanded(
                                        child: TextButton.icon(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => VendorDetailScreen(restaurant: restaurant),
                                              ),
                                            );
                                          },
                                          icon: const Icon(Icons.directions_bike_rounded, size: 18, color: brandPurple),
                                          label: const Text(
                                            "Order Now",
                                            style: TextStyle(
                                              color: brandPurple,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ],
            ),
    );
  }
}