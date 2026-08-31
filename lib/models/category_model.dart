import 'package:dingo/models/food_item.dart';

class CategoryData {
  final String id;
  final String title;
  final String imagePath;
  final String description;
  final List<FoodItem> items;

  CategoryData({
    required this.id,
    required this.title,
    required this.imagePath,
    required this.description,
    required this.items,
  });

  /// Creates a copy of [CategoryData] with updated fields
  CategoryData copyWith({
    String? id,
    String? title,
    String? imagePath,
    String? description,
    List<FoodItem>? items,
  }) {
    return CategoryData(
      id: id ?? this.id,
      title: title ?? this.title,
      imagePath: imagePath ?? this.imagePath,
      description: description ?? this.description,
      items: items ?? this.items,
    );
  }

  /// Converts [CategoryData] to a JSON Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imagePath': imagePath,
      'description': description,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  /// Creates a [CategoryData] instance safely from a JSON Map
  factory CategoryData.fromJson(Map<String, dynamic> json) {
    var rawItems = json['items'] as List? ?? [];
    List<FoodItem> parsedItems = rawItems
        .map((i) => FoodItem.fromJson(i as Map<String, dynamic>))
        .toList();

    return CategoryData(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? 'Category',
      imagePath: json['imagePath'] as String? ?? 'assets/imagefive.jpg',
      description: json['description'] as String? ?? '',
      items: parsedItems,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CategoryData && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  String? get name => title;
}

final List<CategoryData> appCategories = [
  CategoryData(
    id: "combos",
    title: "Combos",
    imagePath: "assets/imagefive.jpg",
    description: "Multi-item feast deals and paired value boxes",
    items: [
      FoodItem(
        id: "c1",
        name: "Family Meal Box",
        price: 24.99,
        imagePath: "assets/imagefive.jpg",
        description: "Budget • 4 burgers, 2 large fries & 4 drinks",
        category: "Combos",
      ),
      FoodItem(
        id: "c2",
        name: "Dingo Value Combo",
        price: 18.50,
        imagePath: "assets/imageseven.jpg",
        description: "Classic • 2 signature burgers with seasoned fries",
        category: "Combos",
      ),
      FoodItem(
        id: "c3",
        name: "Chef's Deluxe Tower",
        price: 32.00,
        imagePath: "assets/imagethirteen.jpg",
        description: "Premium • Double gourmet burgers, wings & craft dips",
        category: "Combos",
      ),
    ],
  ),
  CategoryData(
    id: "fast_food",
    title: "Fast Food",
    imagePath: "assets/imagefourteen.jpg",
    description: "Quick, hot, and crispy favorites made fresh",
    items: [
      FoodItem(
        id: "f1",
        name: "Crispy Chicken Tenders",
        price: 8.50,
        imagePath: "assets/imagefourteen.jpg",
        description: "Budget • 5-piece golden fried tenders",
        category: "Fast Food",
      ),
      FoodItem(
        id: "f2",
        name: "Loaded Cheese Fries",
        price: 12.00,
        imagePath: "assets/imagesix.jpg",
        description: "Classic • Melted cheddar, jalapeños & bacon bits",
        category: "Fast Food",
      ),
      FoodItem(
        id: "f3",
        name: "Glazed BBQ Wings Bucket",
        price: 21.50,
        imagePath: "assets/imageeleven.jpg",
        description: "Premium • 12-piece smoked glaze wings",
        category: "Fast Food",
      ),
    ],
  ),
  CategoryData(
    id: "healthy",
    title: "Healthy",
    imagePath: "assets/imageeleven.jpg",
    description: "Clean, organic, nutrient-dense bowls and salads",
    items: [
      FoodItem(
        id: "h1",
        name: "Garden Green Salad",
        price: 9.00,
        imagePath: "assets/imageeleven.jpg",
        description: "Budget • Fresh greens, cherry tomatoes & vinaigrette",
        category: "Healthy",
      ),
      FoodItem(
        id: "h2",
        name: "Avocado Quinoa Bowl",
        price: 14.50,
        imagePath: "assets/imagenine.jpg",
        description: "Classic • Roasted chickpeas, avocado & kale",
        category: "Healthy",
      ),
      FoodItem(
        id: "h3",
        name: "Grilled Salmon Power Bowl",
        price: 22.00,
        imagePath: "assets/imageeight.jpg",
        description: "Premium • Wild salmon, edamame & sesame dressing",
        category: "Healthy",
      ),
    ],
  ),
  CategoryData(
    id: "burgers",
    title: "Burgers",
    imagePath: "assets/imagesix.jpg",
    description: "Flame-grilled juicy beef and chicken smash burgers",
    items: [
      FoodItem(
        id: "b1",
        name: "Classic Cheeseburger",
        price: 7.99,
        imagePath: "assets/imagesix.jpg",
        description: "Budget • Single patty, cheddar & signature sauce",
        category: "Burgers",
      ),
      FoodItem(
        id: "b2",
        name: "Smoky Bacon BBQ Burger",
        price: 13.50,
        imagePath: "assets/imageseven.jpg",
        description: "Classic • Double patty, crispy bacon & smoked BBQ",
        category: "Burgers",
      ),
      FoodItem(
        id: "b3",
        name: "Truffle Wagyu Melt",
        price: 25.00,
        imagePath: "assets/imagethirteen.jpg",
        description: "Premium • Aged Wagyu beef, truffle butter & brioche",
        category: "Burgers",
      ),
    ],
  ),
  CategoryData(
    id: "drinks",
    title: "Drinks",
    imagePath: "assets/imageeight.jpg",
    description: "Chilled craft sodas, fresh juices, and boba teas",
    items: [
      FoodItem(
        id: "d1",
        name: "Iced Hibiscus Tea",
        price: 3.50,
        imagePath: "assets/imageeight.jpg",
        description: "Budget • Cold brewed with citrus & mint",
        category: "Drinks",
      ),
      FoodItem(
        id: "d2",
        name: "Fresh Mango Smoothie",
        price: 6.50,
        imagePath: "assets/imagefive.jpg",
        description: "Classic • 100% natural tropical fruit blend",
        category: "Drinks",
      ),
      FoodItem(
        id: "d3",
        name: "Artisanal Boba Milk Tea",
        price: 9.50,
        imagePath: "assets/imagenine.jpg",
        description: "Premium • Brown sugar pearls & oat milk blend",
        category: "Drinks",
      ),
    ],
  ),
  CategoryData(
    id: "desserts",
    title: "Desserts",
    imagePath: "assets/imagenine.jpg",
    description: "Decadent cakes, pastries, and artisanal ice creams",
    items: [
      FoodItem(
        id: "s1",
        name: "Glazed Cinnamon Roll",
        price: 4.50,
        imagePath: "assets/imagenine.jpg",
        description: "Budget • Warm, soft-baked cinnamon glaze",
        category: "Desserts",
      ),
      FoodItem(
        id: "s2",
        name: "Double Chocolate Brownie",
        price: 7.50,
        imagePath: "assets/imagefourteen.jpg",
        description: "Classic • Fudge chocolate topped with vanilla cream",
        category: "Desserts",
      ),
      FoodItem(
        id: "s3",
        name: "Berry Cheesecake Slice",
        price: 11.50,
        imagePath: "assets/imageeleven.jpg",
        description: "Premium • New York style with wild berry coulis",
        category: "Desserts",
      ),
    ],
  ),
];