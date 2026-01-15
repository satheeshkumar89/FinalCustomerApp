class CartModel {
  final int id;
  final int restaurantId;
  final String restaurantName;
  final List<CartItemDetail> items;
  final double itemTotal;
  final double deliveryFee;
  final double taxAmount;
  final double totalAmount;

  CartModel({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    required this.items,
    required this.itemTotal,
    required this.deliveryFee,
    required this.taxAmount,
    required this.totalAmount,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      id: json['id'] ?? 0,
      restaurantId: json['restaurant_id'] ?? 0,
      restaurantName: json['restaurant_name'] ?? '',
      items: (json['items'] as List?)
              ?.map((e) => CartItemDetail.fromJson(e))
              .toList() ??
          [],
      itemTotal: _parseDouble(json['item_total']),
      deliveryFee: _parseDouble(json['delivery_fee']),
      taxAmount: _parseDouble(json['tax_amount']),
      totalAmount: _parseDouble(json['total_amount']),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

class CartItemDetail {
  final int id;
  final int menuItemId;
  final String name;
  final double price;
  final int quantity;
  final bool isVeg;

  CartItemDetail({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.isVeg,
  });

  factory CartItemDetail.fromJson(Map<String, dynamic> json) {
    final menuItem = json['menu_item'] as Map<String, dynamic>? ?? {};

    return CartItemDetail(
      id: json['id'] ?? 0,
      menuItemId: menuItem['id'] ?? 0,
      name: menuItem['name'] ?? json['name'] ?? '',
      price: CartModel._parseDouble(json['price']),
      quantity: json['quantity'] ?? 0,
      isVeg: menuItem['is_vegetarian'] ?? json['is_veg'] ?? true,
    );
  }
}
