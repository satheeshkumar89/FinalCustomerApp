import 'dart:io';
import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../../core/constants/api_constants.dart';
import '../models/notification/notification_model.dart';

class NotificationRepository {
  final ApiClient _apiClient;

  NotificationRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient(baseUrl: ApiConstants.baseUrl);

  // Get notification history
  Future<List<NotificationModel>> getNotifications({String? token}) async {
    final response = await _apiClient.get<List<NotificationModel>>(
      ApiConstants.getNotifications,
      headers: token != null ? {'Authorization': 'Bearer $token'} : null,
      fromJson: (json) {
        if (json is List) {
          return json.map((n) => NotificationModel.fromJson(n)).toList();
        }
        return [];
      },
    );
    return response.data ?? [];
  }

  // Register Device Token to Backend
  Future<ApiResponse<void>> registerDeviceToken(String token,
      {String? authToken}) async {
    return await _apiClient.post<void>(
      ApiConstants.registerToken,
      headers:
          authToken != null ? {'Authorization': 'Bearer $authToken'} : null,
      body: {
        "token": token,
        "device_type": Platform.isIOS ? "ios" : "android",
      },
    );
  }

  // Mark as Read
  Future<ApiResponse<void>> markAsRead(int notificationId) async {
    return await _apiClient.put<void>(
      '/notifications/$notificationId/read',
    );
  }
}
