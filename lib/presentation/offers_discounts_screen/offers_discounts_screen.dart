import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// import '../../core/app_export.dart';
import '../../widgets/custom_bottom_bar.dart';
// import '../../widgets/custom_icon_widget.dart';
import './widgets/promo_code_section_widget.dart';

class OffersDiscountsScreen extends StatefulWidget {
  const OffersDiscountsScreen({super.key});

  @override
  State<OffersDiscountsScreen> createState() => _OffersDiscountsScreenState();
}

class _OffersDiscountsScreenState extends State<OffersDiscountsScreen> {
  final ScrollController _scrollController = ScrollController();
  // bool _isRefreshing = false;
  // String _selectedFilter = 'All';
  // bool _isSelectionMode = false;

  /*
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is Map<String, dynamic>) {
      _isSelectionMode = args['isSelectionMode'] ?? false;
    }
  }
  */

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    HapticFeedback.mediumImpact();
    // setState(() => _isRefreshing = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    // setState(() => _isRefreshing = false);
  }

  /*
  void _onFilterSelected(String filter) {
    setState(() => _selectedFilter = filter);
  }

  void _onOfferTap(Map<String, dynamic> offer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildOfferDetailsSheet(offer),
    );
  }

  Widget _buildOfferDetailsSheet(Map<String, dynamic> offer) {
    final theme = Theme.of(context);
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            height: 4,
            width: 40,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurfaceVariant.withAlpha(77),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          offer['restaurantLogo'],
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            width: 60,
                            height: 60,
                            color: theme.colorScheme.surfaceContainerHighest,
                            child: CustomIconWidget(
                              iconName: 'restaurant',
                              color: theme.colorScheme.onSurfaceVariant,
                              size: 30,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              offer['restaurantName'],
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${offer['discount']}% OFF',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Offer Details',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                      theme, 'Discount', '${offer['discount']}% off'),
                  _buildDetailRow(theme, 'Min Order', '₹${offer['minOrder']}'),
                  _buildDetailRow(theme, 'Valid Until', offer['validUntil']),
                  _buildDetailRow(theme, 'Max Discount',
                      '₹${offer['maxDiscount'] ?? 'Unlimited'}'),
                  const SizedBox(height: 24),
                  Text(
                    'Terms & Conditions',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    offer['terms'],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // Close bottom sheet
                        if (_isSelectionMode) {
                          Navigator.pop(context, offer['code']); // Return code
                        } else {
                          Navigator.pushNamed(
                            context,
                            '/restaurant-details',
                            arguments: {
                              'id': offer['restaurantId'],
                              'name': offer['restaurantName'],
                            },
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child:
                          Text(_isSelectionMode ? 'Apply Code' : 'Order Now'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredOffers {
    final allOffers = _getAllOffers();
    if (_selectedFilter == 'All') return allOffers;

    switch (_selectedFilter) {
      case 'Cashback':
        return allOffers.where((o) => o['type'] == 'cashback').toList();
      case 'First Order':
        return allOffers.where((o) => o['type'] == 'first_order').toList();
      case 'Restaurant':
        return allOffers.where((o) => o['type'] == 'restaurant').toList();
      case 'Expiring Soon':
        return allOffers.where((o) => o['expiringIn'] <= 3).toList();
      default:
        return allOffers;
    }
  }

  List<Map<String, dynamic>> _getAllOffers() {
    return [
      {
        'id': 'offer_001',
        'restaurantId': 'rest_001',
        'restaurantName': 'Spice Garden',
        'restaurantLogo':
            'https://images.unsplash.com/photo-1641803216609-2e6138b1ada5',
        'discount': 50,
        'minOrder': 299,
        'maxDiscount': 100,
        'validUntil': '31 Dec 2025',
        'expiringIn': 45,
        'type': 'restaurant',
        'code': 'SAVE50',
        'terms':
            'Valid on orders above ₹299. Maximum discount ₹100. Not applicable with other offers. Valid for all users.',
      }
    ];
  }
  */

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Offers & Discounts'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    // FeaturedOfferCarouselWidget(),
                    // const SizedBox(height: 24),
                    // Padding(
                    //   padding: const EdgeInsets.symmetric(horizontal: 16),
                    //   child: MyRewardsWidget(
                    //     cashbackBalance: _cashbackBalance,
                    //   ),
                    // ),
                    // const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: PromoCodeSectionWidget(),
                    ),
                    // const SizedBox(height: 24),
                    // OfferFilterChipsWidget(
                    //   selectedFilter: _selectedFilter,
                    //   onFilterSelected: _onFilterSelected,
                    // ),
                    // const SizedBox(height: 16),
                  ],
                ),
              ),
              // _filteredOffers.isEmpty
              //     ? SliverFillRemaining(
              //         child: _buildEmptyState(),
              //       )
              //     : SliverList(
              //         delegate: SliverChildBuilderDelegate(
              //           (context, index) {
              //             final offer = _filteredOffers[index];
              //             return OfferCategorySectionWidget(
              //               offer: offer,
              //               onOfferTap: () => _onOfferTap(offer),
              //             );
              //           },
              //           childCount: _filteredOffers.length,
              //         ),
              //       ),
              // const SliverToBoxAdapter(
              //   child: SizedBox(height: 80),
              // ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomBar(currentIndex: 1),
    );
  }

  /*
  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'local_offer',
              color: theme.colorScheme.onSurfaceVariant,
              size: 80,
            ),
            const SizedBox(height: 24),
            Text(
              'No offers available',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Check back soon for exciting deals',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => setState(() => _selectedFilter = 'All'),
              child: const Text('View All Offers'),
            ),
          ],
        ),
      ),
    );
  }
  */
}
