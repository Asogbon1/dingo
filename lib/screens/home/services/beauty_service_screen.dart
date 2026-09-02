import 'package:flutter/material.dart';

class BeautyServiceScreen extends StatefulWidget {
  const BeautyServiceScreen({super.key});

  @override
  State<BeautyServiceScreen> createState() => _BeautyServiceScreenState();
}

class _BeautyServiceScreenState extends State<BeautyServiceScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _sortBy = 'Default';
  double _minRating = 0.0;
  
  int _categoryCurrentIndex = 0;

  final List<String> _categories = ['All', 'Skincare', 'Makeup', 'Haircare', 'Fragrance', 'Tools'];

  // Beauty Salons & Studios
  final List<Map<String, dynamic>> _salons = [
    {
      'name': 'GLOW Luxe Beauty Bar',
      'desc': 'Professional facial treatments, makeup & premium lashes.',
      'eta': '20-30 mins',
      'rating': 4.9,
      'badge': 'Top Rated',
      'image': 'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'The Mane Hair & Spa',
      'desc': 'Expert hair styling, wigs, treatments & grooming essentials.',
      'eta': '25-35 mins',
      'rating': 4.8,
      'badge': 'Popular',
      'image': 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Flawless Cosmetics & Glow',
      'desc': 'Authentic skincare regimens and luxury makeup palettes.',
      'eta': '15-25 mins',
      'rating': 4.7,
      'badge': 'Express',
      'image': 'https://images.unsplash.com/photo-1512496015851-a90fb38ba796?auto=format&fit=crop&w=500&q=80'
    },
  ];

  // Beauty Products Catalog
  final List<Map<String, dynamic>> _allProducts = [
    // Skincare
    {
      'name': 'Hydrating Facial Cleanser (250ml)',
      'desc': 'Gentle daily cleanser with ceramides and hyaluronic acid.',
      'price': 4500,
      'rating': 4.9,
      'category': 'Skincare',
      'image': 'https://images.unsplash.com/photo-1556228720-195a672e8a03?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Vitamin C Radiance Serum',
      'desc': 'Brightens skin tone and fades dark spots effectively.',
      'price': 7800,
      'rating': 4.8,
      'category': 'Skincare',
      'image': 'https://images.unsplash.com/photo-1620916566398-39f1143ab7be?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Daily Sunscreen SPF 50+',
      'desc': 'Broad-spectrum UV protection with zero white cast.',
      'price': 6200,
      'rating': 4.9,
      'category': 'Skincare',
      'image': 'https://images.unsplash.com/photo-1598440947619-2c35fc9aa908?auto=format&fit=crop&w=500&q=80'
    },
    // Makeup
    {
      'name': 'Matte Liquid Lipstick Set',
      'desc': 'Long-lasting smudge-proof vibrant shades (Pack of 4).',
      'price': 5500,
      'rating': 4.7,
      'category': 'Makeup',
      'image': 'https://images.unsplash.com/photo-1586495777744-4413f21062fa?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Full Coverage Foundation',
      'desc': 'Weightless breathable liquid foundation for smooth finish.',
      'price': 8500,
      'rating': 4.6,
      'category': 'Makeup',
      'image': 'https://images.unsplash.com/photo-1590156206606-95383dd6a9d7?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Professional Eyeshadow Palette',
      'desc': '18 rich matte and shimmer pigment shades.',
      'price': 9800,
      'rating': 4.8,
      'category': 'Makeup',
      'image': 'https://images.unsplash.com/photo-1512496015851-a90fb38ba796?auto=format&fit=crop&w=500&q=80'
    },
    // Haircare
    {
      'name': 'Argan Oil Hair Treatment Mask',
      'desc': 'Deep conditioning repair for dry and damaged hair.',
      'price': 6700,
      'rating': 4.9,
      'category': 'Haircare',
      'image': 'https://images.unsplash.com/photo-1535585209827-a15fcdbc4c2d?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Edge Control Styling Gel',
      'desc': 'Strong hold non-flaking gel for sleek edges and styling.',
      'price': 2500,
      'rating': 4.6,
      'category': 'Haircare',
      'image': 'https://images.unsplash.com/photo-1608248597359-9942a78f44d5?auto=format&fit=crop&w=500&q=80'
    },
    // Fragrance
    {
      'name': 'Luxury Oud Eau de Parfum (100ml)',
      'desc': 'Sensual woody and oriental long-lasting fragrance.',
      'price': 18500,
      'rating': 4.9,
      'category': 'Fragrance',
      'image': 'https://images.unsplash.com/photo-1523293182086-7651a899d37f?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Floral Mist Body Spray',
      'desc': 'Refreshing everyday mist with jasmine and vanilla notes.',
      'price': 4200,
      'rating': 4.7,
      'category': 'Fragrance',
      'image': 'https://images.unsplash.com/photo-1594035910387-fea47794261f?auto=format&fit=crop&w=500&q=80'
    },
    // Tools
    {
      'name': 'Professional Makeup Brush Set',
      'desc': '12-piece premium synthetic brushes with storage pouch.',
      'price': 7500,
      'rating': 4.8,
      'category': 'Tools',
      'image': 'https://images.unsplash.com/photo-1596704017254-9b121068fb31?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Ionic Hair Blow Dryer',
      'desc': 'Fast-drying salon-grade styling tool with heat settings.',
      'price': 15000,
      'rating': 4.9,
      'category': 'Tools',
      'image': 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=500&q=80'
    },
  ];

  @override
  Widget build(BuildContext context) {
    const Color brandPink = Color(0xFFE94D85);

    // Filter products based on search query, category, and minimum rating
    var filteredProducts = _allProducts.where((item) {
      final matchesSearch = item['name'].toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'All' || item['category'] == _selectedCategory;
      final matchesRating = item['rating'] >= _minRating;
      return matchesSearch && matchesCategory && matchesRating;
    }).toList();

    // Sort products based on user selection
    if (_sortBy == 'Price: Low to High') {
      filteredProducts.sort((a, b) => a['price'].compareTo(b['price']));
    } else if (_sortBy == 'Price: High to Low') {
      filteredProducts.sort((a, b) => b['price'].compareTo(a['price']));
    } else if (_sortBy == 'Highest Rated') {
      filteredProducts.sort((a, b) => b['rating'].compareTo(a['rating']));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beauty & Cosmetics', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: brandPink,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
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
                      hintText: 'Search skincare, makeup, perfumes...',
                      hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                      prefixIcon: const Icon(Icons.search_rounded, color: brandPink),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: brandPink.withValues(alpha: 0.3))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: brandPink.withValues(alpha: 0.2))),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: brandPink.withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.tune_rounded, color: brandPink),
                  onPressed: () => _showFilterSheet(context),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Category Filter Pills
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
                        label: Text(cat, style: TextStyle(fontSize: 11, color: isSelected ? Colors.white : brandPink)),
                        selected: isSelected,
                        selectedColor: brandPink,
                        backgroundColor: brandPink.withValues(alpha: 0.08),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        onSelected: (selected) => setState(() => _selectedCategory = cat),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Beauty Salons & Studios Section (Hidden if subcategory selected)
            if (_selectedCategory == 'All') ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Featured Salons & Studios', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  Text('3 Available', style: TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _salons.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.72,
                ),
                itemBuilder: (context, index) {
                  final salon = _salons[index];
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
                                  salon['image'],
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: brandPink.withValues(alpha: 0.06),
                                    child: const Icon(Icons.face_retouching_natural_rounded, color: brandPink, size: 28),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: brandPink,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 4, offset: const Offset(0, 2))],
                                  ),
                                  child: Text(salon['badge'], style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold)),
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
                                        SnackBar(content: Text('✨ Opening ${salon['name']}'), duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(16),
                                    child: const Padding(
                                      padding: EdgeInsets.all(7.0),
                                      child: Icon(Icons.spa_rounded, color: brandPink, size: 15),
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
                              Text(salon['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text(salon['desc'], style: TextStyle(fontSize: 9, color: Colors.grey.shade600, height: 1.1), maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('⭐ ${salon['rating']}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber)),
                                  Text(salon['eta'], style: const TextStyle(fontSize: 9.5, color: brandPink, fontWeight: FontWeight.bold)),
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
              const SizedBox(height: 20),
            ],

            // Beauty Products Grid
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_selectedCategory == 'All' ? 'Trending Beauty Products' : '$_selectedCategory Items', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                Text('${filteredProducts.length} items', style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 10),
            filteredProducts.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text('No products found for "$_selectedCategory"', style: const TextStyle(color: Colors.grey, fontSize: 12)),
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
                      final item = filteredProducts[index];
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
                                    child: Image.network(item['image'], width: double.infinity, height: double.infinity, fit: BoxFit.cover),
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: brandPink,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 4, offset: const Offset(0, 2))],
                                      ),
                                      child: Text('₦${item['price']}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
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
                                            SnackBar(content: Text('🛍️ Added ${item['name']} to cart'), duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating),
                                          );
                                        },
                                        borderRadius: BorderRadius.circular(16),
                                        child: const Padding(
                                          padding: EdgeInsets.all(7.0),
                                          child: Icon(Icons.add_shopping_cart_rounded, color: brandPink, size: 15),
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
                                  Text(item['category'], style: const TextStyle(fontSize: 8.5, color: Colors.grey, fontWeight: FontWeight.w500)),
                                  const SizedBox(height: 2),
                                  Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 2),
                                  Text(item['desc'], style: TextStyle(fontSize: 9, color: Colors.grey.shade600, height: 1.1), maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('⭐ ${item['rating']}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber)),
                                      const Text('In Stock', style: TextStyle(fontSize: 9, color: brandPink, fontWeight: FontWeight.bold)),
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
    );
  }

  // Functional Filter & Sort Bottom Sheet
  void _showFilterSheet(BuildContext context) {
    const Color brandPink = Color(0xFFE94D85);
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
                  const Text('Filter Beauty Catalog', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 16),
                  const Text('Sort By', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['Default', 'Price: Low to High', 'Price: High to Low', 'Highest Rated'].map((option) {
                      return ChoiceChip(
                        label: Text(option, style: TextStyle(fontSize: 11, color: _sortBy == option ? Colors.white : brandPink)),
                        selected: _sortBy == option,
                        selectedColor: brandPink,
                        backgroundColor: brandPink.withValues(alpha: 0.08),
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
                    activeColor: brandPink,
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
                      style: ElevatedButton.styleFrom(backgroundColor: brandPink, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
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