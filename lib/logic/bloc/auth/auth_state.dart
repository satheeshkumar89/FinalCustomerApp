import 'package:flutter/foundation.dart';
import '../../../data/models/customer/customer_model.dart';

@immutable
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthOtpSent extends AuthState {
  final String message;
  final String verificationId;
  final Map<String, dynamic>? data;
  AuthOtpSent(this.message, {required this.verificationId, this.data});
}

class AuthAuthenticated extends AuthState {
  final String accessToken;
  final CustomerModel customer;
  AuthAuthenticated(this.accessToken, this.customer);
}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

class AuthLoggedOut extends AuthState {}
