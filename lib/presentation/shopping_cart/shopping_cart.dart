import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/address_selection_widget.dart';
import './widgets/bill_breakdown_widget.dart';
import './widgets/cart_item_card_widget.dart';
import './widgets/empty_cart_widget.dart';
import './widgets/payment_method_widget.dart';
import './widgets/promo_code_widget.dart';

import '../../logic/bloc/cart/cart_bloc.dart';
import '../../logic/bloc/cart/cart_event.dart';
import '../../logic/bloc/cart/cart_state.dart';
import '../../logic/bloc/auth/auth_bloc.dart';
import '../../logic/bloc/auth/auth_state.dart';
import '../../data/models/cart/cart_model.dart';
import '../../logic/bloc/order/order_bloc.dart';
import '../../logic/bloc/order/order_event.dart';
import '../../logic/bloc/order/order_state.dart';
import '../../data/models/order/place_order_model.dart';
import '../../logic/bloc/address/address_bloc.dart';
import '../../logic/bloc/address/address_event.dart';
import '../../logic/bloc/address/address_state.dart';

class ShoppingCart extends StatefulWidget {
  const ShoppingCart({super.key});

  @override
  State<ShoppingCart> createState() => _ShoppingCartState();
}

class _ShoppingCartState extends State<ShoppingCart> {
  // Mock restaurant info for now, as CartModel doesn't have all details
  final Map<String, dynamic> restaurantInfo = {
    "id": 1,
    "name": "Spice Garden Restaurant", // Will be updated from CartModel
    "image": "https://images.unsplash.com/photo-1552342294-b6cac11f3cec",
    "semanticLabel":
        "Modern restaurant interior with wooden tables and warm lighting",
    "deliveryTime": "30-35 mins",
    "minimumOrder": 200.0,
    "rating": 4.5
  };

  String? appliedPromoCode;
  double promoDiscount = 0.0;
  bool isLoadingPromo = false;

  Map<String, dynamic> selectedAddress = {};

  // final Map<String, dynamic> selectedPaymentMethod = {
  //   "type": "UPI",
  //   "details": "Google Pay",
  //   "icon": "account_balance_wallet"
  // };

