# Testing Persistent Login - Step by Step Guide

## 🧪 Test Scenario: Verify Persistent Login Works

### ✅ **Test 1: First Time Login**

**Steps:**
1. **Open the app** (fresh install or after clearing data)
2. **Expected Console Output:**
   ```
   flutter: ❌ No saved token found, user needs to login
   flutter: ❌ User not authenticated, navigating to login
   ```
3. **Expected Behavior:** App shows phone authentication screen ✅

---

### ✅ **Test 2: Login and Save Token**

**Steps:**
1. **Enter phone number** (e.g., +919876543210)
2. **Click "Send OTP"**
3. **Expected Console Output:**
   ```
   flutter: 📱 Sending OTP to +919876543210
   flutter: ✅ OTP sent successfully
   ```
4. **Enter the OTP** shown on screen (e.g., 123456)
5. **Click "Verify OTP"**
6. **Expected Console Output:**
   ```
   flutter: 🔍 OTP Screen - Auth State Changed: AuthLoading
   flutter: 🔍 OTP Screen - Auth State Changed: AuthAuthenticated
   flutter: ✅ OTP Verified! Token: eyJhbGciOiJIUzI1NiIs...
   flutter: ✅ Token saved to storage, user authenticated
   flutter: ✅ Token saved to storage, navigating to home
   ```
7. **Expected Behavior:** 
   - App navigates to home dashboard
   - You can see restaurants, categories, offers ✅

---

### ✅ **Test 3: Persistent Login (THE MAIN TEST!)**

**Steps:**
1. **Close the app completely** (swipe away from recent apps)
2. **Reopen the app**
3. **Expected Console Output:**
   ```
   flutter: 🔍 SplashScreen - Checking authentication...
   flutter: ✅ Found saved token, user is authenticated
   flutter: 🔍 SplashScreen - Auth State: AuthAuthenticated
   flutter: ✅ User authenticated, navigating to home
   ```
4. **Expected Behavior:**
   - App shows splash screen briefly
   - **Automatically navigates to home dashboard WITHOUT login** ✅
   - **No OTP screen shown** ✅
   - User stays logged in! 🎉

---

### ✅ **Test 4: Logout and Clear Token**

**Steps:**
1. **Navigate to profile/settings**
2. **Click "Logout"**
3. **Expected Console Output:**
   ```
   flutter: 🔍 Logging out user...
   flutter: ✅ User logged out, storage cleared
   ```
4. **Expected Behavior:** App navigates to login screen ✅

---

### ✅ **Test 5: After Logout - No Token**

**Steps:**
1. **Close the app**
2. **Reopen the app**
3. **Expected Console Output:**
   ```
   flutter: ❌ No saved token found, user needs to login
   flutter: ❌ User not authenticated, navigating to login
   ```
4. **Expected Behavior:** App shows login screen (token was cleared) ✅

---

## 🐛 Troubleshooting

### Issue: "❌ No saved token found" after login

**Possible Causes:**
1. OTP verification failed
2. Token not being saved properly
3. App crashed during save

**Solution:**
- Check console for "✅ Token saved to storage" message
- If missing, check AuthBloc._onVerifyOtp is calling saveAuthData
- Verify SharedPreferences is working

---

### Issue: App still shows login after restart (token was saved)

**Possible Causes:**
1. CheckAuthEvent not being triggered
2. Storage read failing
3. Token being cleared unexpectedly

**Solution:**
- Check console for "✅ Found saved token" message
- Verify main.dart has: `AuthBloc()..add(CheckAuthEvent())`
- Check SplashScreen has BlocListener

---

### Issue: App crashes on startup

**Possible Causes:**
1. SharedPreferences initialization issue
2. Null token handling

**Solution:**
- Check StorageService.getAccessToken() handles null properly
- Verify AuthBloc._onCheckAuth has try-catch

---

## 📊 Expected Console Flow

### First Time User (No Token):
```
App Start
  ↓
flutter: ❌ No saved token found, user needs to login
flutter: ❌ User not authenticated, navigating to login
  ↓
[User logs in]
  ↓
flutter: ✅ Token saved to storage, user authenticated
flutter: ✅ Token saved to storage, navigating to home
```

### Returning User (Has Token):
```
App Start
  ↓
flutter: ✅ Found saved token, user is authenticated
flutter: ✅ User authenticated, navigating to home
  ↓
[Goes directly to home - NO LOGIN! 🎉]
```

---

## ✅ Success Criteria

Your persistent login is working correctly if:

1. ✅ First time users see login screen
2. ✅ After successful login, token is saved (check console)
3. ✅ After closing and reopening app, user goes directly to home
4. ✅ After logout, token is cleared
5. ✅ After logout and restart, user sees login screen again

---

## 🔍 Debug Commands

### Check if token is saved:
```dart
// Add this temporarily in your code to debug
final storage = StorageService();
final token = await storage.getAccessToken();
print('🔍 Stored token: $token');
```

### Clear all saved data (for testing):
```dart
// Add this to test logout flow
final storage = StorageService();
await storage.clearAll();
print('🗑️ All storage cleared');
```

---

## 📝 Notes

- The message "❌ No saved token found" is **EXPECTED** on first launch
- It means the system is working correctly and checking for tokens
- After login, you should see "✅ Token saved to storage"
- On next app start, you should see "✅ Found saved token"

**Your persistent login is working if users don't have to login again after closing the app!** 🎉
