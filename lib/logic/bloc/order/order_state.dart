import 'package:flutter/foundation.dart';
import '../../../data/models/order/place_order_model.dart';
import '../../../data/models/order/order_track_model.dart';
import '../../../data/models/order/order_history_model.dart';

import '../../../data/models/cart/cart_model.dart';

import '../../../data/models/order/order_details_model.dart';

@immutable
abstract class OrderState {}

class OrderInitial extends OrderState {}

class OrderLoading extends OrderState {}

class OrderPlaced extends OrderState {
  final PlaceOrderResponseModel response;
  OrderPlaced(this.response);
}

class OrderTrackingState extends OrderState {
  final OrderTrackResponseModel trackData;
  OrderTrackingState(this.trackData);
}

class OrderHistoryLoaded extends OrderState {
  final List<OrderHistoryModel> orders;
  OrderHistoryLoaded(this.orders);
}

class OrderDetailsLoaded extends OrderState {
  final OrderDetailsModel orderDetails;
  OrderDetailsLoaded(this.orderDetails);
}

class OrderRepeated extends OrderState {
  final CartModel cart;
  OrderRepeated(this.cart);
}

class OrderError extends OrderState {
  final String message;
  OrderError(this.message);
}
