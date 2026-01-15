import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import './widgets/sort_by_section_widget.dart';
import './widgets/cuisine_type_section_widget.dart';
import './widgets/price_range_section_widget.dart';
import './widgets/delivery_time_section_widget.dart';
import './widgets/ratings_section_widget.dart';
import './widgets/filter_toggles_widget.dart';

class FiltersBottomSheet extends StatefulWidget {
  final Map<String, dynamic>? initialFilters;
  final Function(Map<String, dynamic>)? onApplyFilters;

  const FiltersBottomSheet({
    super.key,
    this.initialFilters,
    this.onApplyFilters,
  });

  @override
  State<FiltersBottomSheet> createState() => _FiltersBottomSheetState();
}

class _FiltersBottomSheetState extends State<FiltersBottomSheet> {
  // Sort by options
  String _selectedSort = 'relevance';

  // Cuisine types
  final List<String> _availableCuisines = [
    'Indian',
    'Chinese',
    'Italian',
    'Mexican',
    'Fast Food',
    'Thai',
    'Japanese',
    'Continental',
    'South Indian',
    'North Indian',
    'Desserts',
    'Beverages'
  ];
  List<String> _selectedCuisines = [];
  String _cuisineSearchQuery = '';

  // Price range
  RangeValues _priceRange = const RangeValues(0, 1000);
  final double _minPrice = 0;
  final double _maxPrice = 1000;

  // Delivery time
  String _selectedDeliveryTime = '';

  // Ratings
  double _selectedRating = 0;

  // Toggles
  bool _offersOnly = false;
  bool _pureVegOnly = false;

  // Result count (mock data)
  int _resultCount = 156;

  @override
  void initState() {
    super.initState();
    _loadInitialFilters();
  }

  void _loadInitialFilters() {
    if (widget.initialFilters != null) {
      setState(() {
        _selectedSort = widget.initialFilters!['sortBy'] ?? 'relevance';
        _selectedCuisines =
            List<String>.from(widget.initialFilters!['cuisines'] ?? []);
        _priceRange = RangeValues(
          widget.initialFilters!['minPrice']?.toDouble() ?? 0,
          widget.initialFilters!['maxPrice']?.toDouble() ?? 1000,
        );
        _selectedDeliveryTime = widget.initialFilters!['deliveryTime'] ?? '';
        _selectedRating = widget.initialFilters!['rating']?.toDouble() ?? 0;
        _offersOnly = widget.initialFilters!['offersOnly'] ?? false;
        _pureVegOnly = widget.initialFilters!['pureVegOnly'] ?? false;
      });
    }
  }

  void _updateResultCount() {
    // Mock result count calculation based on filters
    setState(() {
      _resultCount = 156 - (_selectedCuisines.length * 10);
      if (_offersOnly) _resultCount = (_resultCount * 0.6).round();
      if (_pureVegOnly) _resultCount = (_resultCount * 0.4).round();
      if (_selectedRating > 0) _resultCount = (_resultCount * 0.7).round();
      if (_resultCount < 0) _resultCount = 0;
    });
  }

  void _handleClearAll() {
    setState(() {
      _selectedSort = 'relevance';
      _selectedCuisines.clear();
      _priceRange = RangeValues(_minPrice, _maxPrice);
      _selectedDeliveryTime = '';
      _selectedRating = 0;
      _offersOnly = false;
      _pureVegOnly = false;
      _resultCount = 156;
    });
  }

