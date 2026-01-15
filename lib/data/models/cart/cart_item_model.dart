class CartItemModel {
  final int menuItemId;
  final int quantity;
  final int restaurantId;

  CartItemModel({
    required this.menuItemId,
    required this.quantity,
    required this.restaurantId,
  });

  Map<String, dynamic> toJson() {
    return {
      'menu_item_id': menuItemId,
      'quantity': quantity,
      'restaurant_id': restaurantId,
    };
  }
}
