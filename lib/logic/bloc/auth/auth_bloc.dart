import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/notification_repository.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/push_notification_service.dart';
import '../../../core/services/socket_service.dart';

import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  final NotificationRepository _notificationRepository;
  final StorageService _storageService;

  AuthBloc({
    AuthRepository? authRepository,
    NotificationRepository? notificationRepository,
    StorageService? storageService,
  })  : _authRepository = authRepository ?? AuthRepository(),
        _notificationRepository =
            notificationRepository ?? NotificationRepository(),
        _storageService = storageService ?? StorageService(),
        super(AuthInitial()) {
    on<CheckAuthEvent>(_onCheckAuth);
    on<SendOtpEvent>(_onSendOtp);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<LogoutEvent>(_onLogout);
    on<UpdateProfileEvent>(_onUpdateProfile);
  }

  /// Check if user is already authenticated (on app start)
  Future<void> _onCheckAuth(
    CheckAuthEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final token = await _storageService.getAccessToken();
      if (token != null && token.isNotEmpty) {
        print('✅ Found saved token, fetching profile...');

        final response = await _authRepository.getProfile(token);
        if (response.success && response.data != null) {
          print('✅ Profile fetched, user is authenticated');

          // Save/Update customer ID in storage
          await _storageService.saveAuthData(
            accessToken: token,
            customerId: response.data!.id,
          );

          emit(AuthAuthenticated(token, response.data!));

          // Initialize SocketService
          SocketService().initialize();

          // Register FCM token if authenticated
          _registerNotificationToken(token);
        } else {
          print('❌ Failed to fetch profile, clearing saved data');
          await _storageService.clearAuthData();
          emit(AuthInitial());
        }
      } else {
        print('❌ No saved token found, user needs to login');
        emit(AuthInitial());
      }
    } catch (e) {
      print('❌ Error checking auth: $e');
      emit(AuthInitial());
    }
  }

  Future<void> _onSendOtp(
    SendOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      // Use Backend API to send OTP
      final response = await _authRepository.sendOtp(event.phoneNumber);

      if (response.success) {
        // For backend flow, we don't have a firebase verificationId, so we pass an empty string
        // or we could update the state to make it nullable.
        // For now, passing empty string to satisfy the current state definition.
        emit(AuthOtpSent(response.message,
            verificationId: '', data: response.data as Map<String, dynamic>?));
      } else {
        emit(AuthError(response.message));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onVerifyOtp(
    VerifyOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      // Use Backend API to verify OTP
      final response =
          await _authRepository.verifyOtp(event.phoneNumber, event.otpCode);

      if (response.success && response.data != null) {
        final token = response.data!.accessToken;

        // Save token to persistent storage
        await _storageService.saveAuthData(
          accessToken: token,
          phoneNumber: event.phoneNumber,
          customerId: response.data!.customer.id,
        );

        print('✅ Token saved to storage, user authenticated');
        emit(AuthAuthenticated(token, response.data!.customer));

        // Initialize SocketService
        SocketService().initialize();

        // Register FCM token
        _registerNotificationToken(token);
      } else {
        emit(AuthError(response.message));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onLogout(
    LogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final response = await _authRepository.logout(event.token);

      // Clear stored auth data regardless of API response
      await _storageService.clearAuthData();

      // Disconnect SocketService
      SocketService().disconnect();

      if (response.success) {
        print('✅ User logged out, storage cleared');
        emit(AuthLoggedOut());
      } else {
        // Still log out locally even if API call fails
        print('⚠️ Logout API failed but cleared local storage');
        emit(AuthLoggedOut());
      }
    } catch (e) {
      // Clear storage even on error
      await _storageService.clearAuthData();
      print('⚠️ Logout error but cleared local storage: $e');
      emit(AuthLoggedOut());
    }
  }

  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is AuthAuthenticated) {
      // Use temporary store for token since loading state might clear previous state
      final token = currentState.accessToken;
      emit(AuthLoading());
      try {
        final response = await _authRepository.updateProfile(
          token: token,
          fullName: event.fullName,
          email: event.email,
        );

        if (response.success && response.data != null) {
          emit(AuthAuthenticated(token, response.data!));
          // Re-register token just in case
          _registerNotificationToken(token);
        } else {
          emit(AuthError(response.message));
        }
      } catch (e) {
        emit(AuthError(e.toString()));
      }
    }
  }

  Future<void> _registerNotificationToken(String token) async {
    try {
      String? fcmToken = await PushNotificationService.getToken();
      if (fcmToken != null) {
        print('🔔 Registering FCM Token: $fcmToken');
        final response = await _notificationRepository
            .registerDeviceToken(fcmToken, authToken: token);
        if (response.success) {
          print('✅ FCM Token registered successfully');
        } else {
          print('❌ FCM Token registration failed: ${response.message}');
        }
      }
    } catch (e) {
      print('❌ Error registering FCM token: $e');
    }
  }
}
