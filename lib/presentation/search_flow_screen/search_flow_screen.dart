import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_export.dart';

import '../../widgets/custom_icon_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/recent_searches_widget.dart';
import './widgets/trending_items_widget.dart';
import './widgets/search_results_widget.dart';
import './widgets/filter_bottom_sheet_widget.dart';

class SearchFlowScreen extends StatefulWidget {
  const SearchFlowScreen({super.key});

  @override
  State<SearchFlowScreen> createState() => _SearchFlowScreenState();
}

class _SearchFlowScreenState extends State<SearchFlowScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  // bool _isSearching = false;
  bool _showResults = false;
  String _activeTab = 'All';
  String _sortBy = 'Relevance';
  List<String> _recentSearches = [
    'Biryani',
    'Pizza',
    'Burger',
    'Chinese',
    'South Indian'
  ];
  Map<String, dynamic> _filters = {
    'cuisines': <String>[],
    'veg': false,
    'offers': false,
    'deliveryTime': 60.0,
    'priceRange': RangeValues(0, 500),
  };

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      // _isSearching = _searchController.text.isNotEmpty;
    });
  }

  void _performSearch(String query) {
    if (query.isEmpty) return;

    HapticFeedback.lightImpact();
    setState(() {
      _showResults = true;
      if (!_recentSearches.contains(query)) {
        _recentSearches.insert(0, query);
        if (_recentSearches.length > 5) {
          _recentSearches = _recentSearches.sublist(0, 5);
        }
      }
    });
    _searchFocusNode.unfocus();
  }

  void _onRecentSearchTap(String query) {
    _searchController.text = query;
    _performSearch(query);
  }

  void _onDeleteRecentSearch(String query) {
    HapticFeedback.mediumImpact();
    setState(() {
      _recentSearches.remove(query);
    });
  }

  void _onClearSearch() {
    HapticFeedback.lightImpact();
    setState(() {
      _searchController.clear();
      _showResults = false;
      // _isSearching = false;
    });
  }

  void _onVoiceSearch() {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Voice search coming soon!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _onTabChanged(String tab) {
    setState(() => _activeTab = tab);
  }

  void _onSortChanged(String sortOption) {
    setState(() => _sortBy = sortOption);
  }

  void _showFilterBottomSheet() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheetWidget(
        currentFilters: _filters,
        onApplyFilters: (filters) {
          setState(() => _filters = filters);
        },
      ),
    );
  }

  void _onTrendingItemTap(Map<String, dynamic> item) {
    if (item['type'] == 'dish') {
      // Navigator.pushNamed(
      //   context,
      //   '/menu-item-bottom-sheet',
      //   arguments: item,
      // );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item details not available')),
      );
    } else {
      Navigator.pushNamed(
        context,
        '/restaurant-details',
        arguments: item,
      );
    }
  }

  void _onResultItemTap(Map<String, dynamic> item) {
    if (item['type'] == 'restaurant') {
      Navigator.pushNamed(
        context,
        '/restaurant-details',
        arguments: item,
      );
    } else {
      // Navigator.pushNamed(
      //   context,
      //   '/menu-item-bottom-sheet',
      //   arguments: item,
      // );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item details not available')),
      );
    }
  }

  List<Map<String, dynamic>> get _filteredResults {
    final allResults = _getAllSearchResults();
    if (_activeTab == 'All') return allResults;
    if (_activeTab == 'Restaurants') {
      return allResults.where((r) => r['type'] == 'restaurant').toList();
    }
    return allResults.where((r) => r['type'] == 'dish').toList();
  }

  List<Map<String, dynamic>> _getAllSearchResults() {
    return [
      {
        'type': 'restaurant',
        'id': 'rest_001',
        'name': 'Spice Garden',
        'image': 'https://images.unsplash.com/photo-1552342294-b6cac11f3cec',
        'semanticLabel':
            'Modern restaurant interior with wooden tables and warm lighting',
        'rating': 4.5,
        'deliveryTime': '25-30 mins',
        'offer': '50% off',
        'cuisines': ['North Indian', 'Chinese'],
      },
      {
        'type': 'dish',
        'id': 'dish_001',
        'name': 'Chicken Biryani',
        'restaurantName': 'Biryani House',
        'image': 'https://images.unsplash.com/photo-1680928592636-24ac85972137',
        'semanticLabel':
            'Aromatic biryani rice with spices and garnished with herbs in traditional pot',
        'price': 299,
        'rating': 4.7,
        'isVeg': false,
      },
      {
        'type': 'restaurant',
        'id': 'rest_002',
        'name': 'Pizza Paradise',
        'image': 'https://images.unsplash.com/photo-1703219343408-02e2098c9eb9',
        'semanticLabel':
            'Fresh pizza with melted cheese and colorful toppings on wooden board',
        'rating': 4.2,
        'deliveryTime': '30-35 mins',
        'offer': 'Buy 1 Get 1',
        'cuisines': ['Italian', 'Pizza'],
      },
      {
        'type': 'dish',
        'id': 'dish_002',
        'name': 'Margherita Pizza',
        'restaurantName': 'Pizza Paradise',
        'image': 'https://images.unsplash.com/photo-1703784022146-b72677752ce5',
        'semanticLabel': 'Classic margherita pizza with mozzarella and basil',
        'price': 349,
        'rating': 4.5,
        'isVeg': true,
      },
      {
        'type': 'dish',
        'id': 'dish_003',
        'name': 'Masala Dosa',
        'restaurantName': 'South Delights',
        'image': 'https://images.unsplash.com/photo-1712661845257-975bc5d5a399',
        'semanticLabel': 'Crispy dosa with potato masala filling and chutneys',
        'price': 120,
        'rating': 4.6,
        'isVeg': true,
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: SearchBarWidget(
          controller: _searchController,
          focusNode: _searchFocusNode,
          onSearch: _performSearch,
          onClear: _onClearSearch,
          onVoiceSearch: _onVoiceSearch,
        ),
        actions: [
          if (_showResults)
            IconButton(
              onPressed: _showFilterBottomSheet,
              icon: CustomIconWidget(
                iconName: 'tune',
                color: theme.colorScheme.onSurface,
                size: 24,
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_showResults)
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(
                    bottom: BorderSide(
                      color: theme.colorScheme.outline.withAlpha(51),
                    ),
                  ),
                ),
                child: Row(
                  children: ['All', 'Restaurants', 'Dishes'].map((tab) {
                    final isActive = _activeTab == tab;
                    return Expanded(
                      child: InkWell(
                        onTap: () => _onTabChanged(tab),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: isActive
                                    ? theme.colorScheme.primary
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                          ),
                          child: Text(
                            tab,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: isActive
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                              fontWeight: isActive
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            Expanded(
              child: _showResults
                  ? SearchResultsWidget(
                      results: _filteredResults,
                      sortBy: _sortBy,
                      onSortChanged: _onSortChanged,
                      onItemTap: _onResultItemTap,
                    )
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          if (_recentSearches.isNotEmpty)
                            RecentSearchesWidget(
                              searches: _recentSearches,
                              onSearchTap: _onRecentSearchTap,
                              onDeleteSearch: _onDeleteRecentSearch,
                            ),
                          const SizedBox(height: 24),
                          TrendingItemsWidget(
                            onItemTap: _onTrendingItemTap,
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
