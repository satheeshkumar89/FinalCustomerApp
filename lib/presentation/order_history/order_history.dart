import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/app_export.dart';
import '../../core/enums/order_status.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/empty_orders_widget.dart';
import './widgets/order_card_widget.dart';
import './widgets/order_filter_widget.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/bloc/order/order_bloc.dart';
import '../../../logic/bloc/order/order_event.dart';
import '../../../logic/bloc/order/order_state.dart';
import '../../../logic/bloc/auth/auth_bloc.dart';
import '../../../logic/bloc/auth/auth_state.dart';
import '../../../data/models/order/order_history_model.dart';

class OrderHistory extends StatefulWidget {
  const OrderHistory({super.key});

  @override
  State<OrderHistory> createState() => _OrderHistoryState();
}

class _OrderHistoryState extends State<OrderHistory> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _selectedFilter = 'All';
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  List<Map<String, dynamic>> _allOrders = [];
  List<Map<String, dynamic>> _filteredOrders = [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
    _scrollController.addListener(_onScroll);
  }

  void _loadOrders() {
    final authState = context.read<AuthBloc>().state;
    String? token;
    if (authState is AuthAuthenticated) {
      token = authState.accessToken;
    }
    context.read<OrderBloc>().add(LoadOrderHistoryEvent(token: token));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Pagination logic disabled for now as API returns all orders
  }

  Future<void> _refreshOrders() async {
    HapticFeedback.mediumImpact();
    _loadOrders();
  }

  void _applyFilters() {
    setState(() {
      _filteredOrders = _allOrders.where((order) {
        final matchesFilter =
            _selectedFilter == 'All' || order['status'] == _selectedFilter;
        final matchesSearch = _searchQuery.isEmpty ||
            (order['restaurantName'] as String)
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            (order['items'] as List).any((item) => (item['name'] as String)
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()));
        return matchesFilter && matchesSearch;
      }).toList();
    });
  }

  void _onFilterChanged(String filter) {
    setState(() => _selectedFilter = filter);
    _applyFilters();
  }

  void _onSearchChanged(String query) {
    setState(() => _searchQuery = query);
    _applyFilters();
  }

  Map<String, dynamic> _mapOrderModelToMap(OrderHistoryModel order) {
    final orderStatus = OrderStatusHelper.fromString(order.status);
    final displayStatus = OrderStatusHelper.getStatusTitle(orderStatus);

    final statusColors = {
      OrderStatus.DELIVERED: const Color(0xFF27AE60),
      OrderStatus.CANCELLED: const Color(0xFFE74C3C),
      OrderStatus.PENDING: const Color(0xFFF39C12),
      OrderStatus.CONFIRMED: const Color(0xFF2ECC71),
      OrderStatus.PREPARING: const Color(0xFF3498DB),
      OrderStatus.READY: const Color(0xFF9B59B6),
      OrderStatus.ASSIGNED: const Color(0xFFE67E22),
      OrderStatus.REACHED_RESTAURANT: const Color(0xFF1ABC9C),
      OrderStatus.HANDED_OVER: const Color(0xFF8E44AD),
      OrderStatus.PICKED_UP: const Color(0xFF34495E),
    };

    return {
      'id': order.id,
      'orderNumber': order.orderNumber,
      'restaurantId': order.restaurant.id,
      'restaurantName': order.restaurant.restaurantName,
      'restaurantImage':
          'https://images.unsplash.com/photo-1552342294-b6cac11f3cec', // Placeholder
      'restaurantImageLabel': 'Restaurant Image',
      'orderDate': DateTime.tryParse(order.createdAt) ?? DateTime.now(),
      'itemCount': order.items.length,
      'totalAmount': order.totalAmount,
      'status': displayStatus,
      'statusColor': statusColors[orderStatus] ?? const Color(0xFFF39C12),
      'items': order.items
          .map((item) => {
                'name': 'Item #${item.menuItemId}', // Placeholder name
                'quantity': item.quantity,
                'price': item.price,
              })
          .toList(),
      'canRate': orderStatus == OrderStatus.DELIVERED,
      'canTrack': orderStatus != OrderStatus.DELIVERED &&
          orderStatus != OrderStatus.CANCELLED,
    };
  }

  void _handleReorder(Map<String, dynamic> order) {
    final orderBloc = context.read<OrderBloc>();
    final authState = context.read<AuthBloc>().state;
    String? token;
    if (authState is AuthAuthenticated) {
      token = authState.accessToken;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Reorder Items?',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        content: Text(
          'Add all ${order['itemCount']} items from ${order['restaurantName']} to your cart?',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              orderBloc.add(
                RepeatOrderEvent(order['id'], token: token),
              );
            },
            child: const Text('Add to Cart'),
          ),
        ],
      ),
    );
  }

  void _handleRateOrder(Map<String, dynamic> order) {
    Navigator.pushNamed(
      context,
      '/restaurant-details',
      arguments: {'restaurantId': order['restaurantId']},
    );
  }

  void _handleViewReceipt(Map<String, dynamic> order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildReceiptBottomSheet(order),
    );
  }

  void _handleGetHelp(Map<String, dynamic> order) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opening help center...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleTrackOrder(Map<String, dynamic> order) {
    Navigator.pushNamed(
      context,
      '/order-tracking',
      arguments: {'orderId': order['id']},
    );
  }

  void _handleOrderDetails(Map<String, dynamic> order) {
    Navigator.pushNamed(
      context,
      '/order-details',
      arguments: {'orderId': order['id']},
    );
  }

  Widget _buildReceiptBottomSheet(Map<String, dynamic> order) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: colorScheme.outline.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Order Receipt',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  icon: CustomIconWidget(
                    iconName: 'close',
                    color: colorScheme.onSurface,
                    size: 24,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${order['id']}',
                    style: theme.textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('dd MMM yyyy, hh:mm a')
                        .format(order['orderDate']),
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Items',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 12),
                  ...(order['items'] as List).map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item['quantity']}x ${item['name']}',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            Text(
                              '₹${item['price'].toStringAsFixed(2)}',
                              style: theme.textTheme.bodyMedium!.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 16),
                  Divider(color: colorScheme.outline.withValues(alpha: 0.2)),
                  const SizedBox(height: 16),
                  _buildReceiptRow(
                      'Subtotal', order['totalAmount'] - 40.0, theme),
                  const SizedBox(height: 8),
                  _buildReceiptRow('Delivery Fee', 40.0, theme),
                  const SizedBox(height: 8),
                  _buildReceiptRow(
                      'GST (5%)', (order['totalAmount'] - 40.0) * 0.05, theme),
                  const SizedBox(height: 16),
                  Divider(color: colorScheme.outline.withValues(alpha: 0.2)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Total Amount',
                          style: theme.textTheme.titleMedium!.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '₹${(order['totalAmount'] + (order['totalAmount'] - 40.0) * 0.05).toStringAsFixed(2)}',
                        style: theme.textTheme.titleMedium!.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, double amount, ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        Text(
          '₹${amount.toStringAsFixed(2)}',
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocConsumer<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderHistoryLoaded) {
          setState(() {
            _allOrders = state.orders.map(_mapOrderModelToMap).toList();
            _applyFilters();
            _isLoading = false;
            _errorMessage = null;
          });
        } else if (state is OrderRepeated) {
          setState(() => _isLoading = false);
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
        } else if (state is OrderError) {
          setState(() {
            _isLoading = false;
            _errorMessage = state.message;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        } else if (state is OrderLoading) {
          setState(() {
            _isLoading = true;
            _errorMessage = null;
          });
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: colorScheme.surface,
          appBar: CustomAppBar(
            variant: CustomAppBarVariant.search,
            searchController: _searchController,
            onSearchChanged: _onSearchChanged,
            searchHint: 'Search orders, restaurants...',
            actions: [
              IconButton(
                icon: CustomIconWidget(
                  iconName: 'filter_list',
                  color: colorScheme.onSurface,
                  size: 24,
                ),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder: (context) => OrderFilterWidget(
                      selectedFilter: _selectedFilter,
                      onFilterChanged: _onFilterChanged,
                    ),
                  );
                },
              ),
            ],
          ),
          body: _isLoading
              ? _buildLoadingState()
              : _errorMessage != null
                  ? _buildErrorState(_errorMessage!)
                  : _filteredOrders.isEmpty
                      ? EmptyOrdersWidget(
                          onExplorePressed: () =>
                              Navigator.pushNamed(context, '/home-dashboard'),
                        )
                      : RefreshIndicator(
                          onRefresh: _refreshOrders,
                          child: ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 16),
                            itemCount: _filteredOrders.length +
                                (_isLoadingMore ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == _filteredOrders.length) {
                                return _buildLoadingMoreIndicator();
                              }

                              final order = _filteredOrders[index];
                              final showDateHeader = index == 0 ||
                                  !_isSameDay(order['orderDate'],
                                      _filteredOrders[index - 1]['orderDate']);

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (showDateHeader) ...[
                                    Padding(
                                      padding: EdgeInsets.only(
                                          bottom: 12, top: index == 0 ? 0 : 24),
                                      child: Text(
                                        _formatDateHeader(order['orderDate']),
                                        style: theme.textTheme.titleSmall!
                                            .copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                  OrderCardWidget(
                                    order: order,
                                    onReorder: () => _handleReorder(order),
                                    onRate: order['canRate']
                                        ? () => _handleRateOrder(order)
                                        : null,
                                    onViewReceipt: () =>
                                        _handleViewReceipt(order),
                                    onGetHelp: () => _handleGetHelp(order),
                                    onTrack: order['canTrack']
                                        ? () => _handleTrackOrder(order)
                                        : null,
                                    onImageTap: () =>
                                        _handleOrderDetails(order),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              );
                            },
                          ),
                        ),
          bottomNavigationBar: const CustomBottomBar(
            currentIndex: 2,
          ),
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) => _buildSkeletonCard(),
    );
  }

  Widget _buildSkeletonCard() {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 16,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 120,
                      height: 14,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            height: 40,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingMoreIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final orderDate = DateTime(date.year, date.month, date.day);

    if (orderDate == today) {
      return 'Today';
    } else if (orderDate == yesterday) {
      return 'Yesterday';
    } else if (now.difference(orderDate).inDays < 7) {
      return DateFormat('EEEE').format(date);
    } else {
      return DateFormat('dd MMM yyyy').format(date);
    }
  }

  Widget _buildErrorState(String message) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: theme.colorScheme.error,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'Oops! Something went wrong',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadOrders,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
