import 'package:flutter/material.dart';

class PharmacyServiceScreen extends StatefulWidget {
  const PharmacyServiceScreen({super.key});

  @override
  State<PharmacyServiceScreen> createState() => _PharmacyServiceScreenState();
}

class _PharmacyServiceScreenState extends State<PharmacyServiceScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _sortBy = 'Default';
  double _minRating = 0.0;
  
  bool _isPrescriptionExpanded = false;
  int _categoryCurrentIndex = 0;

  final List<String> _categories = ['All', 'OTC Meds', 'First Aid', 'Vitamins', 'Personal Care', 'Baby Care'];

  // Pharmacy Stores / Vendors
  final List<Map<String, dynamic>> _pharmacies = [
    {
      'name': 'MedPlus Pharmacy',
      'desc': 'Certified drugs, prescriptions & wellness products.',
      'eta': '15-20 mins',
      'rating': 4.9,
      'badge': '24/7 Open',
      'image': 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'HealthPlus Megastore',
      'desc': 'Genuine pharmaceuticals, supplements & medical devices.',
      'eta': '20-30 mins',
      'rating': 4.8,
      'badge': 'Verified',
      'image': 'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Green Cross Chemist',
      'desc': 'Affordable healthcare essentials and quick delivery.',
      'eta': '25-35 mins',
      'rating': 4.6,
      'badge': 'Express',
      'image': 'https://images.unsplash.com/photo-1631549916768-4119b2e5f926?auto=format&fit=crop&w=500&q=80'
    },
  ];

  // Expanded Pharmacy Products Catalog
  final List<Map<String, dynamic>> _allProducts = [
    // OTC Meds
    {
      'name': 'Paracetamol 500mg (Pack)',
      'desc': 'Fast relief from headaches, fever & body pains.',
      'price': 600,
      'rating': 4.9,
      'category': 'OTC Meds',
      'image': 'https://images.unsplash.com/photo-1584017911766-d451b3d0e843?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Ibuprofen 400mg Tablets',
      'desc': 'Anti-inflammatory pain relief for joint & muscle aches.',
      'price': 1200,
      'rating': 4.7,
      'category': 'OTC Meds',
      'image': 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Cough & Cold Syrup',
      'desc': 'Soothing relief for chest congestion and throat irritation.',
      'price': 2100,
      'rating': 4.6,
      'category': 'OTC Meds',
      'image': 'https://images.unsplash.com/photo-1550572017-edd951b55104?auto=format&fit=crop&w=500&q=80'
    },
    // Vitamins
    {
      'name': 'Vitamin C 1000mg',
      'desc': 'Immune booster chewable antioxidant tablets.',
      'price': 2500,
      'rating': 4.8,
      'category': 'Vitamins',
      'image': 'https://images.unsplash.com/photo-1550572017-edd951b55104?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Multivitamin Syrup (200ml)',
      'desc': 'Essential daily vitamins and minerals for vitality.',
      'price': 3400,
      'rating': 4.5,
      'category': 'Vitamins',
      'image': 'https://images.unsplash.com/photo-1471864190281-a93a3070b6de?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Omega-3 Fish Oil Capsules',
      'desc': 'Supports heart health, brain function and joints.',
      'price': 5800,
      'rating': 4.9,
      'category': 'Vitamins',
      'image': 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?auto=format&fit=crop&w=500&q=80'
    },
    // First Aid
    {
      'name': 'First Aid Trauma Kit',
      'desc': 'Complete emergency medical kit for home and travel.',
      'price': 7500,
      'rating': 4.7,
      'category': 'First Aid',
      'image': 'https://images.unsplash.com/photo-1603398938378-e54eab446dde?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Digital Infrared Thermometer',
      'desc': 'Non-contact instant forehead temperature reader.',
      'price': 12000,
      'rating': 4.6,
      'category': 'First Aid',
      'image': 'https://images.unsplash.com/photo-1584515979956-d9f6e5d09982?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Elastic Medical Bandage',
      'desc': 'Breathable compression bandage for sprains & support.',
      'price': 950,
      'rating': 4.8,
      'category': 'First Aid',
      'image': 'https://images.unsplash.com/photo-1603398938378-e54eab446dde?auto=format&fit=crop&w=500&q=80'
    },
    // Personal Care
    {
      'name': 'Antiseptic Liquid (500ml)',
      'desc': 'Kills germs and protects against infection from cuts.',
      'price': 1800,
      'rating': 4.9,
      'category': 'Personal Care',
      'image': 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Antibacterial Hand Sanitizer',
      'desc': 'Fast-acting gel formula that kills 99.9% of germs.',
      'price': 1100,
      'rating': 4.7,
      'category': 'Personal Care',
      'image': 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?auto=format&fit=crop&w=500&q=80'
    },
    // Baby Care
    {
      'name': 'Gentle Baby Diapers (Pack of 30)',
      'desc': 'Ultra-absorbent soft diapers with leak protection.',
      'price': 4800,
      'rating': 4.9,
      'category': 'Baby Care',
      'image': 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?auto=format&fit=crop&w=500&q=80'
    },
    {
      'name': 'Soothing Baby Wipes (80s)',
      'desc': 'Alcohol-free sensitive cleansing wipes with aloe vera.',
      'price': 1500,
      'rating': 4.8,
      'category': 'Baby Care',
      'image': 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?auto=format&fit=crop&w=500&q=80'
    },
  ];

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);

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
        title: const Text('Pharmacy & Wellness', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
                          hintText: 'Search drugs, vitamins, medical tools...',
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
                const SizedBox(height: 16),

                // Pharmacy Stores Section
                if (_selectedCategory == 'All') ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Verified Pharmacies', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      Text('3 Available', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _pharmacies.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) {
                      final pharmacy = _pharmacies[index];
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
                                      pharmacy['image'],
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => Container(
                                        color: brandPurple.withValues(alpha: 0.06),
                                        child: const Icon(Icons.local_hospital_rounded, color: brandPurple, size: 28),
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
                                      child: Text(pharmacy['badge'], style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold)),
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
                                            SnackBar(content: Text('🏥 Opening ${pharmacy['name']}'), duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating),
                                          );
                                        },
                                        borderRadius: BorderRadius.circular(16),
                                        child: const Padding(
                                          padding: EdgeInsets.all(7.0),
                                          child: Icon(Icons.medical_services_rounded, color: brandPurple, size: 15),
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
                                  Text(pharmacy['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 2),
                                  Text(pharmacy['desc'], style: TextStyle(fontSize: 9, color: Colors.grey.shade600, height: 1.1), maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('⭐ ${pharmacy['rating']}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber)),
                                      Text(pharmacy['eta'], style: const TextStyle(fontSize: 9.5, color: brandPurple, fontWeight: FontWeight.bold)),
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

                // Pharmacy Products Grid
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_selectedCategory == 'All' ? 'Available Medications' : '$_selectedCategory Items', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    Text('${filteredProducts.length} items', style: const TextStyle(fontSize: 11, color: Colors.grey)),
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
                                                SnackBar(content: Text('💊 Added ${item['name']} to cart'), duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating),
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
                                          const Text('Rx Ready', style: TextStyle(fontSize: 9, color: brandPurple, fontWeight: FontWeight.bold)),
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

          // Floating Prescription Upload Button
          Positioned(
            right: 16,
            bottom: 16,
            child: MouseRegion(
              onEnter: (_) => setState(() => _isPrescriptionExpanded = true),
              onExit: (_) => setState(() => _isPrescriptionExpanded = false),
              child: InkWell(
                onTap: () {
                  setState(() => _isPrescriptionExpanded = !_isPrescriptionExpanded);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('📄 Opening prescription scanner...'), duration: Duration(seconds: 1)),
                  );
                },
                borderRadius: BorderRadius.circular(30),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  padding: EdgeInsets.symmetric(horizontal: _isPrescriptionExpanded ? 14 : 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: brandPurple,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [BoxShadow(color: brandPurple.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 4))],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.document_scanner_rounded, color: Colors.white, size: 20),
                      if (_isPrescriptionExpanded) ...[
                        const SizedBox(width: 6),
                        const Text('Upload Prescription', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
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
                  const Text('Filter Pharmacy Catalog', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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