import 'package:flutter/material.dart';
import 'package:dingo/models/restaurant_model.dart';
import 'package:dingo/vendor/vendor_detail_screen.dart';

class RestaurantDiscoveryScreen extends StatefulWidget {
  const RestaurantDiscoveryScreen({super.key});

  @override
  State<RestaurantDiscoveryScreen> createState() => _RestaurantDiscoveryScreenState();
}

class _RestaurantDiscoveryScreenState extends State<RestaurantDiscoveryScreen> {
  // Filter States
  String selectedState = 'Lagos';
  String selectedLga = 'Ikorodu';
  double closenessRadius = 5.0; // in kilometers

  // Mock data for States and LGAs in Nigeria
  final Map<String, List<String>> nigeriaLocations = {
    'Lagos': ['Ikorodu', 'Ikeja', 'Lekki', 'Surulere', 'Yaba', 'Eti-Osa'],
    'Ogun': ['Abeokuta North', 'Abeokuta South', 'Sagamu', 'Ota'],
    'Oyo': ['Ibadan North', 'Ibadan South-West', 'Egbeda'],
  };

  // Mock Restaurants Dataset with working image URLs
  final List<Restaurant> allRestaurants = [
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
      name: 'Dingo House Kitchen (HQ)',
      imageUrl: 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=500',
      category: 'House Special • Multi-Cuisine',
      rating: 4.9,
      deliveryTime: '10-15 mins',
      menu: [],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    const Color fbBackground = Color(0xFFF0F2F5); // Facebook-inspired light gray background
    const Color fbCardColor = Colors.white;

    return Scaffold(
      backgroundColor: fbBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: brandPurple),
        title: const Text(
          "Select Location & Restaurants",
          style: TextStyle(color: brandPurple, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          // Facebook-style Composer / Filter Card Container
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: fbCardColor,
              borderRadius: BorderRadius.circular(12),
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
                    const Text(
                      "Filter by Proximity & Area",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.0),
                  child: Divider(height: 1, color: Color(0xFFEEEEEE)),
                ),
                Row(
                  children: [
                    // State Dropdown
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedState,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'State',
                          labelStyle: const TextStyle(fontSize: 13, color: Colors.grey),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          filled: true,
                          fillColor: const Color(0xFFF7F8FA),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: nigeriaLocations.keys.map((state) {
                          return DropdownMenuItem(value: state, child: Text(state, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)));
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
                    // LGA Dropdown
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedLga,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'LGA / Area',
                          labelStyle: const TextStyle(fontSize: 13, color: Colors.grey),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          filled: true,
                          fillColor: const Color(0xFFF7F8FA),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: (nigeriaLocations[selectedState] ?? []).map((lga) {
                          return DropdownMenuItem(value: lga, child: Text(lga, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)));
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
                // Closeness Slider Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Closeness Radius",
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black54),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: brandPurple.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "${closenessRadius.toStringAsFixed(1)} km",
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: brandPurple),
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

          // Section Feed Title Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "Restaurants in $selectedLga, $selectedState (Within ${closenessRadius.toStringAsFixed(0)}km)",
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ),
                const Icon(Icons.feed_outlined, size: 16, color: Colors.grey),
              ],
            ),
          ),

          const SizedBox(height: 6),

          // Facebook-style Feed Stream of Restaurant Cards
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: allRestaurants.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final restaurant = allRestaurants[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: fbCardColor,
                  borderRadius: BorderRadius.circular(12),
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
                    // Feed Header: Restaurant Info Profile Row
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
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  restaurant.category,
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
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
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Feed Media Banner (Clickable to open vendor details)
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
                              child: const Center(child: Icon(Icons.store, color: brandPurple, size: 48)),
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
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Facebook-style Engagement Action Bar (Like, Comment, Share equivalents)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.local_fire_department, color: Colors.orange.shade700, size: 16),
                              const SizedBox(width: 4),
                              Text("Popular Nearby", style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
                            ],
                          ),
                          Text("Delivery Available", style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFEEEEEE)),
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
                              label: const Text("View Menu", style: TextStyle(color: brandPurple, fontSize: 13, fontWeight: FontWeight.w600)),
                            ),
                          ),
                          Container(height: 20, width: 1, color: const Color(0xFFEEEEEE)),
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
                              label: const Text("Order Now", style: TextStyle(color: brandPurple, fontSize: 13, fontWeight: FontWeight.w600)),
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