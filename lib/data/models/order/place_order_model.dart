class PlaceOrderRequestModel {
  final int restaurantId;
  final int addressId;
  final String paymentMethod;
  final List<Map<String, dynamic>> items;

  PlaceOrderRequestModel({
    required this.restaurantId,
    required this.addressId,
    required this.paymentMethod,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      'restaurant_id': restaurantId,
      'address_id': addressId,
      'payment_method': paymentMethod,
      'items': items,
    };
  }
}

class PlaceOrderResponseModel {
  final int orderId;
  final String orderNumber;

  PlaceOrderResponseModel({
    required this.orderId,
    required this.orderNumber,
  });

  factory PlaceOrderResponseModel.fromJson(Map<String, dynamic> json) {
    return PlaceOrderResponseModel(
      orderId: json['order_id'],
      orderNumber: json['order_number'],
    );
  }
}
