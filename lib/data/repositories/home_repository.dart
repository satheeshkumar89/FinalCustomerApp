import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../../core/constants/api_constants.dart';
import '../models/home/home_response_model.dart';

class HomeRepository {
  final ApiClient _apiClient;

  HomeRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient(baseUrl: ApiConstants.baseUrl);

  Future<ApiResponse<HomeResponseModel>> getHomeData({String? token}) async {
    if (token != null) {
      _apiClient.setAuthToken(token);
    }
    return await _apiClient.get<HomeResponseModel>(
      ApiConstants.home,
      fromJson: (json) => HomeResponseModel.fromJson(json),
    );
  }
}
