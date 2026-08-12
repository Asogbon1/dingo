import 'food_item.dart';

class CartItem {
  final FoodItem foodItem;
  int quantity;
  String? specialInstructions;

  CartItem({
    required this.foodItem,
    this.quantity = 1,
    this.specialInstructions,
  });

  /// Computed total price for this item
  double get totalPrice => foodItem.price * quantity;

  /// Creates a copy of [CartItem] with updated fields
  CartItem copyWith({
    FoodItem? foodItem,
    int? quantity,
    String? specialInstructions,
  }) {
    return CartItem(
      foodItem: foodItem ?? this.foodItem,
      quantity: quantity ?? this.quantity,
      specialInstructions: specialInstructions ?? this.specialInstructions,
    );
  }

  /// Converts [CartItem] to a JSON Map
  Map<String, dynamic> toJson() {
    return {
      'foodItem': foodItem.toJson(),
      'quantity': quantity,
      'specialInstructions': specialInstructions,
    };
  }

  /// Creates a [CartItem] instance from a JSON Map
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      foodItem: FoodItem.fromJson(json['foodItem'] as Map<String, dynamic>),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      specialInstructions: json['specialInstructions'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CartItem &&
        other.foodItem.id == foodItem.id &&
        other.quantity == quantity &&
        other.specialInstructions == specialInstructions;
  }

  @override
  int get hashCode =>
      foodItem.id.hashCode ^ quantity.hashCode ^ specialInstructions.hashCode;

  get id => null;
}