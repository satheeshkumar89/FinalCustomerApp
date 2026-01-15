import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../../core/constants/api_constants.dart';
import '../models/customer/customer_model.dart';

class ProfileRepository {
  final ApiClient _apiClient;

  ProfileRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient(baseUrl: ApiConstants.baseUrl);

  Future<ApiResponse<CustomerModel>> getProfile(String token) async {
    return await _apiClient.get<CustomerModel>(
      ApiConstants.profile,
      headers: {'Authorization': 'Bearer $token'},
      fromJson: (json) => CustomerModel.fromJson(json),
    );
  }

  Future<ApiResponse<CustomerModel>> updateProfile({
    required String token,
    String? fullName,
    String? email,
    String? profilePhoto,
  }) async {
    final body = <String, dynamic>{};
    if (fullName != null) body['full_name'] = fullName;
    if (email != null) body['email'] = email;
    if (profilePhoto != null) body['profile_photo'] = profilePhoto;

    return await _apiClient.put<CustomerModel>(
      ApiConstants.profile,
      headers: {'Authorization': 'Bearer $token'},
      body: body,
      fromJson: (json) => CustomerModel.fromJson(json),
    );
  }
}