  final Map<String, dynamic> selectedPaymentMethod = {
    "type": "COD",
    "details": "Pay on Delivery",
    "icon": "money"
  };

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  void _loadCart() {
    final authState = context.read<AuthBloc>().state;
    String? token;
    if (authState is AuthAuthenticated) {
      token = authState.accessToken;
    }
    context.read<CartBloc>().add(LoadCartEvent(token: token));
    context.read<AddressBloc>().add(LoadAddressesEvent(token: token));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: CustomAppBar(
        variant: CustomAppBarVariant.standard,
        title: 'Cart',
        automaticallyImplyLeading: true,
      ),
      bottomNavigationBar: const CustomBottomBar(currentIndex: 1),
      body: MultiBlocListener(
        listeners: [
          BlocListener<CartBloc, CartState>(
            listener: (context, state) {
              if (state is CartError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              }
            },
          ),
          BlocListener<OrderBloc, OrderState>(
            listener: (context, state) {
              if (state is OrderLoading) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              } else if (state is OrderPlaced) {
                Navigator.pop(context); // Dismiss loading dialog
                _showPaymentSuccess(context, state.response.orderId);
              } else if (state is OrderError) {
                Navigator.pop(context); // Dismiss loading dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
          BlocListener<AddressBloc, AddressState>(
            listener: (context, state) {
              if (state is AddressLoaded) {
                if (state.addresses.isNotEmpty && selectedAddress.isEmpty) {
                  // Select the default address if available, otherwise the first one
                  final defaultAddress = state.addresses.firstWhere(
                    (addr) => addr.isDefault,
                    orElse: () => state.addresses.first,
                  );
                  setState(() {
                    selectedAddress = {
                      "id": defaultAddress.id,
                      "type": defaultAddress.addressType.isNotEmpty
                          ? defaultAddress.addressType
                          : "Home",
                      "address":
                          "${defaultAddress.addressLine1}, ${defaultAddress.addressLine2 ?? ''}, ${defaultAddress.city}, ${defaultAddress.state} ${defaultAddress.pincode}",
                      "landmark": defaultAddress.landmark ?? ""
                    };
                  });
                }
              } else if (state is AddressError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              }
            },
          ),
        ],
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            if (state is CartLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is CartLoaded) {
              final cart = state.cart;
              if (cart.items.isEmpty) {
                return const EmptyCartWidget();
              }

              // Update restaurant name from cart
              restaurantInfo["name"] = cart.restaurantName;

              return Column(
                children: [
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildRestaurantHeader(theme),
                              SizedBox(height: 2.h),
                            ],
                          ),
                        ),
                        SliverPadding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 2.h),
                                  child: CartItemCardWidget(
                                    item: cart.items[index],
                                    onQuantityChanged: (newQuantity) {
                                      _updateItemQuantity(
                                          cart.items[index].id, newQuantity);
                                    },
                                    onDelete: () {
                                      _deleteItem(cart.items[index].id);
                                    },
                                  ),
                                );
                              },
                              childCount: cart.items.length,
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildAddMoreItemsButton(theme),
                              SizedBox(height: 3.h),
                              BillBreakdownWidget(
                                itemTotal: cart.itemTotal,
                                deliveryCharges: cart.deliveryFee,
                                taxes: cart.taxAmount,
                                discount: promoDiscount,
                              ),
                              SizedBox(height: 2.h),
                              PromoCodeWidget(
                                appliedPromoCode: appliedPromoCode,
                                isLoading: isLoadingPromo,
                                onApplyPromo: _applyPromoCode,
                                onRemovePromo: _removePromoCode,
                                onViewOffers: _viewOffers,
                              ),
                              SizedBox(height: 2.h),
                              AddressSelectionWidget(
                                selectedAddress: selectedAddress,
                                onChangeAddress: () async {
                                  final result = await Navigator.pushNamed(
                                      context, '/address-management');
                                  if (result != null &&
                                      result is Map<String, dynamic>) {
                                    setState(() {
                                      selectedAddress = {
                                        "id": result["id"],
                                        "type": result["type"] ?? "Other",
                                        "address":
                                            "${result["fullAddressLine1"]}, ${result["fullAddressLine2"] ?? ''}, ${result["city"]}, ${result["state"]} ${result["pincode"]}",
                                        "landmark": result["landmark"]
                                      };
                                    });
                                  }
                                },
                              ),
                              SizedBox(height: 2.h),
                              PaymentMethodWidget(
                                selectedPaymentMethod: selectedPaymentMethod,
                                onChangePaymentMethod:
                                    _showPaymentMethodSelector,
                              ),
                              SizedBox(height: 10.h),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildBottomPaymentButton(theme, cart),
                ],
              );
            }

            if (state is CartInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            return const EmptyCartWidget();
          },
        ),
      ),
    );
  }

  Widget _buildRestaurantHeader(ThemeData theme) {
    return Container(
      margin: EdgeInsets.all(4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CustomImageWidget(
              imageUrl: restaurantInfo["image"],
              width: 15.w,
              height: 15.w,
              fit: BoxFit.cover,
              semanticLabel: restaurantInfo["semanticLabel"],
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  restaurantInfo["name"],
                  style: theme.textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 0.5.h),
                Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'access_time',
                      size: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      restaurantInfo["deliveryTime"],
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    CustomIconWidget(
                      iconName: 'star',
                      size: 14,
                      color: Colors.amber,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      restaurantInfo["rating"].toString(),
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddMoreItemsButton(ThemeData theme) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: OutlinedButton(
        onPressed: () {
          Navigator.pushNamed(context, '/restaurant-details');
        },
        style: OutlinedButton.styleFrom(
          minimumSize: Size(double.infinity, 6.h),
          side: BorderSide(
            color: theme.colorScheme.primary,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'add',
              size: 20,
              color: theme.colorScheme.primary,
            ),
            SizedBox(width: 2.w),
            Text(
              'Add More Items',
              style: theme.textTheme.labelLarge!.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomPaymentButton(ThemeData theme, CartModel cart) {
    final total = cart.totalAmount - promoDiscount;
    final minimumOrder = restaurantInfo["minimumOrder"] as double;
    final isValidOrder = total >= minimumOrder;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.08),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              isValidOrder
                  ? Container()
                  : Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                      margin: EdgeInsets.only(bottom: 2.h),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'info_outline',
                            size: 16,
                            color: theme.colorScheme.error,
                          ),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: Text(
                              'Minimum order value is ₹${minimumOrder.toStringAsFixed(0)}',
                              style: theme.textTheme.bodySmall!.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
              ElevatedButton(
                onPressed: isValidOrder
                    ? () {
                        _placeOrder(cart);
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 7.h),
                  backgroundColor: isValidOrder
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.3),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Proceed to Pay',
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: isValidOrder
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '₹${total.toStringAsFixed(2)}',
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: isValidOrder
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _placeOrder(CartModel cart) {
    if (selectedAddress['id'] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a delivery address')),
      );
      return;
    }

    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final items = cart.items
          .map((item) => {
                "menu_item_id": item.menuItemId,
                "quantity": item.quantity,
              })
          .toList();

      final request = PlaceOrderRequestModel(
        restaurantId: cart.restaurantId,
        addressId: selectedAddress['id'],
        paymentMethod: selectedPaymentMethod["type"] ?? "COD",
        items: items,
      );

      context.read<OrderBloc>().add(PlaceOrderEvent(
            request,
            token: authState.accessToken,
          ));
    }
  }

  void _updateItemQuantity(int itemId, int newQuantity) {
    final authState = context.read<AuthBloc>().state;
    String? token;
    if (authState is AuthAuthenticated) {
      token = authState.accessToken;
    }

    if (newQuantity > 0) {
      context.read<CartBloc>().add(UpdateCartItemEvent(
            itemId,
            newQuantity,
            token: token,
          ));
    } else {
      _deleteItem(itemId);
    }
  }

  void _deleteItem(int itemId) {
    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: Text(
            'Remove Item',
            style: theme.textTheme.titleLarge,
          ),
          content: Text(
            'Are you sure you want to remove this item from cart?',
            style: theme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: theme.textTheme.labelLarge!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final authState = context.read<AuthBloc>().state;
                String? token;
                if (authState is AuthAuthenticated) {
                  token = authState.accessToken;
                }
                context.read<CartBloc>().add(RemoveCartItemEvent(
                      itemId,
                      token: token,
                    ));
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
              ),
              child: Text(
                'Remove',
                style: theme.textTheme.labelLarge!.copyWith(
                  color: theme.colorScheme.onError,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _viewOffers() async {
    final result = await Navigator.pushNamed(
      context,
      '/offers-discounts-screen',
      arguments: {'isSelectionMode': true},
    );

    if (result != null && result is String) {
      _applyPromoCode(result);
    }
  }

  Future<void> _applyPromoCode(String code) async {
    setState(() {
      isLoadingPromo = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      isLoadingPromo = false;

      // Mock promo code validation
      if (code.toUpperCase() == 'SAVE20') {
        appliedPromoCode = code;
        // promoDiscount = _calculateItemTotal() * 0.20; // Need to access cart total
        // For now, let's assume 20% of totalAmount from CartModel if available, but we don't have access to CartModel here easily without state.
        // I will fix this by passing cart to _applyPromoCode or accessing it from Bloc state if possible.
        // Since I'm inside State, I can't easily access the current CartLoaded state unless I store it or read it.
        // However, promo code logic should ideally be in Bloc/Backend.
        // For now, I will just set a fixed discount or try to read state.
        final state = context.read<CartBloc>().state;
        if (state is CartLoaded) {
          promoDiscount = state.cart.itemTotal * 0.20;
          _showPromoSuccessMessage('20% discount applied successfully!');
        } else {
          _showPromoErrorMessage('Cart not loaded.');
        }
      } else if (code.toUpperCase() == 'FLAT50') {
        appliedPromoCode = code;
        promoDiscount = 50.0;
        _showPromoSuccessMessage('₹50 discount applied successfully!');
      } else {
        _showPromoErrorMessage('Invalid promo code. Please try again.');
      }
    });
  }

  void _removePromoCode() {
    setState(() {
      appliedPromoCode = null;
      promoDiscount = 0.0;
    });
  }

  void _showPromoSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showPromoErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showPaymentMethodSelector() async {
    final result = await Navigator.pushNamed(
      context,
      '/payment-gateway',
      arguments: {'isSelectionMode': true},
    );

    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        selectedPaymentMethod["type"] = result["type"];
        selectedPaymentMethod["details"] = result["details"];
        selectedPaymentMethod["icon"] = result["icon"];
      });
    }
  }

  void _showPaymentSuccess(BuildContext context, dynamic orderId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: EdgeInsets.all(5.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 40.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Order Placed Successfully!',
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 1.h),
                Text(
                  'Your order #$orderId has been placed and is being processed.',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 3.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // Close dialog
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/order-tracking',
                        (route) => false,
                        arguments: {'orderId': orderId},
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Track Order'),
                  ),
                ),
                SizedBox(height: 1.h),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/home-dashboard',
                      (route) => false,
                    );
                  },
                  child: const Text('Back to Home'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
