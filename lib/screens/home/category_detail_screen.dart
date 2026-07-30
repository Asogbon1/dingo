import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dingo/providers/cart_provider.dart';
import 'package:dingo/models/food_item.dart';
import 'package:dingo/models/category_model.dart';
import 'package:dingo/widgets/food_details_sheet.dart';

class CategoryDetailScreen extends StatelessWidget {
  final CategoryData category;

  const CategoryDetailScreen({super.key, required this.category});

  void _showFoodDetails(BuildContext context, FoodItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => FoodDetailsSheet(
        item: item,
        onAddToCart: (food, qty) {
          Provider.of<CartProvider>(context, listen: false).addItem(food, qty);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${food.name} added to cart!'),
              backgroundColor: const Color(0xFF8B68F0),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);

    // Differentiate meals by price tier
    final budgetItems = category.items.where((i) => i.price < 10.0).toList();
    final classicItems = category.items.where((i) => i.price >= 10.0 && i.price <= 20.0).toList();
    final premiumItems = category.items.where((i) => i.price > 20.0).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBFD),
      appBar: AppBar(
        backgroundColor: brandPurple,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          category.title, // <-- Explicitly displays "Combos", "Fast Food", etc.
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              category.description,
              style: const TextStyle(color: Colors.black54, fontSize: 14),
            ),
            const SizedBox(height: 20),

            if (budgetItems.isNotEmpty)
              _buildSection(context, "Budget Friendly (< \$10)", budgetItems, brandPurple),
            
            if (classicItems.isNotEmpty)
              _buildSection(context, "Classic Favorites (\$10 - \$20)", classicItems, brandPurple),

            if (premiumItems.isNotEmpty)
              _buildSection(context, "Premium Selection (> \$20)", premiumItems, brandPurple),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<FoodItem> items,
    Color brandPurple,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: brandPurple.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: brandPurple,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (ctx, idx) {
            final item = items[idx];
            return ListTile(
              contentPadding: const EdgeInsets.all(8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              tileColor: Colors.white,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(item.imagePath, width: 60, height: 60, fit: BoxFit.cover),
              ),
              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(item.description, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: Text(
                "\$${item.price.toStringAsFixed(2)}",
                style: TextStyle(fontWeight: FontWeight.bold, color: brandPurple, fontSize: 15),
              ),
              onTap: () => _showFoodDetails(context, item),
            );
          },
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}