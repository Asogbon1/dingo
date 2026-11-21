import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dingo/screens/cart/cartscreen.dart';
import 'package:dingo/providers/cart_provider.dart';
import 'package:dingo/models/food_item.dart';
import 'package:dingo/widgets/food_details_sheet.dart';
import 'package:dingo/services/product_service.dart';
import 'package:dingo/widgets/floating_nav_bar.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // The currently selected category filter
  String _selectedCategory = 'All';

  // Advanced Filter & Sort State variables
  String _sortBy = 'Default'; 
  double _minRating = 0.0;
  double _maxPrice = 100.0;

  // List of available categories matching your backend
  final List<String> _categories = [
    'All',
    'Food',
    'Groceries',
    'Pharmacy',
    'Cosmetics',
    'Shops',
  ];

  // 🔥 MASSIVE FALLBACK CATALOG TO ENSURE NO TAB IS EVER EMPTY
  List<FoodItem> get _fallbackCatalogItems {
    return [
      // --- GROCERIES (10+ Items) ---
      FoodItem(id: 'g1', name: 'Fresh Apples (1kg)', description: 'Crisp and sweet fresh organic apples.', price: 4.50, imagePath: 'https://images.unsplash.com/photo-1560806887-1e4cd0b6fac6?auto=format&fit=crop&w=600&q=80', category: 'Groceries'),
      FoodItem(id: 'g2', name: 'Whole Wheat Bread', description: 'Freshly baked whole grain bread loaf.', price: 2.00, imagePath: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=600&q=80', category: 'Groceries'),
      FoodItem(id: 'g3', name: 'Organic Eggs (1 Dozen)', description: 'Farm fresh large brown eggs.', price: 3.20, imagePath: 'https://images.unsplash.com/photo-1506976785307-8732eca9c2a9?auto=format&fit=crop&w=600&q=80', category: 'Groceries'),
      FoodItem(id: 'g4', name: 'Fresh Cow Milk (1L)', description: 'Pasteurized full cream milk.', price: 2.50, imagePath: 'https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&fit=crop&w=600&q=80', category: 'Groceries'),
      FoodItem(id: 'g5', name: 'Premium Rice (5kg)', description: 'Long grain parboiled rice bag.', price: 12.00, imagePath: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?auto=format&fit=crop&w=600&q=80', category: 'Groceries'),
      FoodItem(id: 'g6', name: 'Extra Virgin Olive Oil', description: 'Cold-pressed organic olive oil (500ml).', price: 8.50, imagePath: 'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?auto=format&fit=crop&w=600&q=80', category: 'Groceries'),
      FoodItem(id: 'g7', name: 'Ripe Bananas (1 Bunch)', description: 'Sweet and perfectly ripe yellow bananas.', price: 1.80, imagePath: 'https://images.unsplash.com/photo-1603833665858-e61d17a86224?auto=format&fit=crop&w=600&q=80', category: 'Groceries'),
      FoodItem(id: 'g8', name: 'Irish Potatoes (2kg)', description: 'Freshly harvested large potatoes.', price: 4.00, imagePath: 'https://images.unsplash.com/photo-1518977672816-c8610eb675c5?auto=format&fit=crop&w=600&q=80', category: 'Groceries'),
      FoodItem(id: 'g9', name: 'Frozen Chicken Breast', description: 'Boneless and skinless chicken breasts (1kg).', price: 7.50, imagePath: 'https://images.unsplash.com/photo-1604503468506-a8da13d82791?auto=format&fit=crop&w=600&q=80', category: 'Groceries'),
      FoodItem(id: 'g10', name: 'Cheddar Cheese Block', description: 'Aged sharp cheddar cheese (400g).', price: 5.50, imagePath: 'https://images.unsplash.com/photo-1618164435735-414d33f66c04?auto=format&fit=crop&w=600&q=80', category: 'Groceries'),
      FoodItem(id: 'g11', name: 'Fresh Carrots', description: 'Crunchy organic carrots (1kg).', price: 2.20, imagePath: 'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?auto=format&fit=crop&w=600&q=80', category: 'Groceries'),

      // --- PHARMACY (10+ Items) ---
      FoodItem(id: 'p1', name: 'Paracetamol 500mg', description: 'Fast relief for headaches and pain (24 tablets).', price: 1.50, imagePath: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?auto=format&fit=crop&w=600&q=80', category: 'Pharmacy'),
      FoodItem(id: 'p2', name: 'Vitamin C 1000mg', description: 'Immune support effervescent tablets.', price: 4.00, imagePath: 'https://images.unsplash.com/photo-1577401239170-897942555fb3?auto=format&fit=crop&w=600&q=80', category: 'Pharmacy'),
      FoodItem(id: 'p3', name: 'Complete First Aid Kit', description: 'Essential medical supplies for emergencies.', price: 15.00, imagePath: 'https://images.unsplash.com/photo-1603398938378-e54eab446dde?auto=format&fit=crop&w=600&q=80', category: 'Pharmacy'),
      FoodItem(id: 'p4', name: 'Cough & Cold Syrup', description: 'Soothing relief for dry coughs and sore throats.', price: 5.50, imagePath: 'https://images.unsplash.com/photo-1584017911766-d451b3d0e843?auto=format&fit=crop&w=600&q=80', category: 'Pharmacy'),
      FoodItem(id: 'p5', name: 'Ibuprofen 400mg', description: 'Anti-inflammatory pain relief capsules.', price: 2.80, imagePath: 'https://images.unsplash.com/photo-1631549916768-4119b2e5f926?auto=format&fit=crop&w=600&q=80', category: 'Pharmacy'),
      FoodItem(id: 'p6', name: 'Allergy Relief Pills', description: 'Non-drowsy antihistamine tablets.', price: 6.00, imagePath: 'https://images.unsplash.com/photo-1550572017-edb3075c3fdd?auto=format&fit=crop&w=600&q=80', category: 'Pharmacy'),
      FoodItem(id: 'p7', name: 'Band-Aids (50 Pack)', description: 'Waterproof sterile adhesive bandages.', price: 3.50, imagePath: 'https://images.unsplash.com/photo-1596755389378-c31d21fd1273?auto=format&fit=crop&w=600&q=80', category: 'Pharmacy'),
      FoodItem(id: 'p8', name: 'Digital Thermometer', description: 'Fast reading clinical thermometer.', price: 8.99, imagePath: 'https://images.unsplash.com/photo-1584362917165-526a968579e8?auto=format&fit=crop&w=600&q=80', category: 'Pharmacy'),
      FoodItem(id: 'p9', name: 'Antiseptic Cream', description: 'Healing cream for minor cuts and burns.', price: 4.20, imagePath: 'https://images.unsplash.com/photo-1607619056574-7b8d3ee536b2?auto=format&fit=crop&w=600&q=80', category: 'Pharmacy'),
      FoodItem(id: 'p10', name: 'Hand Sanitizer Gel', description: 'Kills 99.9% of germs, with aloe vera (250ml).', price: 2.50, imagePath: 'https://images.unsplash.com/photo-1584483766114-2cea6facdf57?auto=format&fit=crop&w=600&q=80', category: 'Pharmacy'),
      FoodItem(id: 'p11', name: 'Omega-3 Fish Oil', description: 'Heart and brain health supplements (60 softgels).', price: 12.50, imagePath: 'https://images.unsplash.com/photo-1577401239170-897942555fb3?auto=format&fit=crop&w=600&q=80', category: 'Pharmacy'),

      // --- COSMETICS (10+ Items) ---
      FoodItem(id: 'c1', name: 'Matte Liquid Lipstick', description: 'Long-lasting vibrant red matte finish.', price: 12.00, imagePath: 'https://images.unsplash.com/photo-1586495777744-4413f21062fa?auto=format&fit=crop&w=600&q=80', category: 'Cosmetics'),
      FoodItem(id: 'c2', name: 'Hydrating Face Wash', description: 'Gentle foaming cleanser for all skin types.', price: 9.50, imagePath: 'https://images.unsplash.com/photo-1556228578-0d85b1a4d571?auto=format&fit=crop&w=600&q=80', category: 'Cosmetics'),
      FoodItem(id: 'c3', name: 'SPF 50 Sunscreen', description: 'Broad spectrum lightweight daily protection.', price: 14.00, imagePath: 'https://images.unsplash.com/photo-1526947425960-945c6e72858f?auto=format&fit=crop&w=600&q=80', category: 'Cosmetics'),
      FoodItem(id: 'c4', name: 'Daily Moisturizing Lotion', description: 'Rich shea butter body lotion for dry skin.', price: 8.00, imagePath: 'https://images.unsplash.com/photo-1608248593842-8021c6a1e3ac?auto=format&fit=crop&w=600&q=80', category: 'Cosmetics'),
      FoodItem(id: 'c5', name: 'Volumizing Mascara', description: 'Intense black waterproof mascara.', price: 11.50, imagePath: 'https://images.unsplash.com/photo-1596462502278-27bf85033e5a?auto=format&fit=crop&w=600&q=80', category: 'Cosmetics'),
      FoodItem(id: 'c6', name: 'Nude Eyeshadow Palette', description: '12 highly pigmented neutral shades.', price: 18.00, imagePath: 'https://images.unsplash.com/photo-1512496015851-a1c8488344e2?auto=format&fit=crop&w=600&q=80', category: 'Cosmetics'),
      FoodItem(id: 'c7', name: 'Micellar Makeup Remover', description: 'Cleanses and soothes skin without rinsing.', price: 7.50, imagePath: 'https://images.unsplash.com/photo-1629198688000-71f23e745b6e?auto=format&fit=crop&w=600&q=80', category: 'Cosmetics'),
      FoodItem(id: 'c8', name: 'Gel Nail Polish Set', description: 'Set of 4 vibrant gel polish colors.', price: 15.00, imagePath: 'https://images.unsplash.com/photo-1522337660859-02fbefca4702?auto=format&fit=crop&w=600&q=80', category: 'Cosmetics'),
      FoodItem(id: 'c9', name: 'Argan Hair Serum', description: 'Anti-frizz smoothing oil for shiny hair.', price: 10.00, imagePath: 'https://images.unsplash.com/photo-1608248543803-ba4f8c70ae0b?auto=format&fit=crop&w=600&q=80', category: 'Cosmetics'),
      FoodItem(id: 'c10', name: 'Vitamin C Glow Serum', description: 'Brightening facial serum with hyaluronic acid.', price: 22.00, imagePath: 'https://images.unsplash.com/photo-1620916566398-39f1143ab7be?auto=format&fit=crop&w=600&q=80', category: 'Cosmetics'),

      // --- SHOPS / GENERAL (10+ Items) ---
      FoodItem(id: 's1', name: 'AA Alkaline Batteries', description: 'Long-lasting 4-pack batteries.', price: 4.00, imagePath: 'https://images.unsplash.com/photo-1611077543803-188b688d071a?auto=format&fit=crop&w=600&q=80', category: 'Shops'),
      FoodItem(id: 's2', name: 'Spiral Notepads (3-Pack)', description: 'A5 lined notebooks for work or school.', price: 6.50, imagePath: 'https://images.unsplash.com/photo-1531346878377-a541fa96be69?auto=format&fit=crop&w=600&q=80', category: 'Shops'),
      FoodItem(id: 's3', name: 'Black Ballpoint Pens', description: 'Smooth writing pens (Pack of 10).', price: 3.00, imagePath: 'https://images.unsplash.com/photo-1585336261022-680e295ce3fe?auto=format&fit=crop&w=600&q=80', category: 'Shops'),
      FoodItem(id: 's4', name: '3-Meter Extension Cord', description: 'Surge protector with 4 power outlets.', price: 12.00, imagePath: 'https://images.unsplash.com/photo-1558442074-3c19857bc1dc?auto=format&fit=crop&w=600&q=80', category: 'Shops'),
      FoodItem(id: 's5', name: 'Heavy Duty Super Glue', description: 'Bonds instantly to metal, plastic, and wood.', price: 2.50, imagePath: 'https://images.unsplash.com/photo-1586075010923-2dd4570fb338?auto=format&fit=crop&w=600&q=80', category: 'Shops'),
      FoodItem(id: 's6', name: 'Lemon Dishwashing Liquid', description: 'Tough on grease, gentle on hands (750ml).', price: 3.50, imagePath: 'https://images.unsplash.com/photo-1584820927498-cafe8c1c9695?auto=format&fit=crop&w=600&q=80', category: 'Shops'),
      FoodItem(id: 's7', name: 'Lavender Laundry Detergent', description: 'Liquid detergent for fresh clothes (2L).', price: 9.00, imagePath: 'https://images.unsplash.com/photo-1610557892470-55d9e80c0bce?auto=format&fit=crop&w=600&q=80', category: 'Shops'),
      FoodItem(id: 's8', name: '9W LED Light Bulbs', description: 'Energy-saving daylight white bulbs (2-Pack).', price: 5.50, imagePath: 'https://images.unsplash.com/photo-1550989460-0adf9ea622e2?auto=format&fit=crop&w=600&q=80', category: 'Shops'),
      FoodItem(id: 's9', name: 'Heavy Duty Trash Bags', description: 'Large multi-purpose black bin bags (20 Count).', price: 4.80, imagePath: 'https://images.unsplash.com/photo-1605600659914-1e0e7a177254?auto=format&fit=crop&w=600&q=80', category: 'Shops'),
      FoodItem(id: 's10', name: 'Soft Facial Tissues', description: 'Premium 2-ply tissue boxes (3-Pack).', price: 5.00, imagePath: 'https://images.unsplash.com/photo-1584556812952-905ffd0c611a?auto=format&fit=crop&w=600&q=80', category: 'Shops'),

      // --- FOOD (10+ Additional Items just in case) ---
      FoodItem(id: 'f1', name: 'Spicy Jollof Rice Combo', description: 'Authentic party jollof with fried plantain and grilled chicken.', price: 8.50, imagePath: 'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?auto=format&fit=crop&w=600&q=80', category: 'Food'),
      FoodItem(id: 'f2', name: 'Grilled Chicken & Chips', description: 'Crispy fries served with tender grilled chicken breast.', price: 9.00, imagePath: 'https://images.unsplash.com/photo-1598514982205-f36b96d1e8d4?auto=format&fit=crop&w=600&q=80', category: 'Food'),
      FoodItem(id: 'f3', name: 'Beef Suya Wrap', description: 'Spicy roasted beef wrapped in soft flatbread with veggies.', price: 6.00, imagePath: 'https://images.unsplash.com/photo-1626700051175-6818013e1d4f?auto=format&fit=crop&w=600&q=80', category: 'Food'),
      FoodItem(id: 'f4', name: 'Pepper Soup & Bread', description: 'Hot and spicy assorted meat pepper soup.', price: 7.50, imagePath: 'https://images.unsplash.com/photo-1548943487-a2e4b43b3780?auto=format&fit=crop&w=600&q=80', category: 'Food'),
      FoodItem(id: 'f5', name: 'Pounded Yam & Egusi', description: 'Smooth pounded yam served with rich egusi soup.', price: 11.00, imagePath: 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&w=600&q=80', category: 'Food'),
      FoodItem(id: 'f6', name: 'Chicken Shawarma', description: 'Loaded shawarma with double sausage and chicken.', price: 5.50, imagePath: 'https://images.unsplash.com/photo-1529006557810-274b9b2fc783?auto=format&fit=crop&w=600&q=80', category: 'Food'),
      FoodItem(id: 'f7', name: 'Margherita Pizza', description: 'Classic cheese and tomato pizza.', price: 12.00, imagePath: 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&w=600&q=80', category: 'Food'),
      FoodItem(id: 'f8', name: 'Spicy Fried Wings (12pcs)', description: 'Crispy chicken wings tossed in hot sauce.', price: 14.00, imagePath: 'https://images.unsplash.com/photo-1608039829572-78524f79c4c7?auto=format&fit=crop&w=600&q=80', category: 'Food'),
      FoodItem(id: 'f9', name: 'Seafood Pasta', description: 'Rich creamy pasta with shrimp and calamari.', price: 15.50, imagePath: 'https://images.unsplash.com/photo-1563379926898-05f4575a45d8?auto=format&fit=crop&w=600&q=80', category: 'Food'),
      FoodItem(id: 'f10', name: 'Grilled Catfish', description: 'Whole spicy grilled catfish with plantains.', price: 18.00, imagePath: 'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?auto=format&fit=crop&w=600&q=80', category: 'Food'),
    ];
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
              margin: const EdgeInsets.only(
                left: 16,
                right: 16,
                bottom: 105,
              ),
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

  /// Opens the advanced filter and sort bottom sheet
  void _showFilterBottomSheet(BuildContext context, Color brandPurple) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.75,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Filter & Sort Catalog",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  
                  // Sort Options Section
                  const Text(
                    "Sort By",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _buildFilterChip('Default', _sortBy == 'Default', (val) {
                        setModalState(() => _sortBy = 'Default');
                        setState(() {});
                      }),
                      _buildFilterChip('Price: Low to High', _sortBy == 'Price: Low to High', (val) {
                        setModalState(() => _sortBy = 'Price: Low to High');
                        setState(() {});
                      }),
                      _buildFilterChip('Price: High to Low', _sortBy == 'Price: High to Low', (val) {
                        setModalState(() => _sortBy = 'Price: High to Low');
                        setState(() {});
                      }),
                      _buildFilterChip('Highest Rated', _sortBy == 'Highest Rated', (val) {
                        setModalState(() => _sortBy = 'Highest Rated');
                        setState(() {});
                      }),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Minimum Rating Filter
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Minimum Rating",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Text(
                        _minRating == 0 ? 'Any' : '${_minRating.toStringAsFixed(1)} ★ & above',
                        style: TextStyle(color: brandPurple, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  Slider(
                    value: _minRating,
                    min: 0,
                    max: 5,
                    divisions: 10,
                    activeColor: brandPurple,
                    inactiveColor: brandPurple.withValues(alpha: 0.2),
                    label: _minRating.toStringAsFixed(1),
                    onChanged: (val) {
                      setModalState(() => _minRating = val);
                      setState(() {});
                    },
                  ),

                  const SizedBox(height: 10),

                  // Reset & Apply Actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: brandPurple),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () {
                            setModalState(() {
                              _sortBy = 'Default';
                              _minRating = 0.0;
                              _maxPrice = 100.0;
                            });
                            setState(() {});
                          },
                          child: Text("Reset", style: TextStyle(color: brandPurple, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brandPurple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Apply Filters", style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, Function(bool) onSelected) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFF8B68F0).withValues(alpha: 0.2),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFF8B68F0) : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      onSelected: onSelected,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: false,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Action Bar with Filter Icon
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.tune_rounded, color: brandPurple, size: 26),
                      tooltip: "Filter & Sort",
                      onPressed: () => _showFilterBottomSheet(context, brandPurple),
                    ),
                    const Text(
                      "Catalog",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: brandPurple,
                      ),
                    ),
                    Consumer<CartProvider>(
                      builder: (context, cart, child) {
                        return Stack(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.shopping_bag_outlined, color: brandPurple, size: 26),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const CartScreen()),
                                );
                              },
                            ),
                            if (cart.itemCount > 0)
                              Positioned(
                                right: 6,
                                top: 6,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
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
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Search Bar Input
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: brandPurple.withValues(alpha: 0.5),
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val.trim().toLowerCase();
                      });
                    },
                    decoration: InputDecoration(
                      icon: Icon(Icons.search, color: brandPurple.withValues(alpha: 0.6), size: 20),
                      hintText: "Search products... (e.g., Pizza, Paracetamol)",
                      hintStyle: TextStyle(color: brandPurple.withValues(alpha: 0.5), fontSize: 14),
                      border: InputBorder.none,
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18, color: brandPurple),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Horizontal Category Filter Bar
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _categories.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final isSelected = _selectedCategory == category;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? brandPurple : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? brandPurple : brandPurple.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            category,
                            style: TextStyle(
                              color: isSelected ? Colors.white : brandPurple,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Dynamic Supabase Grid Search, Filter & Sort
              FutureBuilder<List<FoodItem>>(
                future: ProductService.fetchProducts(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 60.0),
                        child: CircularProgressIndicator(color: brandPurple),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16),
                      child: Text(
                        "Failed to load catalog: ${snapshot.error}",
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  // 🔥 COMBINE REAL DB ITEMS WITH OUR MASSIVE FALLBACK CATALOG
                  final dbProducts = snapshot.data ?? [];
                  final allProducts = [...dbProducts, ..._fallbackCatalogItems];

                  // Apply Category, Search, and Rating Filters
                  final filteredProducts = allProducts.where((item) {
                    final matchesCategory = (_selectedCategory == 'All' || item.category == _selectedCategory);
                    final matchesRating = item.rating >= _minRating;

                    final name = item.name.toLowerCase();
                    final description = item.description.toLowerCase();
                    final category = item.category.toLowerCase();
                    final restaurant = item.restaurantName.toLowerCase();

                    final matchesSearch = name.contains(_searchQuery) ||
                        description.contains(_searchQuery) ||
                        category.contains(_searchQuery) ||
                        restaurant.contains(_searchQuery);

                    return matchesCategory && matchesRating && matchesSearch;
                  }).toList();

                  // Apply Sorting Logic
                  if (_sortBy == 'Price: Low to High') {
                    filteredProducts.sort((a, b) => a.price.compareTo(b.price));
                  } else if (_sortBy == 'Price: High to Low') {
                    filteredProducts.sort((a, b) => b.price.compareTo(a.price));
                  } else if (_sortBy == 'Highest Rated') {
                    filteredProducts.sort((a, b) => b.rating.compareTo(a.rating));
                  }

                  if (filteredProducts.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.0),
                        child: Text(
                          "No matching items found.",
                          style: TextStyle(color: Colors.grey, fontSize: 15),
                        ),
                      ),
                    );
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredProducts.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.7,
                    ),
                    itemBuilder: (context, index) {
                      final food = filteredProducts[index];
                      return _buildGridCard(
                        context,
                        food,
                        brandPurple,
                        isDark,
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 110),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const FloatingNavBar(selectedIndex: 2),
    );
  }

  Widget _buildGridCard(
    BuildContext context,
    FoodItem food,
    Color purpleColor,
    bool isDark,
  ) {
    return GestureDetector(
      onTap: () => _showFoodDetails(context, food),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: food.imagePath.startsWith('http')
                        ? Image.network(
                            food.imagePath,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) => _buildImageFallback(purpleColor),
                          )
                        : Image.asset(
                            food.imagePath.isNotEmpty ? food.imagePath : "assets/imageseven.jpg",
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) => _buildImageFallback(purpleColor),
                          ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: purpleColor,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))
                      ],
                    ),
                    child: Text(
                      "₦${(food.price * 1200.0).toStringAsFixed(0)}", 
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))
                      ],
                    ),
                    child: Icon(Icons.add_shopping_cart_rounded, color: purpleColor, size: 16),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: purpleColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    food.restaurantName.isNotEmpty ? food.restaurantName : 'Dingo Store',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 9, color: purpleColor, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 4),
                // 🔥 Dynamic text color for dark mode support
                Text(
                  food.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  food.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark ? Colors.white60 : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageFallback(Color brandPurple) {
    return Container(
      color: brandPurple.withValues(alpha: 0.1),
      child: Center(
        child: Icon(
          Icons.fastfood,
          color: brandPurple,
          size: 32,
        ),
      ),
    );
  }
}