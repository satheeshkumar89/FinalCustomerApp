import 'package:flutter/foundation.dart';

@immutable
abstract class AuthEvent {}

class CheckAuthEvent extends AuthEvent {}

class SendOtpEvent extends AuthEvent {
  final String phoneNumber;

  SendOtpEvent(this.phoneNumber);
}

class VerifyOtpEvent extends AuthEvent {
  final String verificationId;
  final String otpCode;
  final String phoneNumber;

  VerifyOtpEvent({
    required this.verificationId,
    required this.otpCode,
    required this.phoneNumber,
  });
}

class LogoutEvent extends AuthEvent {
  final String token;

  LogoutEvent(this.token);
}

class UpdateProfileEvent extends AuthEvent {
  final String fullName;
  final String email;

  UpdateProfileEvent({
    required this.fullName,
    required this.email,
  });
}
