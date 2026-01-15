class OrderDetailsModel {
  final int id;
  final String orderNumber;
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;
  final String status;
  final double totalAmount;
  final double deliveryFee;
  final double taxAmount;
  final double discountAmount;
  final String paymentMethod;
  final String paymentStatus;
  final String? specialInstructions;
  final String? estimatedDeliveryTime;
  final String createdAt;
  final List<OrderItemModel> items;
  final OrderRestaurantModel restaurant;

  OrderDetailsModel({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.customerPhone,
    required this.deliveryAddress,
    required this.status,
    required this.totalAmount,
    required this.deliveryFee,
    required this.taxAmount,
    required this.discountAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    this.specialInstructions,
    this.estimatedDeliveryTime,
    required this.createdAt,
    required this.items,
    required this.restaurant,
  });

  factory OrderDetailsModel.fromJson(Map<String, dynamic> json) {
    return OrderDetailsModel(
      id: json['id'] ?? 0,
      orderNumber: json['order_number'] ?? '',
      customerName: json['customer_name'] ?? '',
      customerPhone: json['customer_phone'] ?? '',
      deliveryAddress: json['delivery_address'] ?? '',
      status: json['status'] ?? '',
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0.0,
      deliveryFee: double.tryParse(json['delivery_fee'].toString()) ?? 0.0,
      taxAmount: double.tryParse(json['tax_amount'].toString()) ?? 0.0,
      discountAmount:
          double.tryParse(json['discount_amount'].toString()) ?? 0.0,
      paymentMethod: json['payment_method'] ?? '',
      paymentStatus: json['payment_status'] ?? '',
      specialInstructions: json['special_instructions'],
      estimatedDeliveryTime: json['estimated_delivery_time'],
      createdAt: json['created_at'] ?? '',
      items: (json['items'] as List?)
              ?.map((e) => OrderItemModel.fromJson(e))
              .toList() ??
          [],
      restaurant: OrderRestaurantModel.fromJson(json['restaurant'] ?? {}),
    );
  }
}

class OrderItemModel {
  final int id;
  final int menuItemId;
  final int quantity;
  final double price;
  final String? specialInstructions;
  final MenuItemModel menuItem;

  OrderItemModel({
    required this.id,
    required this.menuItemId,
    required this.quantity,
    required this.price,
    this.specialInstructions,
    required this.menuItem,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] ?? 0,
      menuItemId: json['menu_item_id'] ?? 0,
      quantity: json['quantity'] ?? 0,
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      specialInstructions: json['special_instructions'],
      menuItem: MenuItemModel.fromJson(json['menu_item'] ?? {}),
    );
  }
}

class MenuItemModel {
  final int id;
  final String name;
  final String description;
  final double price;
  final double discountPrice;
  final String? imageUrl;
  final bool isVegetarian;

  MenuItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.discountPrice,
    this.imageUrl,
    required this.isVegetarian,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      discountPrice: double.tryParse(json['discount_price'].toString()) ?? 0.0,
      imageUrl: json['image_url'],
      isVegetarian: json['is_vegetarian'] ?? true,
    );
  }
}

class OrderRestaurantModel {
  final int id;
  final String restaurantName;
  final String restaurantType;
  final String? description;
  final bool isActive;
  final bool isOpen;

  OrderRestaurantModel({
    required this.id,
    required this.restaurantName,
    required this.restaurantType,
    this.description,
    required this.isActive,
    required this.isOpen,
  });

  factory OrderRestaurantModel.fromJson(Map<String, dynamic> json) {
    return OrderRestaurantModel(
      id: json['id'] ?? 0,
      restaurantName: json['restaurant_name'] ?? '',
      restaurantType: json['restaurant_type'] ?? '',
      description: json['description'],
      isActive: json['is_active'] ?? false,
      isOpen: json['is_open'] ?? false,
    );
  }
}
