import 'food_item.dart';

class Restaurant {
  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final double rating;
  final String deliveryTime;
  final List<FoodItem> menu;

  Restaurant({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.category,
    required this.rating,
    required this.deliveryTime,
    required this.menu,
  });

  get address => null;

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    var rawMenu = json['menu'] as List? ?? [];
    List<FoodItem> parsedMenu = rawMenu.map((item) {
      if (item is FoodItem) return item;
      if (item is Map<String, dynamic>) {
        return FoodItem.fromJson(item);
      }
      return FoodItem(
        id: '',
        name: 'Meal',
        description: '',
        price: 0.0,
        imagePath: json['imageUrl'] ?? '',
        category: json['category'] ?? '',
      );
    }).toList();

    return Restaurant(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      category: json['category'] as String? ?? '',
      rating: double.tryParse((json['rating'] ?? 5.0).toString()) ?? 5.0,
      deliveryTime: json['deliveryTime'] as String? ?? '30 min',
      menu: parsedMenu,
    );
  }
}