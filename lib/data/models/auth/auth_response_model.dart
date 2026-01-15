import '../customer/customer_model.dart';

class AuthResponseModel {
  final String accessToken;
  final String tokenType;
  final CustomerModel customer;

  AuthResponseModel({
    required this.accessToken,
    required this.tokenType,
    required this.customer,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      accessToken: json['access_token'] ?? '',
      tokenType: json['token_type'] ?? '',
      customer: CustomerModel.fromJson(json['customer'] ?? {}),
    );
  }
}
