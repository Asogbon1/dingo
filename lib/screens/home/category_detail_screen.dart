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

          // Clear previous snackbars and show floating snackbar elevated above bottom area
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
                bottom: 24,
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

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // Differentiate meals by price tier
    final budgetItems = category.items.where((i) => i.price < 10.0).toList();
    final classicItems = category.items.where((i) => i.price >= 10.0 && i.price <= 20.0).toList();
    final premiumItems = category.items.where((i) => i.price > 20.0).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? Theme.of(context).scaffoldBackgroundColor : brandPurple,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: isDark ? brandPurple : Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          category.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? brandPurple : Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (category.description.isNotEmpty) ...[
              Text(
                category.description,
                style: TextStyle(
                  color: isDark ? Colors.white60 : Colors.black54,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Display categorized sections if populated
            if (budgetItems.isNotEmpty)
              _buildSection(context, "Budget Friendly (< \$10)", budgetItems, brandPurple, isDark),
            
            if (classicItems.isNotEmpty)
              _buildSection(context, "Classic Favorites (\$10 - \$20)", classicItems, brandPurple, isDark),

            if (premiumItems.isNotEmpty)
              _buildSection(context, "Premium Selection (> \$20)", premiumItems, brandPurple, isDark),

            // Fallback section if no price tier matched
            if (budgetItems.isEmpty && classicItems.isEmpty && premiumItems.isEmpty)
              _buildSection(context, "All Meals", category.items, brandPurple, isDark),

            const SizedBox(height: 20),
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
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: brandPurple.withValues(alpha: 0.12),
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
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (ctx, idx) {
            final item = items[idx];
            return ListTile(
              contentPadding: const EdgeInsets.all(8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isDark ? Colors.white24 : Colors.grey.shade200,
                ),
              ),
              tileColor: isDark ? const Color(0xFF1B1428) : Colors.white,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 60,
                  height: 60,
                  child: item.imagePath.startsWith('http')
                      ? Image.network(
                          item.imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) =>
                              _buildImageFallback(brandPurple),
                        )
                      : Image.asset(
                          item.imagePath.isNotEmpty ? item.imagePath : "assets/imageseven.jpg",
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) =>
                              _buildImageFallback(brandPurple),
                        ),
                ),
              ),
              title: Text(
                item.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              subtitle: Text(
                item.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isDark ? Colors.white60 : Colors.grey,
                ),
              ),
              trailing: Text(
                "\$${item.price.toStringAsFixed(2)}",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: brandPurple,
                  fontSize: 15,
                ),
              ),
              onTap: () => _showFoodDetails(context, item),
            );
          },
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildImageFallback(Color brandPurple) {
    return Container(
      color: brandPurple.withValues(alpha: 0.1),
      child: Center(
        child: Icon(
          Icons.fastfood_rounded,
          color: brandPurple,
          size: 24,
        ),
      ),
    );
  }
}