import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_bottom_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/bloc/home/home_bloc.dart';
import '../../../logic/bloc/home/home_event.dart';
import '../../../logic/bloc/home/home_state.dart';
import '../../../data/models/home/home_response_model.dart';
import './widgets/category_chips_widget.dart';
import './widgets/hero_banner_widget.dart';
import './widgets/location_header_widget.dart';
import './widgets/restaurant_card_widget.dart';
import './widgets/location_search_bottom_sheet.dart';

import '../../../logic/bloc/auth/auth_bloc.dart';
import '../../../logic/bloc/auth/auth_state.dart';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  final ScrollController _scrollController = ScrollController();
  // No API key required for OpenStreetMap (Nominatim)

  // bool _isLoading = false; // Managed by Bloc
  // bool _isRefreshing = false; // Managed by Bloc
  // int _currentPage = 1; // Pagination not yet implemented in API
  // final int _itemsPerPage = 10;
  List<RestaurantModel> _restaurants = [];
  List<CategoryModel> _categories = [];
  List<OfferModel> _offers = [];
  String _selectedCategory = 'All';
  String _currentLocation = 'Locating...';

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Pagination logic to be implemented later if API supports it
    /*
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading) {
      _loadMoreRestaurants();
    }
    */
  }

  // Removed _loadInitialData and _loadMoreRestaurants as they are handled by Bloc

  Future<void> _onRefresh() async {
    HapticFeedback.mediumImpact();
    context.read<HomeBloc>().add(RefreshHomeData());
  }

  void _onCategorySelected(String category) {
    setState(() => _selectedCategory = category);
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _onLocationTap() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LocationSearchBottomSheet(
        onUseCurrentLocation: () {
          Navigator.pop(context);
          _getCurrentLocation();
        },
        onLocationSelected: (location) {
          Navigator.pop(context);
          setState(() {
            _currentLocation = location;
          });
        },
      ),
    );
  }

  Future<void> _getCurrentLocation() async {
    print('📍 _getCurrentLocation called');
    bool serviceEnabled;
    LocationPermission permission;

    try {
      // Test if location services are enabled.
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('❌ Location services are disabled.');
        setState(() => _currentLocation = 'Location Disabled');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'Location services are disabled. Please enable them.')),
          );
        }
        return;
      }

      permission = await Geolocator.checkPermission();
      print('📍 Current permission: $permission');

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        print('📍 Requested permission: $permission');
        if (permission == LocationPermission.denied) {
          setState(() => _currentLocation = 'Permission Denied');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Location permissions are denied')),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('❌ Permission denied forever');
        setState(() => _currentLocation = 'Permission Denied');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'Location permissions are permanently denied, we cannot request permissions.')),
          );
        }
        return;
      }

      print('📍 Fetching current position...');
      // Set location settings for better accuracy/speed trade-off
      const LocationSettings locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
      );

      // Add timeout to prevent indefinite loading
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      ).timeout(const Duration(seconds: 10));

      print('✅ Position fetched: ${position.latitude}, ${position.longitude}');

      // Use OpenStreetMap (Nominatim) API - Free, No Key, No Card
      final url = Uri.parse(
          'https://nominatim.openstreetmap.org/reverse?format=json&lat=${position.latitude}&lon=${position.longitude}&zoom=18&addressdetails=1');

      print('📍 Calling Nominatim API: $url');

      // User-Agent is required by Nominatim policy
      final response = await http.get(url, headers: {
        'User-Agent': 'FoodieExpressApp/1.0',
        'Accept-Language': 'en-US,en;q=0.9',
      });

      print('📍 Nominatim Response Status: ${response.statusCode}');
      // print('📍 Nominatim Response Body: ${response.body}'); // Uncomment for deep debugging

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['address'] != null) {
          final address = data['address'];
          // Construct a readable location string
          // Prioritize: suburb/neighbourhood -> city/town/village -> state
          String part1 = address['suburb'] ??
              address['neighbourhood'] ??
              address['road'] ??
              '';
          String part2 = address['city'] ??
              address['town'] ??
              address['village'] ??
              address['county'] ??
              '';

          if (part1.isEmpty && part2.isNotEmpty) {
            part1 = part2;
            part2 = address['state'] ?? '';
          } else if (part1.isNotEmpty && part2.isEmpty) {
            part2 = address['state'] ?? '';
          }

          String displayLocation = '$part1, $part2';
          if (displayLocation.trim() == ',' || displayLocation.trim().isEmpty) {
            // Fallback to display_name if parts are missing
            final displayNameParts =
                (data['display_name'] as String).split(',');
            if (displayNameParts.length >= 2) {
              displayLocation =
                  '${displayNameParts[0].trim()}, ${displayNameParts[1].trim()}';
            } else {
              displayLocation = displayNameParts[0];
            }
          }

          print('✅ Address found: $displayLocation');
          if (mounted) {
            setState(() {
              print('🔄 Updating UI with location: $displayLocation');
              _currentLocation = displayLocation;
            });
          }
        } else {
          print('⚠️ No address field in response');
          if (mounted) {
            setState(() {
              _currentLocation = 'Unknown Location';
            });
          }
        }
      } else {
        throw Exception('Failed to fetch address: ${response.statusCode}');
      }
    } on TimeoutException catch (_) {
      print('❌ Location fetch timed out');
      if (mounted) {
        setState(() => _currentLocation = 'Location Timeout');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Location fetch timed out. Please try again.')),
        );
      }
    } catch (e) {
      print('❌ Error fetching location: $e');
      if (mounted) {
        setState(() => _currentLocation = 'Location Error');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching location: $e')),
        );
      }
    }
  }

  void _onNotificationTap() {
    Navigator.pushNamed(context, AppRoutes.notifications);
  }

  void _onSearchTap() {
    Navigator.pushNamed(context, '/search-flow-screen');
  }

  void _onRestaurantTap(RestaurantModel restaurant) {
    Navigator.pushNamed(
      context,
      '/restaurant-details',
      arguments: {
        'id': restaurant.id,
        'name': restaurant.name,
        'coverImage': restaurant.coverImage,
        'rating': restaurant.rating,
        'deliveryTime': restaurant.deliveryTime,
        'distance': restaurant.distance,
        'costForTwo': restaurant.costForTwo,
        'cuisines': restaurant.cuisines,
        'isPureVeg': restaurant.isPureVeg,
        'offer': restaurant.offer,
      },
    );
  }

  void _onRestaurantLongPress(RestaurantModel restaurant) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildQuickActionsSheet(restaurant),
    );
  }

  // Removed _getMockRestaurants

  List<RestaurantModel> get _filteredRestaurants {
    if (_selectedCategory == 'All') return _restaurants;
    return _restaurants
        .where((r) => r.cuisines.any((c) => c.contains(_selectedCategory)))
        .toList();
  }

  Widget _buildQuickActionsSheet(RestaurantModel restaurant) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: CustomIconWidget(
              iconName: 'favorite_border',
              color: theme.colorScheme.primary,
              size: 24,
            ),
            title: const Text('Add to Favorites'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${restaurant.name} added to favorites'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          ListTile(
            leading: CustomIconWidget(
              iconName: 'share',
              color: theme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            title: const Text('Share'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Share functionality coming soon'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
          ListTile(
            leading: CustomIconWidget(
              iconName: 'restaurant_menu',
              color: theme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            title: const Text('View Menu'),
            onTap: () {
              Navigator.pop(context);
              _onRestaurantTap(restaurant);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Get token from AuthBloc
    String? token;
    final authState = context.read<AuthBloc>().state;

    print('🔍 HomeDashboard - Auth State: ${authState.runtimeType}');

    if (authState is AuthAuthenticated) {
      token = authState.accessToken;
      print('✅ Token found: ${token.substring(0, 20)}...');
    } else {
      print('❌ User not authenticated! State: $authState');
      // If user is not authenticated, redirect to login
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, AppRoutes.phoneAuthentication);
      });
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return BlocProvider(
      create: (context) => HomeBloc()..add(LoadHomeData(token: token)),
      child: BlocConsumer<HomeBloc, HomeState>(
        listener: (context, state) {
          if (state is HomeError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is HomeLoaded) {
            _restaurants = state.homeData.restaurants;
            _categories = state.homeData.categories;
            _offers = state.homeData.offers;
          }

          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            body: SafeArea(
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                child: CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _StickyHeaderDelegate(
                        child: LocationHeaderWidget(
                          location: _currentLocation,
                          onLocationTap: _onLocationTap,
                          onNotificationTap: _onNotificationTap,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          const SizedBox(height: 16),
                          HeroBannerWidget(offers: _offers),
                          const SizedBox(height: 24),
                          CategoryChipsWidget(
                            selectedCategory: _selectedCategory,
                            onCategorySelected: _onCategorySelected,
                            categories: _categories,
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    state is HomeLoading && _restaurants.isEmpty
                        ? SliverFillRemaining(
                            child: _buildLoadingIndicator(),
                          )
                        : _filteredRestaurants.isEmpty
                            ? SliverFillRemaining(
                                child: _buildEmptyState(),
                              )
                            : SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    if (index < _filteredRestaurants.length) {
                                      return RestaurantCardWidget(
                                        restaurant: _filteredRestaurants[index],
                                        onTap: () => _onRestaurantTap(
                                            _filteredRestaurants[index]),
                                        onLongPress: () =>
                                            _onRestaurantLongPress(
                                                _filteredRestaurants[index]),
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  },
                                  childCount: _filteredRestaurants.length,
                                ),
                              ),
                  ],
                ),
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: _onSearchTap,
              child: CustomIconWidget(
                iconName: 'search',
                color: theme.colorScheme.onPrimary,
                size: 24,
              ),
            ),
            bottomNavigationBar: const CustomBottomBar(
              currentIndex: 0,
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'restaurant',
              color: theme.colorScheme.onSurfaceVariant,
              size: 80,
            ),
            const SizedBox(height: 24),
            Text(
              'No restaurants available',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Try exploring other areas or categories',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                setState(() => _selectedCategory = 'All');
              },
              child: const Text('Explore Other Areas'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _StickyHeaderDelegate({required this.child});

  @override
  double get minExtent => 64;

  @override
  double get maxExtent => 64;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(_StickyHeaderDelegate oldDelegate) {
    return true;
  }
}
