class FoodItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imagePath;
  final String category;
  final double rating;

  FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imagePath,
    required this.category,
    this.rating = 4.5,
  });
}