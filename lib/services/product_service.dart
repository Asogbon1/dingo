import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dingo/main.dart'; // Access global supabase instance
import '../models/food_item.dart';

class ProductService {
  /// Local fallback mock data (16 items)
  static List<FoodItem> getMockProducts() {
    return [
      FoodItem(
        id: '1',
        name: 'Cheeseburger Deluxe',
        description: 'Juicy beef patty with cheddar cheese and fresh lettuce',
        price: 9.99,
        imagePath: 'assets/imagetwo.jpg',
        category: 'Burgers',
        rating: 4.8,
      ),
      FoodItem(
        id: '2',
        name: 'Iced Caramel Latte',
        description: 'Rich espresso with caramel and cold milk',
        price: 4.75,
        imagePath: 'assets/imagethree.jpg',
        category: 'Drinks',
        rating: 4.9,
      ),
      FoodItem(
        id: '3',
        name: 'Pepperoni Pizza',
        description: 'Classic pepperoni with mozzarella and tomato sauce',
        price: 14.50,
        imagePath: 'assets/imagefour.jpg',
        category: 'Pizza',
        rating: 4.7,
      ),
      FoodItem(
        id: '4',
        name: 'Crispy Chicken Wings',
        description: 'Spicy buffalo chicken wings with ranch dip',
        price: 11.20,
        imagePath: 'assets/imagefive.jpg',
        category: 'Sides',
        rating: 4.6,
      ),
      FoodItem(
        id: '5',
        name: 'Avocado Toast',
        description: 'Sourdough toast topped with fresh avocado and seeds',
        price: 8.50,
        imagePath: 'assets/imagesix.jpg',
        category: 'Breakfast',
        rating: 4.5,
      ),
      FoodItem(
        id: '6',
        name: 'Grilled Salmon',
        description: 'Fresh Atlantic salmon served with green veggies',
        price: 18.99,
        imagePath: 'assets/imageseven.jpg',
        category: 'Mains',
        rating: 4.8,
      ),
      FoodItem(
        id: '7',
        name: 'Chocolate Fudge Cake',
        description: 'Decadent chocolate layer cake with fudge icing',
        price: 6.50,
        imagePath: 'assets/imageeight.jpg',
        category: 'Dessert',
        rating: 4.9,
      ),
      FoodItem(
        id: '8',
        name: 'Fresh Berry Smoothie',
        description: 'Blended strawberries, blueberries, and yogurt',
        price: 5.25,
        imagePath: 'assets/imagenine.jpg',
        category: 'Drinks',
        rating: 4.7,
      ),
      FoodItem(
        id: '9',
        name: 'Caesar Salad',
        description: 'Crisp romaine with parmesan, croutons, and Caesar dressing',
        price: 8.99,
        imagePath: 'assets/imageten.jpg',
        category: 'Salads',
        rating: 4.4,
      ),
      FoodItem(
        id: '10',
        name: 'BBQ Ribs Stack',
        description: 'Slow-cooked tender pork ribs glazed in BBQ sauce',
        price: 21.00,
        imagePath: 'assets/imageeleven.jpg',
        category: 'Mains',
        rating: 4.9,
      ),
      FoodItem(
        id: '11',
        name: 'Club Sandwich',
        description: 'Triple-decker turkey, bacon, lettuce, and tomato',
        price: 10.50,
        imagePath: 'assets/imagetwelve.jpg',
        category: 'Sandwiches',
        rating: 4.6,
      ),
      FoodItem(
        id: '12',
        name: 'Matcha Green Tea',
        description: 'Authentic Japanese ceremonial grade matcha latte',
        price: 5.00,
        imagePath: 'assets/imagethirteen.jpg',
        category: 'Drinks',
        rating: 4.8,
      ),
      FoodItem(
        id: '13',
        name: 'Truffle Fries',
        description: 'Crispy fries tossed with truffle oil and parmesan',
        price: 7.00,
        imagePath: 'assets/imagefourteen.jpg',
        category: 'Sides',
        rating: 4.7,
      ),
      FoodItem(
        id: '14',
        name: 'Spaghetti Carbonara',
        description: 'Traditional Italian pasta with pancetta and cream',
        price: 15.00,
        imagePath: 'assets/imagetwo.jpg',
        category: 'Pasta',
        rating: 4.8,
      ),
      FoodItem(
        id: '15',
        name: 'Tacos Supreme',
        description: 'Three crispy tacos with seasoned beef and fresh salsa',
        price: 12.00,
        imagePath: 'assets/imagethree.jpg',
        category: 'Mexican',
        rating: 4.6,
      ),
      FoodItem(
        id: '16',
        name: 'Mango Sorbet',
        description: 'Refreshing tropical mango fruit sorbet',
        price: 4.99,
        imagePath: 'assets/imagefour.jpg',
        category: 'Dessert',
        rating: 4.9,
      ),
    ];
  }

  /// Fetches all products from the Supabase `products` table
  static Future<List<FoodItem>> fetchProducts() async {
    try {
      final response = await supabase
          .from('products')
          .select()
          .order('name', ascending: true);

      final List<dynamic> data = response as List<dynamic>;

      if (data.isEmpty) {
        return getMockProducts();
      }

      return data.map((item) {
        final String rawImg = item['image_url'] ?? item['imagePath'] ?? '';
        return FoodItem(
          id: item['id']?.toString() ?? '',
          name: item['name'] ?? 'Unknown Item',
          description: item['description'] ?? '',
          price: (item['price'] as num?)?.toDouble() ?? 0.0,
          imagePath: rawImg.isNotEmpty ? rawImg : 'assets/imageseven.jpg',
          category: item['category'] ?? 'General',
          rating: (item['rating'] as num?)?.toDouble() ?? 4.5,
        );
      }).toList();
    } catch (e) {
      debugPrint("Error fetching products from Supabase: $e");
      return getMockProducts();
    }
  }

  /// Fetches products filtered by category
  static Future<List<FoodItem>> fetchProductsByCategory(String category) async {
    if (category == 'All' || category.isEmpty) return fetchProducts();

    try {
      final response = await supabase
          .from('products')
          .select()
          .eq('category', category)
          .order('name', ascending: true);

      final List<dynamic> data = response as List<dynamic>;

      if (data.isEmpty) {
        return _filterMockByCategory(category);
      }

      return data.map((item) {
        final String rawImg = item['image_url'] ?? item['imagePath'] ?? '';
        return FoodItem(
          id: item['id']?.toString() ?? '',
          name: item['name'] ?? 'Unknown Item',
          description: item['description'] ?? '',
          price: (item['price'] as num?)?.toDouble() ?? 0.0,
          imagePath: rawImg.isNotEmpty ? rawImg : 'assets/imageseven.jpg',
          category: item['category'] ?? 'General',
          rating: (item['rating'] as num?)?.toDouble() ?? 4.5,
        );
      }).toList();
    } catch (e) {
      debugPrint("Error fetching category products: $e");
      return _filterMockByCategory(category);
    }
  }

  static List<FoodItem> _filterMockByCategory(String category) {
    return getMockProducts()
        .where((item) => item.category.toLowerCase() == category.toLowerCase())
        .toList();
  }
}