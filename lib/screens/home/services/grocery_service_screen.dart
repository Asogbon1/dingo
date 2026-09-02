import 'package:flutter/material.dart';

class GroceryServiceScreen extends StatefulWidget {
  const GroceryServiceScreen({super.key});

  @override
  State<GroceryServiceScreen> createState() => _GroceryServiceScreenState();
}

class _GroceryServiceScreenState extends State<GroceryServiceScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _sortBy = 'Default';
  double _minRating = 0.0;
  
  bool _isCameraExpanded = false;

  int _storeCurrentIndex = 0;
  int _categoryCurrentIndex = 0;

  final List<String> _categories = ['All', 'Pantry', 'Dairy', 'Beverages', 'Snacks', 'Household'];

  final List<Map<String, dynamic>> _stores = [
    {'name': 'Supermarket Pro', 'eta': '15-20 mins', 'rating': 4.9, 'badge': 'Express'},
    {'name': 'Market Direct Hub', 'eta': '25-35 mins', 'rating': 4.7, 'badge': 'Best Value'},
    {'name': 'Organic & Fresh Mart', 'eta': '15-25 mins', 'rating': 4.8, 'badge': 'Organic'},
    {'name': 'Mega Choice Store', 'eta': '30-40 mins', 'rating': 4.5, 'badge': 'Superstore'},
  ];

  final List<Map<String, dynamic>> _allGroceries = [
    // Pantry
    {
      'name': 'Local Rice (5kg)',
      'desc': 'Premium polished stone-free long grain rice.',
      'price': 8500,
      'rating': 4.8,
      'category': 'Pantry',
      'image': 'https://images.unsplash.com/photo-1586201375761-83865001e31c?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Vegetable Oil (1L)',
      'desc': 'Pure refined vegetable cooking oil.',
      'price': 3200,
      'rating': 4.6,
      'category': 'Pantry',
      'image': 'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Tins of Tomato Paste',
      'desc': 'Rich double-concentrated thick tomato paste.',
      'price': 1200,
      'rating': 4.3,
      'category': 'Pantry',
      'image': 'https://images.unsplash.com/photo-1546549032-9571cd6b27df?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Golden Penny Spaghetti',
      'desc': 'Made from high-quality durum wheat semolina.',
      'price': 1100,
      'rating': 4.7,
      'category': 'Pantry',
      'image': 'https://images.unsplash.com/photo-1551462147-37885acc36f6?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'St. Louis Iodated Sugar',
      'desc': 'Clean, fast-dissolving crystal sugar cubes.',
      'price': 1950,
      'rating': 4.5,
      'category': 'Pantry',
      'image': 'https://images.unsplash.com/photo-1581403341630-a6e0b9d2d257?auto=format&fit=crop&w=500&q=80'
    },

    // Dairy
    {
      'name': 'Farm Fresh Eggs (Crate)',
      'desc': 'Sorted large grade-A table eggs per crate.',
      'price': 4500,
      'rating': 4.9,
      'category': 'Dairy',
      'image': 'https://images.unsplash.com/photo-1516467508483-a7212febe31a?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Cowbell Milk Refill Pack',
      'desc': 'Enriched instant filled milk powder.',
      'price': 2400,
      'rating': 4.8,
      'category': 'Dairy',
      'image': 'https://images.unsplash.com/photo-1563636619-e9143da7973b?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Greek Yogurt (500ml)',
      'desc': 'Creamy strained low-fat natural yogurt.',
      'price': 2800,
      'rating': 4.6,
      'category': 'Dairy',
      'image': 'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Butter Block (200g)',
      'desc': 'Rich semi-salted baking dairy butter.',
      'price': 1750,
      'rating': 4.4,
      'category': 'Dairy',
      'image': 'https://images.unsplash.com/photo-1589985270826-4b7bb135bc9d?auto=format&fit=crop&w=500&q=80'
    },

    // Beverages
    {
      'name': 'Packaged Orange Juice',
      'desc': 'Refreshing 100% natural fruit juice blend.',
      'price': 2800,
      'rating': 4.5,
      'category': 'Beverages',
      'image': 'https://images.unsplash.com/photo-1613478223719-2ab802602423?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Nestle Pure Life Water (75cl)',
      'desc': 'Clean, crisp bottled drinking water pack.',
      'price': 300,
      'rating': 4.9,
      'category': 'Beverages',
      'image': 'https://images.unsplash.com/photo-1548839140-29a749e1cf4d?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Milo Tin Refill (400g)',
      'desc': 'Chocolate malt energy food drink mix.',
      'price': 3500,
      'rating': 4.8,
      'category': 'Beverages',
      'image': 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Lipton Yellow Label Tea',
      'desc': 'Aromatic black tea infusion bags.',
      'price': 1500,
      'rating': 4.3,
      'category': 'Beverages',
      'image': 'https://images.unsplash.com/photo-1576092768241-dec231879fc3?auto=format&fit=crop&w=500&q=80'
    },

    // Snacks
    {
      'name': 'Whole Wheat Bread',
      'desc': 'Nutritious sliced fiber bread loaf.',
      'price': 1500,
      'rating': 4.7,
      'category': 'Snacks',
      'image': 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Chivita Hollandia Cookies',
      'desc': 'Crunchy butter snack biscuits.',
      'price': 800,
      'rating': 4.4,
      'category': 'Snacks',
      'image': 'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Pringles Original',
      'desc': 'Stackable salted potato crisps can.',
      'price': 2200,
      'rating': 4.8,
      'category': 'Snacks',
      'image': 'https://images.unsplash.com/photo-1566478989037-eec170784d0b?auto=format&fit=crop&w=500&q=80'
    },

    // Household
    {
      'name': 'Dishwashing Liquid',
      'desc': 'Anti-grease lemon scent dish wash soap.',
      'price': 1800,
      'rating': 4.4,
      'category': 'Household',
      'image': 'https://images.unsplash.com/photo-1585421514284-efb74c2b69ba?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Ariel Laundry Detergent',
      'desc': 'Deep-cleaning stain removal powder.',
      'price': 3100,
      'rating': 4.9,
      'category': 'Household',
      'image': 'https://images.unsplash.com/photo-1610557892470-55d9e80c0bce?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Mortein Insecticide Spray',
      'desc': 'Fast-acting crawling & flying insect spray.',
      'price': 2500,
      'rating': 4.6,
      'category': 'Household',
      'image': 'https://images.unsplash.com/photo-1583947215259-38e31be8751f?auto=format&fit=crop&w=500&q=80'
    },
  ];

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);

    var filteredGroceries = _allGroceries.where((item) {
      final matchesSearch = item['name'].toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'All' || item['category'] == _selectedCategory;
      final matchesRating = item['rating'] >= _minRating;
      return matchesSearch && matchesCategory && matchesRating;
    }).toList();

    if (_sortBy == 'Price: Low to High') {
      filteredGroceries.sort((a, b) => a['price'].compareTo(b['price']));
    } else if (_sortBy == 'Price: High to Low') {
      filteredGroceries.sort((a, b) => b['price'].compareTo(a['price']));
    } else if (_sortBy == 'Highest Rated') {
      filteredGroceries.sort((a, b) => b['rating'].compareTo(a['rating']));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Groceries & Supermarket', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: brandPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Bar & Filter Button
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: InputDecoration(
                          hintText: 'Search groceries, drugs, items...',
                          hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                          prefixIcon: const Icon(Icons.search_rounded, color: brandPurple),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: brandPurple.withValues(alpha: 0.3))),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: brandPurple.withValues(alpha: 0.2))),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor: brandPurple.withValues(alpha: 0.1),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.tune_rounded, color: brandPurple),
                      onPressed: () => _showCatalogFilterSheet(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Category Filter Pills with Synced Dots
                NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollUpdateNotification) {
                      final metrics = notification.metrics;
                      final index = (metrics.pixels / (metrics.maxScrollExtent / (_categories.length - 1))).round().clamp(0, _categories.length - 1);
                      if (index != _categoryCurrentIndex) {
                        setState(() => _categoryCurrentIndex = index);
                      }
                    }
                    return true;
                  },
                  child: SizedBox(
                    height: 36,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final cat = _categories[index];
                        final isSelected = _selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(cat, style: TextStyle(fontSize: 11, color: isSelected ? Colors.white : brandPurple)),
                            selected: isSelected,
                            selectedColor: brandPurple,
                            backgroundColor: brandPurple.withValues(alpha: 0.08),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            onSelected: (selected) => setState(() => _selectedCategory = cat),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_categories.length, (index) {
                    return Container(
                      width: _categoryCurrentIndex == index ? 14 : 5,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: _categoryCurrentIndex == index ? brandPurple : brandPurple.withValues(alpha: 0.2),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),

                // Supermarket & Stores Carousel
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('Supermarket & Stores', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    Text('Swipe ➔', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 10),
                NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollUpdateNotification) {
                      final metrics = notification.metrics;
                      final index = (metrics.pixels / (metrics.maxScrollExtent / (_stores.length - 1))).round().clamp(0, _stores.length - 1);
                      if (index != _storeCurrentIndex) {
                        setState(() => _storeCurrentIndex = index);
                      }
                    }
                    return true;
                  },
                  child: SizedBox(
                    height: 105,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: _stores.length,
                      itemBuilder: (context, index) {
                        final store = _stores[index];
                        return Container(
                          width: 150,
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: brandPurple.withValues(alpha: 0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(store['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Text('${store['eta']} • ⭐ ${store['rating']}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: brandPurple.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                                child: Text(store['badge'], style: const TextStyle(fontSize: 9, color: brandPurple, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_stores.length, (index) {
                    return Container(
                      width: _storeCurrentIndex == index ? 14 : 5,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: _storeCurrentIndex == index ? brandPurple : brandPurple.withValues(alpha: 0.2),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 20),

                // Groceries Grid - Styled exactly like Catalog image with spacing & floating price pill
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_selectedCategory == 'All' ? 'Available Groceries' : '$_selectedCategory Items', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    Text('${filteredGroceries.length} items', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 10),
                filteredGroceries.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 30),
                        child: Center(child: Text('No groceries match your filter criteria.', style: TextStyle(color: Colors.grey, fontSize: 12))),
                      )
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredGroceries.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.70,
                        ),
                        itemBuilder: (context, index) {
                          final item = filteredGroceries[index];
                          return Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Product Image with Floating Price Pill & Cart Button
                                Expanded(
                                  child: Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                        child: Image.network(
                                          item['image'],
                                          width: double.infinity,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                          loadingBuilder: (context, child, loadingProgress) {
                                            if (loadingProgress == null) return child;
                                            return Container(
                                              color: brandPurple.withValues(alpha: 0.06),
                                              child: const Center(
                                                child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                                              ),
                                            );
                                          },
                                          errorBuilder: (context, error, stackTrace) => Container(
                                            color: brandPurple.withValues(alpha: 0.06),
                                            child: const Icon(Icons.broken_image_rounded, color: brandPurple, size: 28),
                                          ),
                                        ),
                                      ),
                                      // Floating Price Pill (Top-Right)
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: brandPurple,
                                            borderRadius: BorderRadius.circular(12),
                                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 4, offset: const Offset(0, 2))],
                                          ),
                                          child: Text(
                                            '₦${item['price']}',
                                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ),
                                      // Floating Cart Button (Bottom-Right)
                                      Positioned(
                                        bottom: 8,
                                        right: 8,
                                        child: Material(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(16),
                                          elevation: 3,
                                          child: InkWell(
                                            onTap: () {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text('🛒 Added ${item['name']} to cart'),
                                                  duration: const Duration(seconds: 1),
                                                  behavior: SnackBarBehavior.floating,
                                                ),
                                              );
                                            },
                                            borderRadius: BorderRadius.circular(16),
                                            child: const Padding(
                                              padding: EdgeInsets.all(7.0),
                                              child: Icon(Icons.shopping_cart_outlined, color: brandPurple, size: 15),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Text Information Section matching Catalog design
                                Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Supermarket Store',
                                        style: TextStyle(fontSize: 8.5, color: Colors.grey, fontWeight: FontWeight.w500),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item['name'],
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item['desc'],
                                        style: TextStyle(fontSize: 9, color: Colors.grey.shade600, height: 1.1),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('⭐ ${item['rating']}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber)),
                                          const Text('In Stock', style: TextStyle(fontSize: 9, color: Colors.green, fontWeight: FontWeight.bold)),
                                        ],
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
          ),

          // Floating Camera Button
          Positioned(
            right: 16,
            bottom: 16,
            child: MouseRegion(
              onEnter: (_) => setState(() => _isCameraExpanded = true),
              onExit: (_) => setState(() => _isCameraExpanded = false),
              child: InkWell(
                onTap: () {
                  setState(() => _isCameraExpanded = !_isCameraExpanded);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('📸 Opening camera for prescription/item snap...'), duration: Duration(seconds: 1)),
                  );
                },
                borderRadius: BorderRadius.circular(30),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  padding: EdgeInsets.symmetric(horizontal: _isCameraExpanded ? 14 : 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: brandPurple,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [BoxShadow(color: brandPurple.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 4))],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 20),
                      if (_isCameraExpanded) ...[
                        const SizedBox(width: 6),
                        const Text('Snap Custom Item', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCatalogFilterSheet(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Filter & Sort Catalog', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text('Sort By', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: ['Default', 'Price: Low to High', 'Price: High to Low', 'Highest Rated'].map((sortOption) {
                      final isSelected = _sortBy == sortOption;
                      return ChoiceChip(
                        label: Text(sortOption, style: TextStyle(fontSize: 11, color: isSelected ? Colors.white : brandPurple)),
                        selected: isSelected,
                        selectedColor: brandPurple,
                        backgroundColor: brandPurple.withValues(alpha: 0.08),
                        onSelected: (selected) {
                          setModalState(() => _sortBy = sortOption);
                          setState(() => _sortBy = sortOption);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Minimum Rating', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                      Text(_minRating == 0 ? 'Any' : '⭐ ${_minRating.toStringAsFixed(1)}+', style: const TextStyle(color: brandPurple, fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                  Slider(
                    value: _minRating,
                    min: 0.0,
                    max: 4.8,
                    divisions: 4,
                    activeColor: brandPurple,
                    onChanged: (val) {
                      setModalState(() => _minRating = val);
                      setState(() => _minRating = val);
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: brandPurple,
                            side: const BorderSide(color: brandPurple),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () {
                            setModalState(() {
                              _sortBy = 'Default';
                              _minRating = 0.0;
                            });
                            setState(() {
                              _sortBy = 'Default';
                              _minRating = 0.0;
                            });
                          },
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: brandPurple, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Apply Filters', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }
}