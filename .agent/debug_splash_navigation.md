# Debug Guide - App Not Opening Login Screen

## 🐛 Issue
App shows "❌ No saved token found, user needs to login" but login screen doesn't open.

## 🔍 Expected Console Output

When app starts with no saved token, you should see:

```
1. flutter: 🔄 SplashScreen - Starting initialization...
2. flutter: ❌ No saved token found, user needs to login
3. flutter: ✅ SplashScreen - Initialization complete
4. flutter: 🔍 SplashScreen - Checking auth state: AuthInitial
5. flutter: 🔍 SplashScreen - Auth State: AuthInitial
6. flutter: ❌ User not authenticated, navigating to login
```

## 📊 What Each Log Means

| Log Message | What It Means | What Should Happen Next |
|-------------|---------------|-------------------------|
| `🔄 Starting initialization...` | Splash screen started loading | Wait 2 seconds |
| `❌ No saved token found` | AuthBloc checked storage, no token | AuthBloc emits AuthInitial |
| `✅ Initialization complete` | Splash finished loading | Check auth state |
| `🔍 Checking auth state: AuthInitial` | Reading current auth state | Should navigate |
| `❌ User not authenticated, navigating to login` | Navigation triggered | Login screen opens |

## 🔧 Fixes Applied

### Fix 1: Navigation After Initialization
**Problem:** BlocListener was waiting for initialization, but auth check completed first.

**Solution:** After initialization completes, explicitly check auth state and navigate.

```dart
// After initialization
final authState = context.read<AuthBloc>().state;
if (authState is AuthAuthenticated || authState is AuthInitial) {
  _navigateToNextScreen(authState);
}
```

### Fix 2: Added Debug Logging
Added comprehensive logging to track the flow:
- Initialization start/complete
- Auth state checks
- Navigation triggers

## 🧪 How to Test

### Step 1: Clear App Data
```bash
# On Android
flutter run --clear-cache

# Or manually uninstall and reinstall
```

### Step 2: Run App and Watch Console
You should see this sequence:
```
flutter: 🔄 SplashScreen - Starting initialization...
flutter: ❌ No saved token found, user needs to login
flutter: ✅ SplashScreen - Initialization complete
flutter: 🔍 SplashScreen - Checking auth state: AuthInitial
flutter: 🔍 SplashScreen - Auth State: AuthInitial
flutter: ❌ User not authenticated, navigating to login
```

### Step 3: Verify Login Screen Opens
- After 2-3 seconds, login screen should appear
- You should see phone number input field

## ⚠️ Troubleshooting

### Issue: Still stuck on splash screen

**Check Console For:**
```
flutter: ⚠️ SplashScreen - Unexpected auth state: AuthLoading
```

**Solution:** AuthBloc might still be in loading state. Add delay:
```dart
await Future.delayed(const Duration(milliseconds: 500));
```

---

### Issue: Console shows "Checking auth state: AuthLoading"

**Problem:** Auth check hasn't completed yet.

**Solution:** Wait for auth state to change from AuthLoading to AuthInitial/AuthAuthenticated.

---

### Issue: No navigation logs at all

**Check:**
1. Is `_isInitialized` becoming true?
2. Is `mounted` still true?
3. Is there an exception being caught?

**Add this debug code:**
```dart
print('🔍 _isInitialized: $_isInitialized');
print('🔍 mounted: $mounted');
print('🔍 _hasError: $_hasError');
```

---

### Issue: Navigation happens but screen is blank

**Check:**
1. Is route '/phone-authentication' defined in app_routes.dart?
2. Is PhoneAuthentication widget properly exported?

**Verify routes:**
```dart
// In app_routes.dart
static const String phoneAuthentication = '/phone-authentication';
static final routes = {
  phoneAuthentication: (context) => const PhoneAuthentication(),
};
```

## 🎯 Quick Fix Checklist

- [x] AuthBloc emits AuthInitial when no token found
- [x] SplashScreen waits for initialization to complete
- [x] SplashScreen checks auth state after initialization
- [x] SplashScreen navigates based on auth state
- [x] Debug logging added for tracking
- [x] Navigation happens only once (prevent duplicates)

## 📝 Current Flow

```
App Starts
    ↓
main.dart creates AuthBloc
    ↓
AuthBloc.add(CheckAuthEvent)
    ↓
AuthBloc emits AuthLoading
    ↓
AuthBloc checks storage (no token)
    ↓
AuthBloc emits AuthInitial
    ↓
SplashScreen starts initialization (2 sec)
    ↓
SplashScreen initialization completes
    ↓
SplashScreen reads AuthBloc.state (AuthInitial)
    ↓
SplashScreen calls _navigateToNextScreen(AuthInitial)
    ↓
Navigate to /phone-authentication
    ↓
Login screen opens ✅
```

## 🚀 Next Steps

1. **Run the app**
2. **Watch the console output**
3. **Compare with expected output above**
4. **If login screen doesn't open, share the console logs**

The debug logs will help identify exactly where the flow is breaking!
