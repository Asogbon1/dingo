import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dingo/providers/cart_provider.dart';
import 'package:dingo/models/food_item.dart';
import 'package:dingo/models/category_model.dart';
import 'package:dingo/widgets/food_details_sheet.dart';

class CategoryDetailScreen extends StatefulWidget {
  final CategoryData category;

  const CategoryDetailScreen({super.key, required this.category});

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  late String _selectedSubFilter;
  late List<String> _subCategories;

  // Top Ad Carousel controllers & state
  final PageController _adCarouselController = PageController();
  int _currentAdIndex = 0;
  Timer? _adTimer;

  final List<Map<String, String>> _promoBanners = [
    {
      "title": "Super Saver Bundles",
      "subtitle": "Save big with our exclusive paired value boxes & combos!",
      "image": "https://images.unsplash.com/photo-1594212699903-ec8a3eca50f5?auto=format&fit=crop&w=800&q=80",
    },
    {
      "title": "Weekend Feast Special",
      "subtitle": "Get free fries & drinks on all family combo orders above \$30!",
      "image": "https://images.unsplash.com/photo-1550547660-d9450f859349?auto=format&fit=crop&w=800&q=80",
    },
    {
      "title": "Midnight Munchies",
      "subtitle": "Late-night cravings? Enjoy lightning-fast delivery on all platters.",
      "image": "https://images.unsplash.com/photo-1527477396000-e27163b481c2?auto=format&fit=crop&w=800&q=80",
    },
  ];

  @override
  void initState() {
    super.initState();
    
    String catTitle = widget.category.title.toLowerCase();
    if (catTitle.contains('drink')) {
      _subCategories = ['All', 'Cold Drinks', 'Smoothies', 'Mojitos', 'Water'];
    } else if (catTitle.contains('burger')) {
      _subCategories = ['All', 'Beef Burgers', 'Chicken Burgers', 'Double Patty', 'Veggie'];
    } else if (catTitle.contains('health')) {
      _subCategories = ['All', 'Salads', 'Protein Bowls', 'Vegan', 'Fresh Juices'];
    } else if (catTitle.contains('fast food')) {
      _subCategories = ['All', 'Beef Burgers', 'Crispy Chicken', 'Fries & Wings', 'Value Meals'];
    } else {
      _subCategories = ['All', 'Veg Combo', 'Family Box', 'Meat Lovers', 'Drinks & Sides'];
    }
    
    _selectedSubFilter = _subCategories[0];

    _adTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_adCarouselController.hasClients) {
        int nextPage = (_currentAdIndex + 1) % _promoBanners.length;
        _adCarouselController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _adTimer?.cancel();
    _adCarouselController.dispose();
    super.dispose();
  }

