class ApiConstants {
  static const String baseUrl = 'https://dharaifooddelivery.in';
  static const String socketUrl = 'https://dharaifooddelivery.in:443';

  // Auth Endpoints
  static const String sendOtp = '/customer/auth/send-otp';
  static const String verifyOtp = '/customer/auth/verify-otp';
  static const String firebaseVerify = '/customer/auth/firebase-verify';
  static const String logout = '/customer/auth/logout';
  static const String profile = '/customer/profile';
  static const String updateProfile = '/customer/profile';

  // Home Endpoints
  static const String home = '/customer/home';

  // Address Endpoints
  static const String addAddress = '/customer/addresses';

  // Cart Endpoints
  static const String cart = '/customer/cart';
  static const String addToCart = '/customer/cart/add';
  static const String cartItems = '/customer/cart/items';

  // Order Endpoints
  static const String placeOrder = '/customer/orders';

  // Restaurant Endpoints
  static const String restaurantDetails = '/customer/restaurants';

  // Config
  static const String googleMapsApiKey =
      'AIzaSyAXgzMFX14soBva1FP4tXfr02Pwje9lChU';

  // Notifications
  static const String getNotifications = '/notifications/customer';
  static const String registerToken = '/notifications/customer/device-token';
}
