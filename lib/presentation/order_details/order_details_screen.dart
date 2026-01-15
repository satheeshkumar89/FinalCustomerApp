import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/enums/order_status.dart';
import '../../widgets/custom_app_bar.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/bloc/order/order_bloc.dart';
import '../../logic/bloc/order/order_event.dart';
import '../../logic/bloc/order/order_state.dart';
import '../../logic/bloc/auth/auth_bloc.dart';
import '../../logic/bloc/auth/auth_state.dart';
import '../../data/models/order/order_details_model.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  Map<String, dynamic>? _orderData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrderDetails();
    });
  }

  void _loadOrderDetails() {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final orderId = args?['orderId'];

    if (orderId != null) {
      final authState = context.read<AuthBloc>().state;
      String? token;
      if (authState is AuthAuthenticated) {
        token = authState.accessToken;
      }
      // Ensure OrderBloc is provided in the route or parent
      context.read<OrderBloc>().add(
            LoadOrderDetailsEvent(int.parse(orderId.toString()), token: token),
          );
    } else {
      setState(() => _isLoading = false);
    }
  }

  Map<String, dynamic> _mapOrderDetailsToMap(OrderDetailsModel order) {
    final orderStatus = OrderStatusHelper.fromString(order.status);
    final displayStatus = OrderStatusHelper.getStatusTitle(orderStatus);

    return {
      'id': order.id,
      'orderNumber': order.orderNumber,
      'restaurantName': order.restaurant.restaurantName,
      'restaurantAddress': order.restaurant.description ??
          'Address not available', // Placeholder
      'restaurantImage':
          'https://images.unsplash.com/photo-1552342294-b6cac11f3cec', // Placeholder
      'orderDate': DateTime.parse(order.createdAt),
      'status': displayStatus,
      'totalAmount': order.totalAmount,
      'deliveryFee': order.deliveryFee,
      'taxAmount': order.taxAmount,
      'items': order.items
          .map((item) => {
                'name': item.menuItem.name,
                'quantity': item.quantity,
                'price': item.price,
              })
          .toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderDetailsLoaded) {
          setState(() {
            _orderData = _mapOrderDetailsToMap(state.orderDetails);
            _isLoading = false;
          });
        } else if (state is OrderError) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        } else if (state is OrderRepeated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Items added to cart successfully'),
              action: SnackBarAction(
                label: 'View Cart',
                onPressed: () => Navigator.pushNamed(context, '/shopping-cart'),
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        if (_isLoading) {
          return Scaffold(
            appBar: CustomAppBar(
              variant: CustomAppBarVariant.standard,
              title: 'Order Details',
              automaticallyImplyLeading: true,
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (_orderData == null) {
          return Scaffold(
            appBar: CustomAppBar(
              variant: CustomAppBarVariant.standard,
              title: 'Order Details',
              automaticallyImplyLeading: true,
            ),
            body: const Center(child: Text('Order not found')),
          );
        }

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: CustomAppBar(
            variant: CustomAppBarVariant.standard,
            title: 'Order Details',
            automaticallyImplyLeading: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOrderHeader(theme, _orderData!),
                const SizedBox(height: 24),
                _buildRestaurantInfo(theme, _orderData!),
                const SizedBox(height: 24),
                Text(
                  'Items',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                _buildItemsList(theme, _orderData!),
                const SizedBox(height: 24),
                Text(
                  'Bill Details',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                _buildBillDetails(theme, _orderData!),
              ],
            ),
          ),
          // bottomNavigationBar: _buildBottomBar(context, theme, _orderData!),
        );
      },
    );
  }

  Widget _buildOrderHeader(ThemeData theme, Map<String, dynamic> data) {
    final status = data['status'] ?? 'Delivered';
    final isDelivered = status == 'Delivered';
    final color = isDelivered ? Colors.green : theme.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order #${data['id'] ?? '12345'}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  status,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            DateFormat('dd MMM yyyy, hh:mm a')
                .format(data['orderDate'] ?? DateTime.now()),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestaurantInfo(ThemeData theme, Map<String, dynamic> data) {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
            image: data['restaurantImage'] != null
                ? DecorationImage(
                    image: NetworkImage(data['restaurantImage']),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: data['restaurantImage'] == null
              ? Icon(Icons.restaurant,
                  color: theme.colorScheme.onSurfaceVariant)
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data['restaurantName'] ?? 'Restaurant Name',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                data['restaurantAddress'] ?? 'Restaurant Address',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItemsList(ThemeData theme, Map<String, dynamic> data) {
    final items = data['items'] as List<dynamic>? ?? [];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.1)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (context, index) => const Divider(height: 24),
        itemBuilder: (context, index) {
          final item = items[index];
          return Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${item['quantity']}x',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item['name'] ?? '',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              Text(
                '₹${item['price']}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBillDetails(ThemeData theme, Map<String, dynamic> data) {
    final total = data['totalAmount'] as double? ?? 0.0;
    final deliveryFee = data['deliveryFee'] as double? ?? 0.0;
    final taxAmount = data['taxAmount'] as double? ?? 0.0;
    final itemTotal = total - deliveryFee - taxAmount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          _buildBillRow(
              theme, 'Item Total', '₹${itemTotal.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _buildBillRow(
              theme, 'Delivery Fee', '₹${deliveryFee.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _buildBillRow(theme, 'Taxes', '₹${taxAmount.toStringAsFixed(2)}'),
          const Divider(height: 24),
          _buildBillRow(theme, 'Total', '₹${total.toStringAsFixed(2)}',
              isTotal: true),
        ],
      ),
    );
  }

  Widget _buildBillRow(ThemeData theme, String label, String value,
      {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600)
              : theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        Text(
          value,
          style: isTotal
              ? theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                )
              : theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  /*
  Widget _buildBottomBar(
      BuildContext context, ThemeData theme, Map<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.05),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  // Handle Get Help
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Help & Support')),
                  );
                },
                child: const Text('Get Help'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  final authState = context.read<AuthBloc>().state;
                  String? token;
                  if (authState is AuthAuthenticated) {
                    token = authState.accessToken;
                  }
                  context.read<OrderBloc>().add(
                        RepeatOrderEvent(data['id'], token: token),
                      );
                },
                child: const Text('Reorder'),
              ),
            ),
          ],
        ),
      ),
    );
  }
  */
}
