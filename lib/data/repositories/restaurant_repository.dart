import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../../core/constants/api_constants.dart';
import '../models/restaurant/restaurant_details_model.dart';

class RestaurantRepository {
  final ApiClient _apiClient;

  RestaurantRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient(baseUrl: ApiConstants.baseUrl);

  Future<ApiResponse<RestaurantDetailsModel>> getRestaurantDetails(int id,
      {String? token}) async {
    final headers = token != null ? {'Authorization': 'Bearer $token'} : null;
    return await _apiClient.get<RestaurantDetailsModel>(
      '${ApiConstants.restaurantDetails}/$id',
      headers: headers,
      fromJson: (json) => RestaurantDetailsModel.fromJson(json),
    );
  }
}
