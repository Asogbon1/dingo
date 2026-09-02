import 'package:flutter/material.dart';

class ShopsServiceScreen extends StatefulWidget {
  const ShopsServiceScreen({super.key});

  @override
  State<ShopsServiceScreen> createState() => _ShopsServiceScreenState();
}

class _ShopsServiceScreenState extends State<ShopsServiceScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _sortBy = 'Default';
  double _minRating = 0.0;
  
  int _categoryCurrentIndex = 0;

  final List<String> _categories = ['All', 'Fashion', 'Electronics', 'Groceries', 'Beauty', 'Home'];

  // Supermarkets & Stores
  final List<Map<String, dynamic>> _stores = [
    {
      'name': 'Supermarket Pro',
      'desc': 'Wide selection of imported groceries & household goods.',
      'eta': '15-20 mins',
      'rating': 4.9,
      'badge': 'Express',
      'image': 'https://images.unsplash.com/photo-1578916171728-46686eac8d58?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Market Direct Hub',
      'desc': 'Fresh farm produce and daily essentials at best value.',
      'eta': '25-35 mins',
      'rating': 4.7,
      'badge': 'Best Value',
      'image': 'https://images.unsplash.com/photo-1534723452862-4c874018d66d?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Organic & Fresh Mart',
      'desc': '100% organic groceries, gluten-free items & health foods.',
      'eta': '15-25 mins',
      'rating': 4.8,
      'badge': 'Organic',
      'image': 'https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Mega Choice Store',
      'desc': 'Your one-stop hypermarket for bulk shopping & drinks.',
      'eta': '30-40 mins',
      'rating': 4.5,
      'badge': 'Superstore',
      'image': 'https://images.unsplash.com/photo-1601599334536-da224f61f55a?auto=format&fit=crop&w=500&q=80'
    },
  ];

  // Expanded Product Catalog across all categories
  final List<Map<String, dynamic>> _allProducts = [
    // Groceries
    {
      'name': 'Local Rice (5kg)',
      'desc': 'Premium polished stone-free long grain rice.',
      'price': 8500,
      'rating': 4.8,
      'category': 'Groceries',
      'image': 'https://images.unsplash.com/photo-1586201375761-83865001e31c?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Vegetable Oil (1L)',
      'desc': 'Pure refined vegetable cooking oil.',
      'price': 3200,
      'rating': 4.6,
      'category': 'Groceries',
      'image': 'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Farm Fresh Eggs (Crate)',
      'desc': 'Sorted large grade-A table eggs per crate.',
      'price': 4500,
      'rating': 4.9,
      'category': 'Groceries',
      'image': 'https://images.unsplash.com/photo-1516467508483-a7212febe31a?auto=format&fit=crop&w=500&q=80'
    },
    // Electronics
    {
      'name': 'Wireless Bluetooth Earbuds',
      'desc': 'Deep bass, active noise cancellation & long battery life.',
      'price': 18500,
      'rating': 4.9,
      'category': 'Electronics',
      'image': 'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Smart Fitness Watch',
      'desc': 'Heart rate monitor, GPS, and waterproof sports tracker.',
      'price': 25000,
      'rating': 4.7,
      'category': 'Electronics',
      'image': 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Fast Power Bank (20,000mAh)',
      'desc': 'Dual USB output with quick charging capability for devices.',
      'price': 14500,
      'rating': 4.8,
      'category': 'Electronics',
      'image': 'https://images.unsplash.com/photo-1609592424155-230f8e9d4a4d?auto=format&fit=crop&w=500&q=80'
    },
    // Fashion
    {
      'name': 'Classic Oversized Hoodie',
      'desc': 'Comfortable fleece cotton blend streetwear hoodie.',
      'price': 14000,
      'rating': 4.8,
      'category': 'Fashion',
      'image': 'https://images.unsplash.com/photo-1556905055-8f358a7a47b2?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Casual Runner Sneakers',
      'desc': 'Lightweight breathable mesh athletic shoes for daily wear.',
      'price': 22000,
      'rating': 4.7,
      'category': 'Fashion',
      'image': 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=500&q=80'
    },
    // Beauty
    {
      'name': 'Glow Vitamin C Serum',
      'desc': 'Brightening facial serum with hyaluronic acid.',
      'price': 7500,
      'rating': 4.9,
      'category': 'Beauty',
      'image': 'https://images.unsplash.com/photo-1620916566398-39f1143ab7be?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Hydrating Matte Lipstick Set',
      'desc': 'Long-lasting waterproof nude shades for all skin tones.',
      'price': 5500,
      'rating': 4.6,
      'category': 'Beauty',
      'image': 'https://images.unsplash.com/photo-1586495777744-4413f21062fa?auto=format&fit=crop&w=500&q=80'
    },
    // Home
    {
      'name': 'Multi-Blender & Grinder',
      'desc': 'Heavy-duty 4-in-1 kitchen blender for smoothies & dry milling.',
      'price': 35000,
      'rating': 4.8,
      'category': 'Home',
      'image': 'https://images.unsplash.com/photo-1570222094114-d074f7e1e4e6?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'LED Desk Lamp & Organizer',
      'desc': 'Dimmable touch control eye-care lamp with pen stand.',
      'price': 9800,
      'rating': 4.7,
      'category': 'Home',
      'image': 'https://images.unsplash.com/photo-1534349762230-e8cadf3f1c75?auto=format&fit=crop&w=500&q=80'
    },
  ];

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);

    // Filter products based on search query, selected category chip, and min rating filter
    var filteredProducts = _allProducts.where((item) {
      final matchesSearch = item['name'].toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'All' || item['category'] == _selectedCategory;
      final matchesRating = item['rating'] >= _minRating;
      return matchesSearch && matchesCategory && matchesRating;
    }).toList();

    // Sort products if needed
    if (_sortBy == 'Price: Low to High') {
      filteredProducts.sort((a, b) => a['price'].compareTo(b['price']));
    } else if (_sortBy == 'Price: High to Low') {
      filteredProducts.sort((a, b) => b['price'].compareTo(a['price']));
    } else if (_sortBy == 'Highest Rated') {
      filteredProducts.sort((a, b) => b['rating'].compareTo(a['rating']));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shops & Supermarkets', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
                          hintText: 'Search shops, stores, products...',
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

                // Category Filter Pills
                SizedBox(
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
                const SizedBox(height: 20),

                // Supermarket & Stores Grid Section (shown if 'All' or specific view)
                if (_selectedCategory == 'All') ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Supermarket & Stores', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      Text('4 Available', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _stores.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) {
                      final store = _stores[index];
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
                            Expanded(
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                    child: Image.network(
                                      store['image'],
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => Container(
                                        color: brandPurple.withValues(alpha: 0.06),
                                        child: const Icon(Icons.store_rounded, color: brandPurple, size: 28),
                                      ),
                                    ),
                                  ),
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
                                        store['badge'],
                                        style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    store['name'],
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    store['desc'],
                                    style: TextStyle(fontSize: 9, color: Colors.grey.shade600, height: 1.1),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('⭐ ${store['rating']}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber)),
                                      Text(store['eta'], style: const TextStyle(fontSize: 9.5, color: brandPurple, fontWeight: FontWeight.bold)),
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
                  const SizedBox(height: 24),
                ],

                // Products Catalog Section (Filters correctly when 'Electronics', 'Fashion', etc., are selected)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_selectedCategory == 'All' ? 'Featured Products & Catalog' : '$_selectedCategory Items', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    Text('${filteredProducts.length} available', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 10),
                filteredProducts.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text('No items found for "$_selectedCategory"', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ),
                      )
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredProducts.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.70,
                        ),
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          return Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 4))],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                        child: Image.network(
                                          product['image'],
                                          width: double.infinity,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) => Container(
                                            color: brandPurple.withValues(alpha: 0.06),
                                            child: const Icon(Icons.shopping_bag_rounded, color: brandPurple, size: 28),
                                          ),
                                        ),
                                      ),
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
                                          child: Text('₦${product['price']}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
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
                                                SnackBar(content: Text('🛒 Added ${product['name']} to cart'), duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating),
                                              );
                                            },
                                            borderRadius: BorderRadius.circular(16),
                                            child: const Padding(
                                              padding: EdgeInsets.all(7.0),
                                              child: Icon(Icons.add_shopping_cart_rounded, color: brandPurple, size: 15),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(product['category'], style: const TextStyle(fontSize: 8.5, color: Colors.grey, fontWeight: FontWeight.w500)),
                                      const SizedBox(height: 2),
                                      Text(product['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                                      const SizedBox(height: 2),
                                      Text(product['desc'], style: TextStyle(fontSize: 9, color: Colors.grey.shade600, height: 1.1), maxLines: 2, overflow: TextOverflow.ellipsis),
                                      const SizedBox(height: 6),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('⭐ ${product['rating']}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber)),
                                          const Text('In Stock', style: TextStyle(fontSize: 9, color: brandPurple, fontWeight: FontWeight.bold)),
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
        ],
      ),
    );
  }

  // Functional Filter Bottom Sheet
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
                  const Text('Filter Catalog & Stores', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 16),
                  const Text('Sort By', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['Default', 'Price: Low to High', 'Price: High to Low', 'Highest Rated'].map((option) {
                      return ChoiceChip(
                        label: Text(option, style: TextStyle(fontSize: 11, color: _sortBy == option ? Colors.white : brandPurple)),
                        selected: _sortBy == option,
                        selectedColor: brandPurple,
                        backgroundColor: brandPurple.withValues(alpha: 0.08),
                        onSelected: (selected) {
                          setModalState(() => _sortBy = option);
                          setState(() => _sortBy = option);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text('Minimum Rating', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                  Slider(
                    value: _minRating,
                    min: 0.0,
                    max: 5.0,
                    divisions: 5,
                    activeColor: brandPurple,
                    label: '$_minRating ⭐ & above',
                    onChanged: (val) {
                      setModalState(() => _minRating = val);
                      setState(() => _minRating = val);
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: brandPurple, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Apply Filters', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}