  void _handleApplyFilters() {
    final filters = {
      'sortBy': _selectedSort,
      'cuisines': _selectedCuisines,
      'minPrice': _priceRange.start,
      'maxPrice': _priceRange.end,
      'deliveryTime': _selectedDeliveryTime,
      'rating': _selectedRating,
      'offersOnly': _offersOnly,
      'pureVegOnly': _pureVegOnly,
    };

    if (widget.onApplyFilters != null) {
      widget.onApplyFilters!(filters);
    }

    // Provide haptic feedback
    Navigator.pop(context, filters);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header with drag handle
              _buildHeader(theme),

              // Scrollable filter content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  children: [
                    SizedBox(height: 2.h),

                    // Sort By Section
                    SortBySectionWidget(
                      selectedSort: _selectedSort,
                      onSortChanged: (value) {
                        setState(() => _selectedSort = value);
                        _updateResultCount();
                      },
                    ),

                    SizedBox(height: 3.h),
                    Divider(
                        color:
                            theme.colorScheme.outline.withValues(alpha: 0.2)),
                    SizedBox(height: 2.h),

                    // Cuisine Type Section
                    CuisineTypeSectionWidget(
                      availableCuisines: _availableCuisines,
                      selectedCuisines: _selectedCuisines,
                      searchQuery: _cuisineSearchQuery,
                      onSearchChanged: (value) {
                        setState(() => _cuisineSearchQuery = value);
                      },
                      onCuisineToggled: (cuisine) {
                        setState(() {
                          if (_selectedCuisines.contains(cuisine)) {
                            _selectedCuisines.remove(cuisine);
                          } else {
                            _selectedCuisines.add(cuisine);
                          }
                        });
                        _updateResultCount();
                      },
                    ),

                    SizedBox(height: 3.h),
                    Divider(
                        color:
                            theme.colorScheme.outline.withValues(alpha: 0.2)),
                    SizedBox(height: 2.h),

                    // Price Range Section
                    PriceRangeSectionWidget(
                      priceRange: _priceRange,
                      minPrice: _minPrice,
                      maxPrice: _maxPrice,
                      onPriceChanged: (values) {
                        setState(() => _priceRange = values);
                        _updateResultCount();
                      },
                    ),

                    SizedBox(height: 3.h),
                    Divider(
                        color:
                            theme.colorScheme.outline.withValues(alpha: 0.2)),
                    SizedBox(height: 2.h),

                    // Delivery Time Section
                    DeliveryTimeSectionWidget(
                      selectedDeliveryTime: _selectedDeliveryTime,
                      onDeliveryTimeChanged: (value) {
                        setState(() => _selectedDeliveryTime = value);
                        _updateResultCount();
                      },
                    ),

                    SizedBox(height: 3.h),
                    Divider(
                        color:
                            theme.colorScheme.outline.withValues(alpha: 0.2)),
                    SizedBox(height: 2.h),

                    // Ratings Section
                    RatingsSectionWidget(
                      selectedRating: _selectedRating,
                      onRatingChanged: (value) {
                        setState(() => _selectedRating = value);
                        _updateResultCount();
                      },
                    ),

                    SizedBox(height: 3.h),
                    Divider(
                        color:
                            theme.colorScheme.outline.withValues(alpha: 0.2)),
                    SizedBox(height: 2.h),

                    // Filter Toggles (Offers & Pure Veg)
                    FilterTogglesWidget(
                      offersOnly: _offersOnly,
                      pureVegOnly: _pureVegOnly,
                      onOffersToggled: (value) {
                        setState(() => _offersOnly = value);
                        _updateResultCount();
                      },
                      onPureVegToggled: (value) {
                        setState(() => _pureVegOnly = value);
                        _updateResultCount();
                      },
                    ),

                    SizedBox(height: 12.h),
                  ],
                ),
              ),

              // Bottom action bar
              _buildBottomActionBar(theme),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: EdgeInsets.symmetric(vertical: 1.h),
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Title
          Padding(
            padding: EdgeInsets.symmetric(vertical: 2.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filters',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: _handleClearAll,
                  child: Text(
                    'Clear All',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(ThemeData theme) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.1),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: ElevatedButton(
          onPressed: _handleApplyFilters,
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 3.5.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Apply Filters',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 2.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: theme.colorScheme.onPrimary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$_resultCount results',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
