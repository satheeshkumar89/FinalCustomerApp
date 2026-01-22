class OrderHistoryModel {
  final int id;
  final String orderNumber;
  final String status;
  final double totalAmount;
  final String createdAt;
  final List<OrderHistoryItem> items;
  final OrderHistoryRestaurant restaurant;

  OrderHistoryModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.totalAmount,
    required this.createdAt,
    required this.items,
    required this.restaurant,
  });

  factory OrderHistoryModel.fromJson(Map<String, dynamic> json) {
    return OrderHistoryModel(
      id: json['id'] ?? json['order_id'] ?? 0,
      orderNumber: json['order_number'] ?? '',
      status: json['status'] ?? '',
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0.0,
      createdAt: json['created_at'] ?? '',
      items: json['items'] is List
          ? (json['items'] as List)
              .map((e) => OrderHistoryItem.fromJson(e))
              .toList()
          : [],
      restaurant: OrderHistoryRestaurant.fromJson(json['restaurant'] ?? {}),
    );
  }
}

class OrderHistoryItem {
  final int id;
  final int menuItemId;
  final int quantity;
  final double price;

  OrderHistoryItem({
    required this.id,
    required this.menuItemId,
    required this.quantity,
    required this.price,
  });

  factory OrderHistoryItem.fromJson(Map<String, dynamic> json) {
    return OrderHistoryItem(
      id: json['id'] ?? 0,
      menuItemId: json['menu_item_id'] ?? 0,
      quantity: json['quantity'] ?? 0,
      price: double.tryParse(json['price'].toString()) ?? 0.0,
    );
  }
}

class OrderHistoryRestaurant {
  final int id;
  final String restaurantName;
  final String? restaurantType;
  final String? address;

  OrderHistoryRestaurant({
    required this.id,
    required this.restaurantName,
    this.restaurantType,
    this.address,
  });

  factory OrderHistoryRestaurant.fromJson(Map<String, dynamic> json) {
    return OrderHistoryRestaurant(
      id: json['id'] ?? 0,
      restaurantName: json['restaurant_name'] ?? 'Unknown Restaurant',
      restaurantType: json['restaurant_type'],
      address: json['address'],
    );
  }
}
