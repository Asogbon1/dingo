class FoodItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imagePath;
  final String category;
  final double rating;
  final String restaurantName; // <--- Added restaurant name property

  FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imagePath,
    required this.category,
    this.rating = 4.5,
    this.restaurantName = 'Dingo Store', // <--- Default fallback vendor name
    String? restaurantId,
  });

  /// Converts [FoodItem] into a JSON Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imagePath': imagePath,
      'category': category,
      'rating': rating,
      'restaurantName': restaurantName,
    };
  }

  /// Factory constructor to create a [FoodItem] from a JSON Map safely
  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? 'Unknown Item',
      description: json['description'] as String? ?? '',
      price: double.tryParse((json['price'] ?? 0).toString()) ?? 0.0,
      imagePath: json['imagePath'] as String? ?? 'assets/imageseven.jpg',
      category: json['category'] as String? ?? 'General',
      rating: double.tryParse((json['rating'] ?? 4.5).toString()) ?? 4.5,
      // Safely check various possible keys for restaurant name in your database table
      restaurantName: json['restaurantName'] as String? ??
          json['restaurant_name'] as String? ??
          json['store_name'] as String? ??
          'Dingo Store',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is FoodItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  get restaurantId => null;
}