import 'package:flutter/foundation.dart';
import '../../../data/models/order/place_order_model.dart';

@immutable
abstract class OrderEvent {}

class PlaceOrderEvent extends OrderEvent {
  final PlaceOrderRequestModel request;
  final String? token;

  PlaceOrderEvent(this.request, {this.token});
}

class TrackOrderEvent extends OrderEvent {
  final int orderId;
  final String? token;

  TrackOrderEvent(this.orderId, {this.token});
}

class LoadOrderHistoryEvent extends OrderEvent {
  final String? token;

  LoadOrderHistoryEvent({this.token});
}

class RepeatOrderEvent extends OrderEvent {
  final int orderId;
  final String? token;

  RepeatOrderEvent(this.orderId, {this.token});
}

class LoadOrderDetailsEvent extends OrderEvent {
  final int orderId;
  final String? token;

  LoadOrderDetailsEvent(this.orderId, {this.token});
}

class NotificationOrderUpdateEvent extends OrderEvent {
  final Map<String, dynamic> data;

  NotificationOrderUpdateEvent(this.data);
}

class SocketOrderUpdateEvent extends OrderEvent {
  final Map<String, dynamic> data;

  SocketOrderUpdateEvent(this.data);
}
