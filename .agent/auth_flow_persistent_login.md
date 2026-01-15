# Authentication Flow - Persistent Login Implementation

## Problem Statement

**Before Fix:**
- User logs in → Token stored in memory (AuthBloc state)
- App closes → Token lost
- App reopens → User has to login again ❌

**After Fix:**
- User logs in → Token saved to SharedPreferences (persistent storage)
- App closes → Token remains saved
- App reopens → Token loaded from storage → User stays logged in ✅

---

## Implementation Overview

### Files Modified/Created

1. **Created:** `lib/core/services/storage_service.dart`
   - Service for managing persistent storage using SharedPreferences
   - Handles saving/loading access tokens, phone numbers, and customer IDs

2. **Modified:** `lib/logic/bloc/auth/auth_event.dart`
   - Added `CheckAuthEvent` to check stored authentication on app start

3. **Modified:** `lib/logic/bloc/auth/auth_bloc.dart`
   - Integrated `StorageService`
   - Added `_onCheckAuth` handler
   - Updated `_onVerifyOtp` to save tokens
   - Updated `_onLogout` to clear tokens

4. **Modified:** `lib/main.dart`
   - Triggers `CheckAuthEvent` when `AuthBloc` is created
   - Added import for `auth_event.dart`

5. **Modified:** `lib/presentation/splash_screen/splash_screen.dart`
   - Uses `BlocListener` to react to auth state changes
   - Navigates to home or login based on authentication status

---

## Detailed Flow

### 1. App Launch Flow

```
App Starts
    ↓
main.dart creates AuthBloc
    ↓
AuthBloc triggers CheckAuthEvent
    ↓
_onCheckAuth reads token from StorageService
    ↓
    ├─→ Token found → emit AuthAuthenticated(token)
    │       ↓
    │   SplashScreen navigates to /home-dashboard
    │
    └─→ No token → emit AuthInitial()
            ↓
        SplashScreen navigates to /phone-authentication
```

### 2. Login Flow

```
User enters phone number
    ↓
SendOtpEvent triggered
    ↓
API sends OTP
    ↓
User enters OTP
    ↓
VerifyOtpEvent triggered
    ↓
API verifies OTP and returns token
    ↓
AuthBloc saves token to StorageService
    ├─→ accessToken
    ├─→ phoneNumber
    └─→ customerId
    ↓
emit AuthAuthenticated(token)
    ↓
Navigate to /home-dashboard
```

### 3. Logout Flow

```
User clicks logout
    ↓
LogoutEvent triggered
    ↓
API logout call (optional)
    ↓
AuthBloc clears data from StorageService
    ↓
emit AuthLoggedOut()
    ↓
Navigate to /phone-authentication
```

---

## Code Changes

### StorageService (New File)

```dart
class StorageService {
  // Keys for SharedPreferences
  static const String _keyAccessToken = 'access_token';
  static const String _keyPhoneNumber = 'phone_number';
  static const String _keyCustomerId = 'customer_id';

  // Save authentication data
  Future<void> saveAuthData({
    required String accessToken,
    String? phoneNumber,
    int? customerId,
  }) async { ... }

  // Get saved access token
  Future<String?> getAccessToken() async { ... }

  // Check if user is logged in
  Future<bool> isLoggedIn() async { ... }

  // Clear all authentication data
  Future<void> clearAuthData() async { ... }
}
```

### AuthBloc Updates

**New Event:**
```dart
class CheckAuthEvent extends AuthEvent {}
```

**New Handler:**
```dart
Future<void> _onCheckAuth(
  CheckAuthEvent event,
  Emitter<AuthState> emit,
) async {
  emit(AuthLoading());
  final token = await _storageService.getAccessToken();
  if (token != null && token.isNotEmpty) {
    emit(AuthAuthenticated(token));
  } else {
    emit(AuthInitial());
  }
}
```

**Updated VerifyOtp Handler:**
```dart
Future<void> _onVerifyOtp(...) async {
  ...
  if (response.success && response.data != null) {
    final token = response.data!.accessToken;
    
    // Save token to persistent storage
    await _storageService.saveAuthData(
      accessToken: token,
      phoneNumber: event.phoneNumber,
      customerId: response.data!.customer.id,
    );
    
    emit(AuthAuthenticated(token));
  }
}
```