  /// Safe Image Renderer handling network URLs and local asset paths cleanly
  Widget _buildSafeImage(String path, {double? width, double? height, BoxFit fit = BoxFit.cover}) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => Container(
          color: Colors.grey.shade200,
          child: const Icon(Icons.broken_image, color: Colors.grey),
        ),
      );
    } else {
      String assetPath = path.isNotEmpty ? path : 'assets/imageseven.jpg';
      return Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => Container(
          color: Colors.grey.shade200,
          child: const Icon(Icons.fastfood, color: Color(0xFF8B68F0)),
        ),
      );
    }
  }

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
              margin: const EdgeInsets.only(left: 16, right: 16, bottom: 24),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  /// 🔥 GUARANTEES PRODUCTS EXIST IN EVERY TAB BY COMBINING REAL DB ITEMS WITH EXTENSIVE DUMMY FALLBACKS
  List<FoodItem> _getDynamicItems() {
    List<FoodItem> fallbackItems = [];
    String catTitle = widget.category.title.toLowerCase();
    
    if (catTitle.contains('drink')) {
      fallbackItems = [
        FoodItem(id: 'd1', name: 'Iced Hibiscus Tea', description: 'Cold brewed with fresh citrus & mint.', price: 3.50, imagePath: 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?auto=format&fit=crop&w=600&q=80', category: 'Cold Drinks'),
        FoodItem(id: 'd2', name: 'Iced Cold Coca-Cola', description: 'Chilled 50cl classic coke bottle.', price: 2.50, imagePath: 'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?auto=format&fit=crop&w=600&q=80', category: 'Cold Drinks'),
        FoodItem(id: 'd3', name: 'Tropical Mango Smoothie', description: 'Freshly blended ripe mangoes & yogurt.', price: 5.00, imagePath: 'https://images.unsplash.com/photo-1553530666-ba11a7da3888?auto=format&fit=crop&w=600&q=80', category: 'Smoothies'),
        FoodItem(id: 'd4', name: 'Berry Blast Smoothie', description: 'Mixed berries with a touch of honey.', price: 5.50, imagePath: 'https://images.unsplash.com/photo-1505252585461-04db1eb84625?auto=format&fit=crop&w=600&q=80', category: 'Smoothies'),
        FoodItem(id: 'd5', name: 'Virgin Mint Mojito', description: 'Refreshing lime, mint, and soda.', price: 4.50, imagePath: 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?auto=format&fit=crop&w=600&q=80', category: 'Mojitos'),
        FoodItem(id: 'd6', name: 'Sparkling Spring Water', description: 'Pure natural mineral spring water.', price: 1.80, imagePath: 'https://images.unsplash.com/photo-1548839140-29a749e1cf4d?auto=format&fit=crop&w=600&q=80', category: 'Water'),
      ];
    } else if (catTitle.contains('burger') || catTitle.contains('fast food')) {
      fallbackItems = [
        FoodItem(id: 'b1', name: 'Ultimate Bacon Burger', description: 'Double flame-grilled beef & smoked bacon.', price: 11.50, imagePath: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=600&q=80', category: 'Beef Burgers'),
        FoodItem(id: 'b2', name: 'Classic Cheeseburger', description: 'Single patty with melted cheese & greens.', price: 8.50, imagePath: 'https://images.unsplash.com/photo-1586190848861-99aa4a171e90?auto=format&fit=crop&w=600&q=80', category: 'Beef Burgers'),
        FoodItem(id: 'b3', name: 'Crispy Zinger Chicken', description: 'Spicy crunchy chicken fillet with mayo.', price: 9.99, imagePath: 'https://images.unsplash.com/photo-1625813506062-0aeb1d7a094b?auto=format&fit=crop&w=600&q=80', category: 'Chicken Burgers'),
        FoodItem(id: 'b4', name: 'Monster Double Patty', description: 'Two massive patties stacked high with cheese.', price: 14.50, imagePath: 'https://images.unsplash.com/photo-1594212699903-ec8a3eca50f5?auto=format&fit=crop&w=600&q=80', category: 'Double Patty'),
        FoodItem(id: 'b5', name: 'Beyond Veggie', description: '100% plant-based patty with fresh avocado.', price: 12.00, imagePath: 'https://images.unsplash.com/photo-1520072959219-c595dc870360?auto=format&fit=crop&w=600&q=80', category: 'Veggie'),
        FoodItem(id: 'b6', name: 'Spicy Fried Chicken', description: '3 pieces of spicy crispy chicken.', price: 8.99, imagePath: 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?auto=format&fit=crop&w=600&q=80', category: 'Crispy Chicken'),
        FoodItem(id: 'b7', name: 'Loaded Fries & Wings', description: '6 BBQ wings paired with cheesy loaded fries.', price: 10.50, imagePath: 'https://images.unsplash.com/photo-1608039829572-78524f79c4c7?auto=format&fit=crop&w=600&q=80', category: 'Fries & Wings'),
        FoodItem(id: 'b8', name: 'Student Value Meal', description: 'Standard burger, small fries, and a chilled drink.', price: 8.99, imagePath: 'https://images.unsplash.com/photo-1550547660-d9450f859349?auto=format&fit=crop&w=600&q=80', category: 'Value Meals'),
      ];
    } else if (catTitle.contains('health')) {
      fallbackItems = [
        FoodItem(id: 'h1', name: 'Garden Green Salad', description: 'Fresh greens, cherry tomatoes, cucumbers.', price: 9.00, imagePath: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=600&q=80', category: 'Salads'),
        FoodItem(id: 'h2', name: 'Avocado Protein Bowl', description: 'Grilled chicken breast, quinoa, avocado slices.', price: 14.50, imagePath: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=600&q=80', category: 'Protein Bowls'),
        FoodItem(id: 'h3', name: 'Tofu Vegan Wrap', description: 'Grilled tofu and vegetables wrapped in tortilla.', price: 11.00, imagePath: 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?auto=format&fit=crop&w=600&q=80', category: 'Vegan'),
        FoodItem(id: 'h4', name: 'Green Detox Juice', description: 'Cold-pressed celery, green apple, and ginger.', price: 6.50, imagePath: 'https://images.unsplash.com/photo-1600271886742-f049cd451bba?auto=format&fit=crop&w=600&q=80', category: 'Fresh Juices'),
      ];
    } else {
      fallbackItems = [
        FoodItem(id: 'c1', name: 'Green Garden Veg Combo', description: 'Crispy plant-based patty, sweet potato fries.', price: 19.99, imagePath: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=600&q=80', category: 'Veg Combo'),
        FoodItem(id: 'c2', name: 'Mega Feast Box', description: '4 gourmet burgers, fries, drinks & wings.', price: 34.99, imagePath: 'https://images.unsplash.com/photo-1594212699903-ec8a3eca50f5?auto=format&fit=crop&w=600&q=80', category: 'Family Box'),
        FoodItem(id: 'c3', name: 'Carnivore Platter', description: 'Steak slices, BBQ wings, and smoked ribs.', price: 45.00, imagePath: 'https://images.unsplash.com/photo-1544025162-81111421550a?auto=format&fit=crop&w=600&q=80', category: 'Meat Lovers'),
        FoodItem(id: 'c4', name: 'Burger & Fries Side', description: 'Large fries with an icy drink.', price: 5.99, imagePath: 'https://images.unsplash.com/photo-1590947132387-155cc02f3212?auto=format&fit=crop&w=600&q=80', category: 'Drinks & Sides'),
      ];
    }

    // Combine real DB items with the fallback items so NO tab is ever left empty.
    List<FoodItem> combinedItems = [...widget.category.items, ...fallbackItems];

    if (_selectedSubFilter == 'All') {
      return combinedItems;
    }
    
    // Filter the merged master list based on the active tab
    return combinedItems.where((item) => item.category.toLowerCase() == _selectedSubFilter.toLowerCase()).toList();
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final displayItems = _getDynamicItems();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF120C1F) : const Color(0xFFF8F7FC),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1B1428) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: isDark ? brandPurple : Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.category.title,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Ad Carousel Banner
            SizedBox(
              height: 140,
              child: PageView.builder(
                controller: _adCarouselController,
                itemCount: _promoBanners.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentAdIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final banner = _promoBanners[index];
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: DecorationImage(
                        image: NetworkImage(banner["image"]!),
                        fit: BoxFit.cover,
                        colorFilter: ColorFilter.mode(
                          Colors.black.withOpacity(0.55),
                          BlendMode.darken,
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: brandPurple.withOpacity(0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.local_fire_department_rounded, color: Colors.amberAccent, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                banner["title"]!,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                banner["subtitle"]!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white70, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_promoBanners.length, (index) {
                bool isActive = _currentAdIndex == index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: 5,
                  width: isActive ? 16 : 5,
                  decoration: BoxDecoration(
                    color: isActive ? brandPurple : (isDark ? Colors.white24 : Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),

            // Horizontal Filter Chips
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: _subCategories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _subCategories[index];
                  bool isSelected = _selectedSubFilter == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: brandPurple,
                    backgroundColor: isDark ? const Color(0xFF1B1428) : Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: isSelected ? brandPurple : (isDark ? Colors.white12 : Colors.grey.shade300),
                      ),
                    ),
                    onSelected: (selected) {
                      setState(() {
                        _selectedSubFilter = cat;
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedSubFilter,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
                Text(
                  "${displayItems.length} options",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Modern 2-Column Staggered Grid for all items
            displayItems.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        "No items found in this category.",
                        style: TextStyle(color: Colors.grey[500], fontWeight: FontWeight.w600),
                      ),
                    ),
                  )
                : GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.70,
                    ),
                    itemCount: displayItems.length,
                    itemBuilder: (context, index) {
                      final item = displayItems[index];
                      return InkWell(
                        onTap: () => _showFoodDetails(context, item),
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1B1428) : Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade100),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                                      child: SizedBox(
                                        width: double.infinity,
                                        height: double.infinity,
                                        child: _buildSafeImage(item.imagePath, fit: BoxFit.cover),
                                      ),
                                    ),
                                    Positioned(
                                      top: 10,
                                      right: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: brandPurple,
                                          borderRadius: BorderRadius.circular(10),
                                          boxShadow: [
                                            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2)),
                                          ],
                                        ),
                                        child: Text(
                                          "\$${item.price.toStringAsFixed(2)}",
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.description,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          item.category,
                                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: brandPurple),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: brandPurple.withOpacity(0.15),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(Icons.add_rounded, size: 14, color: brandPurple),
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
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}