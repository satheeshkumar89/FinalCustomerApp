import 'package:firebase_auth/firebase_auth.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../../core/constants/api_constants.dart';
import '../models/auth/auth_response_model.dart';
import '../models/customer/customer_model.dart';

class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient(baseUrl: ApiConstants.baseUrl);

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  Future<void> verifyPhoneNumber(
    String phoneNumber,
    Function(String) onCodeSent,
    Function(String) onError,
  ) async {
    await _firebaseAuth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        // Auto-verification (Android only)
        await _firebaseAuth.signInWithCredential(credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        print("❌ Firebase Auth Error: ${e.code} - ${e.message}");
        print("❌ Full Error: $e");
        onError(e.message ?? "Verification failed");
      },
      codeSent: (String verificationId, int? resendToken) {
        onCodeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  Future<ApiResponse<AuthResponseModel>> verifyFirebaseOtp(
      String verificationId, String smsCode) async {
    try {
      // 1. Firebase Verify
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      UserCredential userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      String? idToken = await userCredential.user?.getIdToken();

      if (idToken == null) {
        throw Exception("Failed to get ID Token");
      }

      // 2. Backend Verify
      return await _apiClient.post<AuthResponseModel>(
        ApiConstants.firebaseVerify,
        body: {
          'id_token': idToken,
        },
        fromJson: (json) => AuthResponseModel.fromJson(json),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<ApiResponse<void>> sendOtp(String phoneNumber) async {
    return await _apiClient.post<void>(
      ApiConstants.sendOtp,
      body: {
        'phone_number': phoneNumber,
      },
    );
  }

  Future<ApiResponse<AuthResponseModel>> verifyOtp(
      String phoneNumber, String otpCode) async {
    return await _apiClient.post<AuthResponseModel>(
      ApiConstants.verifyOtp,
      body: {
        'phone_number': phoneNumber,
        'otp_code': otpCode,
      },
      fromJson: (json) => AuthResponseModel.fromJson(json),
    );
  }

  Future<ApiResponse<void>> logout(String token) async {
    return await _apiClient.post<void>(
      ApiConstants.logout,
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  Future<ApiResponse<CustomerModel>> getProfile(String token) async {
    return await _apiClient.get<CustomerModel>(
      ApiConstants.profile,
      headers: {'Authorization': 'Bearer $token'},
      fromJson: (json) => CustomerModel.fromJson(json),
    );
  }

  Future<ApiResponse<CustomerModel>> updateProfile({
    required String token,
    required String fullName,
    required String email,
  }) async {
    return await _apiClient.put<CustomerModel>(
      ApiConstants.updateProfile,
      headers: {'Authorization': 'Bearer $token'},
      body: {
        'full_name': fullName,
        'email': email,
      },
      fromJson: (json) => CustomerModel.fromJson(json),
    );
  }
}
