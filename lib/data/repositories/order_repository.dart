import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../../core/constants/api_constants.dart';
import '../models/order/place_order_model.dart';
import '../models/order/order_track_model.dart';
import '../models/cart/cart_model.dart';
import '../models/order/order_details_model.dart';

import '../models/order/order_history_model.dart';

class OrderRepository {
  final ApiClient _apiClient;

  OrderRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient(baseUrl: ApiConstants.baseUrl);

  Future<ApiResponse<PlaceOrderResponseModel>> placeOrder(
      PlaceOrderRequestModel request,
      {String? token}) async {
    if (token != null) {
      _apiClient.setAuthToken(token);
    }
    return await _apiClient.post<PlaceOrderResponseModel>(
      ApiConstants.placeOrder,
      body: request.toJson(),
      fromJson: (json) => PlaceOrderResponseModel.fromJson(json),
    );
  }

  Future<ApiResponse<OrderTrackResponseModel>> trackOrder(int orderId,
      {String? token}) async {
    if (token != null) {
      _apiClient.setAuthToken(token);
    }
    return await _apiClient.get<OrderTrackResponseModel>(
      '${ApiConstants.placeOrder}/$orderId/track',
      fromJson: (json) => OrderTrackResponseModel.fromJson(json),
    );
  }

  Future<ApiResponse<List<OrderHistoryModel>>> getOrderHistory(
      {String? token}) async {
    if (token != null) {
      _apiClient.setAuthToken(token);
    }
    return await _apiClient.get<List<OrderHistoryModel>>(
      ApiConstants.placeOrder,
      fromJson: (json) {
        if (json is List) {
          return json.map((e) => OrderHistoryModel.fromJson(e)).toList();
        } else if (json is Map<String, dynamic> && json.containsKey('orders')) {
          return (json['orders'] as List)
              .map((e) => OrderHistoryModel.fromJson(e))
              .toList();
        }
        return [];
      },
    );
  }

  Future<ApiResponse<CartModel>> repeatOrder(int orderId,
      {String? token}) async {
    if (token != null) {
      _apiClient.setAuthToken(token);
    }
    return await _apiClient.post<CartModel>(
      '${ApiConstants.placeOrder}/$orderId/repeat',
      fromJson: (json) => CartModel.fromJson(json),
    );
  }

  Future<ApiResponse<OrderDetailsModel>> getOrderDetails(int orderId,
      {String? token}) async {
    if (token != null) {
      _apiClient.setAuthToken(token);
    }
    return await _apiClient.get<OrderDetailsModel>(
      '${ApiConstants.placeOrder}/$orderId',
      fromJson: (json) => OrderDetailsModel.fromJson(json),
    );
  }
}
