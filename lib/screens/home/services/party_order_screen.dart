import 'package:flutter/material.dart';

class PartyOrderScreen extends StatefulWidget {
  const PartyOrderScreen({super.key});

  @override
  State<PartyOrderScreen> createState() => _PartyOrderScreenState();
}

class _PartyOrderScreenState extends State<PartyOrderScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _sortBy = 'Default';
  double _minRating = 0.0;

  final List<String> _categories = ['All', 'Party Platters', 'Drinks & Bar', 'Snacks & Chops', 'Catering'];

  // Party Vendors & Caterers
  final List<Map<String, dynamic>> _vendors = [
    {
      'name': 'Grand Feast Caterers',
      'desc': 'Complete event catering, local dishes & bulk party trays.',
      'eta': 'Scheduled / Pre-order',
      'rating': 4.9,
      'badge': 'Top Caterer',
      'image': 'https://images.unsplash.com/photo-1555244162-803834f70033?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Grill & Chill BBQ Master',
      'desc': 'Suya platters, grilled turkey, chicken and finger foods.',
      'eta': '45-60 mins',
      'rating': 4.8,
      'badge': 'Crowd Favorite',
      'image': 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Cocktail & Mocktail Bar',
      'desc': 'Mobile cocktail setups, trained bartenders & drink dispensers.',
      'eta': 'Scheduled',
      'rating': 4.7,
      'badge': 'Event Bar',
      'image': 'https://images.unsplash.com/photo-1514362545857-3bc16c4c7d1b?auto=format&fit=crop&w=500&q=80'
    },
  ];

  // Party Menu Items & Platters
  final List<Map<String, dynamic>> _partyItems = [
    {
      'name': 'Mega Asun & Suya Platter',
      'desc': 'Spicy smoked goat meat & beef suya loaded with onions and peppers.',
      'price': 15000,
      'rating': 4.9,
      'category': 'Snacks & Chops',
      'image': 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Small Chops Box (50 pcs)',
      'desc': 'Mix of spring rolls, samosas, puff-puff, and gizdodo.',
      'price': 12000,
      'rating': 4.8,
      'category': 'Snacks & Chops',
      'image': 'https://images.unsplash.com/photo-1626777552726-4a6b54c97e46?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Party Jollof Rice Tray (10 Servings)',
      'desc': 'Smoky party jollof rice served with fried plantains.',
      'price': 22000,
      'rating': 4.9,
      'category': 'Party Platters',
      'image': 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Assorted Drink Box (24 Pet Bottles)',
      'desc': 'Cold selection of malt, sodas, and energy drinks.',
      'price': 9500,
      'rating': 4.6,
      'category': 'Drinks & Bar',
      'image': 'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?auto=format&fit=crop&w=500&q=80'
    },
  ];

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);

    var filteredItems = _partyItems.where((item) {
      final matchesSearch = item['name'].toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'All' || item['category'] == _selectedCategory;
      final matchesRating = item['rating'] >= _minRating;
      return matchesSearch && matchesCategory && matchesRating;
    }).toList();

    // Sort options based on user preference
    if (_sortBy == 'Price: Low to High') {
      filteredItems.sort((a, b) => a['price'].compareTo(b['price']));
    } else if (_sortBy == 'Price: High to Low') {
      filteredItems.sort((a, b) => b['price'].compareTo(a['price']));
    } else if (_sortBy == 'Highest Rated') {
      filteredItems.sort((a, b) => b['rating'].compareTo(a['rating']));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Party Orders & Catering', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: brandPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Planner Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [brandPurple, brandPurple.withValues(alpha: 0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: brandPurple.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Planning an Event?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                        SizedBox(height: 4),
                        Text('Calculate food portions and book top caterers instantly for your guests.', style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.2)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: brandPurple,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('🎉 Opening event portion calculator...'), duration: Duration(seconds: 1), behavior: SnackBarBehavior.floating),
                      );
                    },
                    child: const Text('Plan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Search Bar & Filter Action
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Search platters, small chops, drinks...',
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
                  onPressed: () => _showFilterSheet(context),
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

            // Featured Event Vendors (Hidden if specific category filter is active)
            if (_selectedCategory == 'All') ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Featured Caterers & Vendors', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  Text('${_vendors.length} Available', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _vendors.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.72,
                ),
                itemBuilder: (context, index) {
                  final vendor = _vendors[index];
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
                                  vendor['image'],
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: brandPurple.withValues(alpha: 0.06),
                                    child: const Icon(Icons.restaurant_menu_rounded, color: brandPurple, size: 28),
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
                                  child: Text(vendor['badge'], style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold)),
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
                              Text(vendor['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text(vendor['desc'], style: TextStyle(fontSize: 9, color: Colors.grey.shade600, height: 1.1), maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('⭐ ${vendor['rating']}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber)),
                                  Text(vendor['eta'], style: const TextStyle(fontSize: 9.0, color: brandPurple, fontWeight: FontWeight.bold)),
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

            // Party Menu & Platters Grid
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_selectedCategory == 'All' ? 'Party Platters & Trays' : '$_selectedCategory Items', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                Text('${filteredItems.length} available', style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 10),
            filteredItems.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text('No party platters found for "$_selectedCategory"', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ),
                  )
                : GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredItems.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.70,
                    ),
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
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
                                      item['image'], 
                                      width: double.infinity, 
                                      height: double.infinity, 
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => Container(
                                        color: brandPurple.withValues(alpha: 0.06),
                                        child: const Icon(Icons.fastfood_rounded, color: brandPurple, size: 28),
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
                                            SnackBar(content: Text('🎉 Added ${item['name']} to party order'), duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating),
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
                                      const Text('Bulk Ready', style: TextStyle(fontSize: 9, color: brandPurple, fontWeight: FontWeight.bold)),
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
                  const Text('Filter Party Platters & Catering', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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