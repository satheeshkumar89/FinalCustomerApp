import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import './widgets/card_payment_form.dart';
import './widgets/cod_section.dart';
import './widgets/net_banking_section.dart';
import './widgets/order_summary_card.dart';
import './widgets/payment_method_card.dart';
import './widgets/upi_payment_section.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/bloc/order/order_bloc.dart';
import '../../../logic/bloc/order/order_event.dart';
import '../../../logic/bloc/order/order_state.dart';
import '../../../data/models/order/place_order_model.dart';
import '../../../logic/bloc/auth/auth_bloc.dart';
import '../../../logic/bloc/auth/auth_state.dart';

// ... (existing imports)

// ... inside _processPayment ...

/// Payment Gateway Screen - Secure checkout with multiple payment options
class PaymentGateway extends StatefulWidget {
  const PaymentGateway({super.key});

  @override
  State<PaymentGateway> createState() => _PaymentGatewayState();
}

class _PaymentGatewayState extends State<PaymentGateway> {
  String _selectedPaymentMethod = '';
  String? _selectedUpiApp;
  String? _selectedBank;
  // String? _exactChangeAmount;
  bool _isProcessing = false;
  final _cardFormKey = GlobalKey<FormState>();

  Map<String, dynamic> _routeArgs = {};
  bool _isSelectionMode = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is Map<String, dynamic>) {
      _routeArgs = args;
      _isSelectionMode = args['isSelectionMode'] ?? false;
    }
  }

  // Mock order data - fallback if no args
  Map<String, dynamic> get _orderData => {
        'restaurantName':
            _routeArgs['restaurantName'] ?? 'Spice Garden Restaurant',
        'itemCount': (_routeArgs['items'] as List?)?.length ?? 3,
        'subtotal': _routeArgs['subtotal'] ?? 450.0,
        'deliveryCharge': _routeArgs['deliveryCharge'] ?? 40.0,
        'taxes': _routeArgs['taxes'] ?? 45.0,
        'discount': _routeArgs['discount'] ?? 50.0,
      };

  double get _totalAmount {
    return (_orderData['subtotal'] as double) +
        (_orderData['deliveryCharge'] as double) +
        (_orderData['taxes'] as double) -
        (_orderData['discount'] as double);
  }

  String get _formattedTotal => '₹${_totalAmount.toStringAsFixed(2)}';

  void _selectPaymentMethod(String method) {
    setState(() {
      _selectedPaymentMethod = method;
      // Reset sub-selections when changing payment method
      if (method != 'upi') _selectedUpiApp = null;
      if (method != 'netbanking') _selectedBank = null;
    });
  }

  void _selectUpiApp(String appId) {
    setState(() => _selectedUpiApp = appId);
    _processPayment();
  }

  void _selectBank(String bankCode) {
    setState(() => _selectedBank = bankCode);
    _processPayment();
  }

  Future<void> _processPayment() async {
    if (_selectedPaymentMethod.isEmpty) {
      Fluttertoast.showToast(
        msg: 'Please select a payment method',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }

    // Validate card details if card payment is selected
    if (_selectedPaymentMethod == 'card') {
      if (_cardFormKey.currentState == null ||
          !_cardFormKey.currentState!.validate()) {
        Fluttertoast.showToast(
          msg: 'Please fill in all card details correctly',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        return;
      }
    }

    // Dispatch PlaceOrderEvent
    final restaurantId = _routeArgs['restaurantId'] ?? 1;
    final addressId = _routeArgs['addressId'] ?? 5;
    final items = (_routeArgs['items'] as List<Map<String, dynamic>>?) ?? [];

    final request = PlaceOrderRequestModel(
      restaurantId: restaurantId,
      addressId: addressId,
      paymentMethod: _selectedPaymentMethod.toUpperCase(),
      items: items,
    );

    final authState = context.read<AuthBloc>().state;
    String? token;
    if (authState is AuthAuthenticated) {
      token = authState.accessToken;
    }

    context.read<OrderBloc>().add(PlaceOrderEvent(request, token: token));
  }

  void _showPaymentSuccess(int orderId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _PaymentSuccessDialog(
        amount: _formattedTotal,
        onContinue: () {
          Navigator.pop(context); // Close dialog
          Navigator.pushReplacementNamed(
            context,
            '/order-tracking',
            arguments: {'orderId': orderId},
          );
        },
        onHome: () {
          Navigator.pop(context); // Close dialog
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/home-dashboard',
            (route) => false,
          );
        },
      ),
    );
  }

  void _showPaymentError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: 8),
            const Text('Payment Failed'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  void _confirmSelection() {
    if (_selectedPaymentMethod.isEmpty) {
      Fluttertoast.showToast(
        msg: 'Please select a payment method',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }

    String details = '';
    String icon = '';

    switch (_selectedPaymentMethod) {
      case 'upi':
        details = _selectedUpiApp != null
            ? 'UPI ($_selectedUpiApp)'
            : 'Google Pay, PhonePe, Paytm & more';
        icon = 'qr_code_2';
        break;
      case 'card':
        details = 'Visa, Mastercard, RuPay & more';
        icon = 'credit_card';
        break;
      case 'netbanking':
        details = _selectedBank != null
            ? 'Net Banking ($_selectedBank)'
            : 'All major Indian banks supported';
        icon = 'account_balance';
        break;
      case 'cod':
        details = 'Pay on Delivery';
        icon = 'payments';
        break;
    }

    Navigator.pop(context, {
      "type": _selectedPaymentMethod.toUpperCase(),
      "details": details,
      "icon": icon,
    });
  }

  // ... (existing code)

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocConsumer<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderPlaced) {
          _showPaymentSuccess(state.response.orderId);
        } else if (state is OrderError) {
          _showPaymentError(state.message);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: CustomAppBar(
            variant: CustomAppBarVariant.standard,
            title: 'Payment',
            actions: [
              IconButton(
                icon: CustomIconWidget(
                  iconName: 'security',
                  color: AppTheme.getSuccessColor(
                      theme.brightness == Brightness.light),
                  size: 24,
                ),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Secure Payment'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your payment is protected by:',
                            style: theme.textTheme.bodyMedium!.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildSecurityFeature(
                            context,
                            'SSL Encryption',
                            'All data is encrypted end-to-end',
                          ),
                          _buildSecurityFeature(
                            context,
                            'PCI DSS Compliant',
                            'Industry-standard security protocols',
                          ),
                          _buildSecurityFeature(
                            context,
                            'Secure Payment Gateway',
                            'Powered by trusted payment partners',
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Got it'),
                        ),
                      ],
                    ),
                  );
                },
                tooltip: 'Security Information',
              ),
            ],
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order Summary
                    if (!_isSelectionMode)
                      OrderSummaryCard(
                        restaurantName: _orderData['restaurantName'] as String,
                        itemCount: _orderData['itemCount'] as int,
                        totalAmount: _formattedTotal,
                      ),
                    if (!_isSelectionMode) const SizedBox(height: 8),

                    // Payment Methods Section
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Select Payment Method',
                        style: theme.textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    // UPI Payment
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: PaymentMethodCard(
                        title: 'UPI',
                        subtitle: 'PhonePe, Google Pay, Paytm & more',
                        iconName: 'qr_code_2',
                        isSelected: _selectedPaymentMethod == 'upi',
                        isRecommended: true,
                        onTap: () => _selectPaymentMethod('upi'),
                      ),
                    ),
                    if (_selectedPaymentMethod == 'upi') ...[
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: UpiPaymentSection(
                          onUpiAppSelected: _selectUpiApp,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),

                    // Card Payment
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: PaymentMethodCard(
                        title: 'Credit/Debit Card',
                        subtitle: 'Visa, Mastercard, RuPay & more',
                        iconName: 'credit_card',
                        isSelected: _selectedPaymentMethod == 'card',
                        onTap: () => _selectPaymentMethod('card'),
                      ),
                    ),
                    if (_selectedPaymentMethod == 'card') ...[
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: CardPaymentForm(
                          key: _cardFormKey,
                          onCardDetailsSubmitted: (details) {
                            // Card details will be validated in _processPayment
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),

                    // Net Banking
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: PaymentMethodCard(
                        title: 'Net Banking',
                        subtitle: 'All major Indian banks supported',
                        iconName: 'account_balance',
                        isSelected: _selectedPaymentMethod == 'netbanking',
                        onTap: () => _selectPaymentMethod('netbanking'),
                      ),
                    ),
                    if (_selectedPaymentMethod == 'netbanking') ...[
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: NetBankingSection(
                          onBankSelected: _selectBank,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),

                    // Cash on Delivery
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: PaymentMethodCard(
                        title: 'Cash on Delivery',
                        subtitle: 'Pay when your order arrives',
                        iconName: 'payments',
                        isSelected: _selectedPaymentMethod == 'cod',
                        onTap: () => _selectPaymentMethod('cod'),
                      ),
                    ),
                    if (_selectedPaymentMethod == 'cod') ...[
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: CodSection(
                          deliveryCharge:
                              '₹${(_orderData['deliveryCharge'] as double).toStringAsFixed(2)}',
                          onExactChangeUpdated: (amount) {
                            // setState(() => _exactChangeAmount = amount);
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                  ],
                ),
              ),

              // Bottom Pay Button
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.shadow.withValues(alpha: 0.1),
                        offset: const Offset(0, -2),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: ElevatedButton(
                      onPressed: (state is OrderLoading || _isProcessing)
                          ? null
                          : (_isSelectionMode
                              ? _confirmSelection
                              : _processPayment),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 56),
                      ),
                      child: (state is OrderLoading || _isProcessing)
                          ? SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  colorScheme.onPrimary,
                                ),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _isSelectionMode
                                      ? 'Confirm Selection'
                                      : 'Pay $_formattedTotal',
                                  style: theme.textTheme.titleMedium!.copyWith(
                                    color: colorScheme.onPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (!_isSelectionMode) ...[
                                  const SizedBox(width: 8),
                                  CustomIconWidget(
                                    iconName: 'arrow_forward',
                                    color: colorScheme.onPrimary,
                                    size: 20,
                                  ),
                                ],
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSecurityFeature(
      BuildContext context, String title, String description) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color:
                  AppTheme.getSuccessColor(theme.brightness == Brightness.light)
                      .withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: CustomIconWidget(
              iconName: 'check_circle',
              color: AppTheme.getSuccessColor(
                  theme.brightness == Brightness.light),
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  description,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Payment Success Dialog
class _PaymentSuccessDialog extends StatelessWidget {
  final String amount;
  final VoidCallback onContinue;
  final VoidCallback onHome;

  const _PaymentSuccessDialog({
    required this.amount,
    required this.onContinue,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.getSuccessColor(
                        theme.brightness == Brightness.light)
                    .withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: CustomIconWidget(
                iconName: 'check_circle',
                color: AppTheme.getSuccessColor(
                    theme.brightness == Brightness.light),
                size: 64,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Payment Successful!',
              style: theme.textTheme.headlineSmall!.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Your payment of $amount has been processed successfully',
              style: theme.textTheme.bodyMedium!.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onContinue,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text('Track Your Order'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onHome,
              style: TextButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}