**Updated Logout Handler:**
```dart
Future<void> _onLogout(...) async {
  ...
  // Clear stored auth data regardless of API response
  await _storageService.clearAuthData();
  emit(AuthLoggedOut());
}
```

### Main.dart Update

```dart
BlocProvider<AuthBloc>(
  create: (context) => AuthBloc()..add(CheckAuthEvent()),
),
```

### SplashScreen Update

```dart
return BlocListener<AuthBloc, AuthState>(
  listener: (context, state) {
    if (_isInitialized && !_hasError) {
      if (state is AuthAuthenticated || state is AuthInitial) {
        _navigateToNextScreen(state);
      }
    }
  },
  child: Scaffold(...),
);
```

---

## State Transitions

### First Time User (No Saved Token)

```
AuthInitial (app start)
    ↓
AuthLoading (checking storage)
    ↓
AuthInitial (no token found)
    ↓
[User logs in]
    ↓
AuthLoading (verifying OTP)
    ↓
AuthAuthenticated (token saved)
```

### Returning User (Has Saved Token)

```
AuthInitial (app start)
    ↓
AuthLoading (checking storage)
    ↓
AuthAuthenticated (token found) ✅
```

### User Logs Out

```
AuthAuthenticated
    ↓
AuthLoading (logging out)
    ↓
AuthLoggedOut (storage cleared)
    ↓
Navigate to login
```

---

## Testing Checklist

### ✅ First Time Login
1. Open app → Should show login screen
2. Enter phone and OTP → Should login successfully
3. Close app completely
4. Reopen app → Should go directly to home (no login required) ✅

### ✅ Logout
1. Click logout → Should clear storage
2. Close app
3. Reopen app → Should show login screen

### ✅ Token Expiry (Future Enhancement)
1. Token expires on server
2. API returns 401
3. App should clear storage and redirect to login

---

## Security Considerations

### Current Implementation
- Tokens stored in SharedPreferences (plain text)
- Suitable for development and testing

### Production Recommendations
1. **Use Flutter Secure Storage**
   ```yaml
   dependencies:
     flutter_secure_storage: ^9.0.0
   ```
   - Encrypts data on device
   - Uses Keychain (iOS) and KeyStore (Android)

2. **Implement Token Refresh**
   - Use refresh tokens for long-term sessions
   - Access tokens expire quickly (15-30 min)
   - Refresh tokens last longer (7-30 days)

3. **Add Biometric Authentication**
   - Optional biometric unlock for returning users
   - Adds extra security layer

4. **Implement Certificate Pinning**
   - Prevents man-in-the-middle attacks
   - Validates server SSL certificates

---

## Future Enhancements

1. **Token Expiry Handling**
   ```dart
   class StorageService {
     Future<void> saveAuthData({
       required String accessToken,
       required DateTime expiresAt,
       ...
     }) async { ... }
     
     Future<bool> isTokenValid() async {
       final expiresAt = await getTokenExpiry();
       return DateTime.now().isBefore(expiresAt);
     }
   }
   ```

2. **Auto-Refresh Token**
   ```dart
   class AuthBloc {
     Future<void> _refreshTokenIfNeeded() async {
       if (!await _storageService.isTokenValid()) {
         // Call refresh token API
         // Save new token
       }
     }
   }
   ```

3. **Multiple Device Support**
   - Track device ID
   - Allow logout from all devices
   - Show active sessions

4. **Remember Me Option**
   - Let users choose to stay logged in
   - Clear token on app close if not selected

---

## Troubleshooting

### Issue: User still has to login after app restart
**Solution:** Check if `CheckAuthEvent` is being triggered in `main.dart`

### Issue: Token not being saved
**Solution:** Verify `_onVerifyOtp` is calling `saveAuthData`

### Issue: App crashes on startup
**Solution:** Ensure SharedPreferences is properly initialized

### Issue: Navigation not working
**Solution:** Check `BlocListener` in `SplashScreen` is properly set up

---

## Conclusion

✅ **Persistent login is now implemented**
✅ **Users stay logged in across app restarts**
✅ **Secure logout clears all stored data**
✅ **Proper state management with BLoC pattern**

The authentication flow now provides a seamless user experience while maintaining proper security practices.
