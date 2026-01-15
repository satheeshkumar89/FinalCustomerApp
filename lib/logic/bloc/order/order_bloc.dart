import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_exception.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../core/services/push_notification_service.dart';
import '../../../core/services/socket_service.dart';
import '../../../core/services/storage_service.dart';

import 'order_event.dart';
import 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository _orderRepository;
  StreamSubscription? _notificationSubscription;
  StreamSubscription? _socketSubscription;

  OrderBloc({OrderRepository? orderRepository})
      : _orderRepository = orderRepository ?? OrderRepository(),
        super(OrderInitial()) {
    on<PlaceOrderEvent>(_onPlaceOrder);
    on<TrackOrderEvent>(_onTrackOrder);
    on<LoadOrderHistoryEvent>(_onLoadOrderHistory);
    on<RepeatOrderEvent>(_onRepeatOrder);
    on<LoadOrderDetailsEvent>(_onLoadOrderDetails);
    on<NotificationOrderUpdateEvent>(_onNotificationOrderUpdate);
    on<SocketOrderUpdateEvent>(_onSocketOrderUpdate);

    // Listen to FCM notifications
    _notificationSubscription =
        PushNotificationService.onMessage.listen((message) {
      final type = message.data['type'] ?? message.data['notification_type'];
      print("🔔 Received FCM message of type: $type");

      // Handle all order-related or refresh-related notifications
      if (type == 'order_update' ||
          type == 'admin_order_refresh' ||
          type == 'refresh' ||
          message.data.containsKey('order_id')) {
        add(NotificationOrderUpdateEvent(message.data));
      }
    });

    // Listen to Socket updates
    _socketSubscription = SocketService().orderUpdates.listen((data) {
      add(SocketOrderUpdateEvent(data));
    });
  }

  @override
  Future<void> close() {
    _notificationSubscription?.cancel();
    _socketSubscription?.cancel();
    return super.close();
  }

  Future<void> _onSocketOrderUpdate(
    SocketOrderUpdateEvent event,
    Emitter<OrderState> emit,
  ) async {
    print("🔌 Socket Order Update: ${event.data}");

    // Standardize order ID extraction
    final orderData = event.data['order'];
    final dynamic rawOrderId =
        orderData != null ? orderData['id'] : event.data['order_id'];

    if (rawOrderId != null) {
      final int? orderId = int.tryParse(rawOrderId.toString());
      if (orderId != null) {
        await _handleOrderUpdate(orderId);
      }
    }
  }

  Future<void> _onNotificationOrderUpdate(
    NotificationOrderUpdateEvent event,
    Emitter<OrderState> emit,
  ) async {
    print("🔔 Processing FCM Order Event: ${event.data}");

    // 1. Try to get order ID from various common keys
    final dynamic rawOrderId =
        event.data['order_id'] ?? event.data['id'] ?? event.data['orderId'];

    final type = event.data['type'] ?? event.data['notification_type'];
    final bool isForceRefresh =
        type == 'admin_order_refresh' || event.data['refresh'] == 'true';

    if (rawOrderId != null) {
      final int? orderId = int.tryParse(rawOrderId.toString());
      if (orderId != null) {
        await _handleOrderUpdate(orderId);
      } else if (isForceRefresh) {
        await _handleOrderUpdate(null);
      }
    } else if (isForceRefresh) {
      await _handleOrderUpdate(null);
    }
  }

  Future<void> _handleOrderUpdate(int? orderId) async {
    final String contextMsg =
        orderId != null ? "Order #$orderId" : "Global Refresh";
    print("🔄 Refreshing screens for $contextMsg");

    final token = await StorageService().getAccessToken();

    // 1. Refresh Tracking screen
    if (state is OrderTrackingState) {
      final currentState = state as OrderTrackingState;
      // Refresh if it's the same order OR if it's a global refresh
      if (orderId == null || currentState.trackData.orderId == orderId) {
        final targetId = orderId ?? currentState.trackData.orderId;
        print("📍 Refreshing Order Tracking Screen for #$targetId");
        add(TrackOrderEvent(targetId, token: token));
      }
    }

    // 2. Refresh Details screen
    if (state is OrderDetailsLoaded) {
      final currentState = state as OrderDetailsLoaded;
      if (orderId == null || currentState.orderDetails.id == orderId) {
        final targetId = orderId ?? currentState.orderDetails.id;
        print("📝 Refreshing Order Details Screen for #$targetId");
        add(LoadOrderDetailsEvent(targetId, token: token));
      }
    }

    // 3. Refresh History screen
    if (state is OrderHistoryLoaded) {
      print("📜 Refreshing Order History Screen");
      add(LoadOrderHistoryEvent(token: token));
    }
  }

  Future<void> _onPlaceOrder(
    PlaceOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());
    try {
      final response =
          await _orderRepository.placeOrder(event.request, token: event.token);
      if (response.success && response.data != null) {
        emit(OrderPlaced(response.data!));
      } else {
        emit(OrderError(response.message));
      }
    } catch (e) {
      if (e is ApiException) {
        emit(OrderError(e.message));
      } else {
        emit(OrderError(e.toString()));
      }
    }
  }

  Future<void> _onTrackOrder(
    TrackOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    // Don't emit loading if it's a socket update (silent refresh)
    // We can check if state is already OrderTrackingState
    if (state is! OrderTrackingState) {
      emit(OrderLoading());
    }

    try {
      final response =
          await _orderRepository.trackOrder(event.orderId, token: event.token);
      if (response.success && response.data != null) {
        emit(OrderTrackingState(response.data!));
      } else {
        emit(OrderError(response.message));
      }
    } catch (e) {
      if (e is ApiException) {
        emit(OrderError(e.message));
      } else {
        emit(OrderError(e.toString()));
      }
    }
  }

  Future<void> _onLoadOrderHistory(
    LoadOrderHistoryEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());
    try {
      final response =
          await _orderRepository.getOrderHistory(token: event.token);
      if (response.success && response.data != null) {
        emit(OrderHistoryLoaded(response.data!));
      } else {
        emit(OrderError(response.message));
      }
    } catch (e) {
      if (e is ApiException) {
        emit(OrderError(e.message));
      } else {
        emit(OrderError(e.toString()));
      }
    }
  }

  Future<void> _onRepeatOrder(
    RepeatOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());
    try {
      final response =
          await _orderRepository.repeatOrder(event.orderId, token: event.token);
      if (response.success && response.data != null) {
        emit(OrderRepeated(response.data!));
      } else {
        emit(OrderError(response.message));
      }
    } catch (e) {
      if (e is ApiException) {
        emit(OrderError(e.message));
      } else {
        emit(OrderError(e.toString()));
      }
    }
  }

  Future<void> _onLoadOrderDetails(
    LoadOrderDetailsEvent event,
    Emitter<OrderState> emit,
  ) async {
    if (state is! OrderDetailsLoaded) {
      emit(OrderLoading());
    }

    try {
      final response = await _orderRepository.getOrderDetails(event.orderId,
          token: event.token);
      if (response.success && response.data != null) {
        emit(OrderDetailsLoaded(response.data!));
      } else {
        emit(OrderError(response.message));
      }
    } catch (e) {
      if (e is ApiException) {
        emit(OrderError(e.message));
      } else {
        emit(OrderError(e.toString()));
      }
    }
  }
}
