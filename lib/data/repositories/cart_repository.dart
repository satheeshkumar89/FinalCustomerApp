import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../../core/constants/api_constants.dart';
import '../models/cart/cart_model.dart';
import '../models/cart/cart_item_model.dart';

class CartRepository {
  final ApiClient _apiClient;

  CartRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient(baseUrl: ApiConstants.baseUrl);

  Future<ApiResponse<CartModel>> addToCart(CartItemModel cartItem,
      {String? token}) async {
    if (token != null) {
      _apiClient.setAuthToken(token);
    }
    return await _apiClient.post<CartModel>(
      ApiConstants.addToCart,
      body: cartItem.toJson(),
      fromJson: (json) => CartModel.fromJson(json),
    );
  }

  Future<ApiResponse<CartModel>> getCart({String? token}) async {
    if (token != null) {
      _apiClient.setAuthToken(token);
    }
    return await _apiClient.get<CartModel>(
      ApiConstants.cart,
      fromJson: (json) => CartModel.fromJson(json),
    );
  }

  Future<ApiResponse<CartModel>> updateCartItem(int itemId, int quantity,
      {String? token}) async {
    if (token != null) {
      _apiClient.setAuthToken(token);
    }
    return await _apiClient.put<CartModel>(
      '${ApiConstants.cartItems}/$itemId',
      body: {'quantity': quantity},
      fromJson: (json) => CartModel.fromJson(json),
    );
  }

  Future<ApiResponse<CartModel>> removeCartItem(int itemId,
      {String? token}) async {
    if (token != null) {
      _apiClient.setAuthToken(token);
    }
    return await _apiClient.delete<CartModel>(
      '${ApiConstants.cartItems}/$itemId',
      fromJson: (json) => CartModel.fromJson(json),
    );
  }
}
