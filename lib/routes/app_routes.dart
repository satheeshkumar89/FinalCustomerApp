import 'package:flutter/material.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/order_history/order_history.dart';
import '../presentation/home_dashboard/home_dashboard.dart';
import '../presentation/restaurant_details/restaurant_details.dart';
import '../presentation/phone_authentication/phone_authentication.dart';
import '../presentation/onboarding_flow/onboarding_flow.dart';
import '../presentation/menu_item_bottom_sheet/menu_item_bottom_sheet.dart';
import '../presentation/shopping_cart/shopping_cart.dart';
import '../presentation/otp_verification/otp_verification.dart';
import '../presentation/address_management/address_management.dart';
import '../presentation/user_registration/user_registration.dart';
import '../presentation/payment_gateway/payment_gateway.dart';
import '../presentation/order_tracking/order_tracking.dart';
import '../presentation/profile_dashboard/profile_dashboard.dart';
import '../presentation/filters_bottom_sheet/filters_bottom_sheet.dart';
import '../presentation/offers_discounts_screen/offers_discounts_screen.dart';
import '../presentation/search_flow_screen/search_flow_screen.dart';
import '../presentation/order_details/order_details_screen.dart';
import '../presentation/notifications/notification_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../logic/bloc/profile/profile_bloc.dart';
import '../logic/bloc/notification/notification_bloc.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String splash = '/splash-screen';
  static const String orderHistory = '/order-history';
  static const String homeDashboard = '/home-dashboard';
  static const String restaurantDetails = '/restaurant-details';
  static const String phoneAuthentication = '/phone-authentication';
  static const String onboardingFlow = '/onboarding-flow';
  static const String menuItemBottomSheet = '/menu-item-bottom-sheet';
  static const String shoppingCart = '/shopping-cart';
  static const String otpVerification = '/otp-verification';
  static const String addressManagement = '/address-management';
  static const String userRegistration = '/user-registration';
  static const String paymentGateway = '/payment-gateway';
  static const String orderTracking = '/order-tracking';
  static const String profileDashboard = '/profile-dashboard';
  static const String filtersBottomSheet = '/filters-bottom-sheet';
  static const String offersDiscountsScreen = '/offers-discounts-screen';
  static const String searchFlowScreen = '/search-flow-screen';
  static const String orderDetails = '/order-details';
  static const String notifications = '/notifications';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    splash: (context) => const SplashScreen(),
    orderHistory: (context) => const OrderHistory(),
    homeDashboard: (context) => const HomeDashboard(),
    restaurantDetails: (context) => const RestaurantDetails(),
    phoneAuthentication: (context) => const PhoneAuthentication(),
    onboardingFlow: (context) => const OnboardingFlow(),
    menuItemBottomSheet: (context) => const MenuItemBottomSheet(),
    shoppingCart: (context) => const ShoppingCart(),
    otpVerification: (context) => const OtpVerification(),
    addressManagement: (context) => const AddressManagement(),
    userRegistration: (context) => const UserRegistration(),
    paymentGateway: (context) => const PaymentGateway(),
    orderTracking: (context) => const OrderTracking(),
    profileDashboard: (context) => BlocProvider(
          create: (context) => ProfileBloc(),
          child: const ProfileDashboard(),
        ),
    filtersBottomSheet: (context) => const FiltersBottomSheet(),
    offersDiscountsScreen: (context) => const OffersDiscountsScreen(),
    searchFlowScreen: (context) => const SearchFlowScreen(),
    orderDetails: (context) => const OrderDetailsScreen(),
    notifications: (context) => BlocProvider(
          create: (context) => NotificationBloc(),
          child: const NotificationScreen(),
        ),
  };
}
