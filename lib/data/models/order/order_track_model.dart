import '../../../core/enums/order_status.dart';

class OrderTrackResponseModel {
  final int orderId;
  final String status;
  final String statusTitle;
  final String statusDescription;
  final int progressPercentage;
  final String estimatedArrivalTime;
  final List<TimelineItem> timeline;
  final DeliveryPartner? deliveryPartner;
  final List<OrderItem> items;

  OrderTrackResponseModel({
    required this.orderId,
    required this.status,
    required this.statusTitle,
    required this.statusDescription,
    required this.progressPercentage,
    required this.estimatedArrivalTime,
    required this.timeline,
    this.deliveryPartner,
    required this.items,
  });

  factory OrderTrackResponseModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status'] ?? '';
    final orderStatus = OrderStatusHelper.fromString(rawStatus);

    return OrderTrackResponseModel(
      orderId: json['order_id'] ?? json['id'] ?? 0,
      status: rawStatus,
      statusTitle:
          json['status_title'] ?? OrderStatusHelper.getStatusTitle(orderStatus),
      statusDescription: json['status_description'] ??
          OrderStatusHelper.getStatusDescription(orderStatus),
      progressPercentage: json['progress_percentage'] ??
          OrderStatusHelper.getProgressPercentage(orderStatus),
      estimatedArrivalTime: json['estimated_arrival_time'] ?? '',
      timeline: (json['timeline'] as List?)
              ?.map((e) => TimelineItem.fromJson(e))
              .toList() ??
          [],
      deliveryPartner: json['delivery_partner'] != null
          ? DeliveryPartner.fromJson(json['delivery_partner'])
          : null,
      items: (json['items'] as List?)
              ?.map((e) => OrderItem.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class TimelineItem {
  final String title;
  final String subtitle;
  final String time;
  final bool isCompleted;
  final bool isCurrent;

  TimelineItem({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.isCompleted,
    this.isCurrent = false,
  });

  factory TimelineItem.fromJson(Map<String, dynamic> json) {
    return TimelineItem(
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      time: json['time'] ?? '',
      isCompleted: json['is_completed'] ?? false,
      isCurrent: json['is_current'] ?? false,
    );
  }
}

class DeliveryPartner {
  final String name;
  final String phone;
  final double rating;

  DeliveryPartner({
    required this.name,
    required this.phone,
    required this.rating,
  });

  factory DeliveryPartner.fromJson(Map<String, dynamic> json) {
    return DeliveryPartner(
      name: json['name'],
      phone: json['phone'],
      rating: (json['rating'] as num).toDouble(),
    );
  }
}

class OrderItem {
  final String name;
  final int quantity;
  final double price;

  OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      name: json['name'],
      quantity: json['quantity'],
      price: (json['price'] as num).toDouble(),
    );
  }
}
