import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/floating_cart_summary_widget.dart';
import './widgets/menu_category_widget.dart';
import './widgets/restaurant_header_widget.dart';
import './widgets/restaurant_info_card_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/bloc/cart/cart_bloc.dart';
import '../../../logic/bloc/cart/cart_event.dart';
import '../../../logic/bloc/cart/cart_state.dart';
import '../../../data/models/cart/cart_item_model.dart';
import '../../../logic/bloc/restaurant/restaurant_bloc.dart';
import '../../../logic/bloc/restaurant/restaurant_event.dart';
import '../../../logic/bloc/restaurant/restaurant_state.dart';
import '../../../logic/bloc/auth/auth_bloc.dart';
import '../../../logic/bloc/auth/auth_state.dart';

class RestaurantDetails extends StatefulWidget {
  const RestaurantDetails({super.key});

  @override
  State<RestaurantDetails> createState() => _RestaurantDetailsState();
}

class _RestaurantDetailsState extends State<RestaurantDetails>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  final TextEditingController _searchController = TextEditingController();

  bool _isSearching = false;
  bool _showStickyHeader = false;

  bool _isVegOnly = false;
  String _searchQuery = '';

  // Cart state
  final Map<String, int> _cartItems = {};
  double _cartTotal = 0.0;
  bool _isLoading = true;

  // Restaurant data
  Map<String, dynamic> _restaurantData = {};
  List<Map<String, dynamic>> _menuCategories = [];
  List<Map<String, dynamic>> _reviewsData = [];

  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.offset > 200 && !_showStickyHeader) {
      setState(() => _showStickyHeader = true);
    } else if (_scrollController.offset <= 200 && _showStickyHeader) {
      setState(() => _showStickyHeader = false);
    }
  }

  void _addToCart(Map<String, dynamic> item) {
    final restaurantId = int.tryParse(_restaurantData["id"].toString()) ?? 1;
    final menuItemId = int.tryParse(item["id"].toString()) ?? 0;

    final cartItem = CartItemModel(
      menuItemId: menuItemId,
      quantity: 1, // Default to adding 1
      restaurantId: restaurantId,
    );

    final authState = context.read<AuthBloc>().state;
    print("DEBUG: AuthState in _addToCart: $authState");
    String? token;
    if (authState is AuthAuthenticated) {
      token = authState.accessToken;
      print("DEBUG: Token found: ${token.substring(0, 10)}...");
    } else {
      print("DEBUG: Token is null or AuthState is not Authenticated");
    }

    context.read<CartBloc>().add(AddToCartEvent(cartItem, token: token));

    setState(() {
      final itemId = item["id"] as String;
      _cartItems[itemId] = (_cartItems[itemId] ?? 0) + 1;
      _calculateCartTotal();
    });
  }

  void _removeFromCart(String itemId) {
    setState(() {
      if (_cartItems.containsKey(itemId)) {
        if (_cartItems[itemId]! > 1) {
          _cartItems[itemId] = _cartItems[itemId]! - 1;
        } else {
          _cartItems.remove(itemId);
        }
        _calculateCartTotal();
      }
    });
  }

  void _calculateCartTotal() {
    double total = 0.0;
    _cartItems.forEach((itemId, quantity) {
      final item = _findItemById(itemId);
      if (item != null) {
        final priceStr =
            (item["price"] as String).replaceAll(RegExp(r'[^0-9.]'), '');
        final price = double.tryParse(priceStr) ?? 0.0;
        total += price * quantity;
      }
    });
    _cartTotal = total;
  }

  Map<String, dynamic>? _findItemById(String itemId) {
    for (var category in _menuCategories) {
      final items = category["items"] as List;
      for (var item in items) {
        if ((item as Map<String, dynamic>)["id"] == itemId) {
          return item;
        }
      }
    }
    return null;
  }

  int _getTotalCartItems() {
    return _cartItems.values.fold(0, (sum, quantity) => sum + quantity);
  }

  List<Map<String, dynamic>> _getFilteredCategories() {
    if (!_isVegOnly && _searchQuery.isEmpty) {
      return _menuCategories;
    }

    return _menuCategories.map((category) {
      final items = (category["items"] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .where((item) {
        final matchesVeg = !_isVegOnly || (item["isVeg"] as bool);
        final matchesSearch = _searchQuery.isEmpty ||
            (item["name"] as String)
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            (item["description"] as String)
                .toLowerCase()
                .contains(_searchQuery.toLowerCase());
        return matchesVeg && matchesSearch;
      }).toList();

      return {
        ...category,
        "items": items,
      };
    }).where((category) {
      return (category["items"] as List).isNotEmpty;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredCategories = _getFilteredCategories();

    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final restaurantId = args?['id'] ?? 1;

    return BlocProvider(
      create: (context) {
        final authState = context.read<AuthBloc>().state;
        String? token;
        if (authState is AuthAuthenticated) {
          token = authState.accessToken;
        }

        return RestaurantBloc()
          ..add(LoadRestaurantDetails(restaurantId, token: token));
      },
      child: MultiBlocListener(
        listeners: [
          BlocListener<CartBloc, CartState>(
            listener: (context, state) {
              if (state is CartItemAdded) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Item added to cart successfully'),
                    duration: Duration(seconds: 1),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } else if (state is CartError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          ),
          BlocListener<RestaurantBloc, RestaurantState>(
            listener: (context, state) {
              if (state is RestaurantLoaded) {
                setState(() {
                  _isLoading = false;
                  _errorMessage = '';
                  _restaurantData = {
                    "id": state.restaurant.id.toString(),
                    "name": state.restaurant.restaurantName,
                    "coverImage": state.restaurant.imageUrl.isNotEmpty
                        ? state.restaurant.imageUrl
                        : "",
                    "semanticLabel": "Restaurant image",
                    "rating": state.restaurant.rating,
                    "totalRatings": state.restaurant.reviewCount,
                    "deliveryTime": "30-35 mins",
                    "distance": "2.5 km",
                    "offer": "50% off up to ₹100",
                    "cuisines": state.restaurant.cuisines,
                    "isVeg": false,
                    "isPureVeg": false,
                    "costForTwo": state.restaurant.costForTwo != null
                        ? "₹${state.restaurant.costForTwo} for two"
                        : "N/A",
                    "address": state.restaurant.address != null
                        ? "${state.restaurant.address!.street}, ${state.restaurant.address!.city}"
                        : "Address not available",
                    "phone": "+91 98765 43210",
                    "timings":
                        "${state.restaurant.openingTime} - ${state.restaurant.closingTime}",
                    "description": state.restaurant.description ??
                        "No description available",
                  };

                  final Map<String, List<Map<String, dynamic>>> groupedItems =
                      {};
                  for (var item in state.restaurant.menu) {
                    final categoryName = item.category.name;
                    if (!groupedItems.containsKey(categoryName)) {
                      groupedItems[categoryName] = [];
                    }
                    groupedItems[categoryName]!.add({
                      "id": item.id.toString(),
                      "name": item.name,
                      "description": item.description ?? '',
                      "price": "₹${item.finalPrice}",
                      "image": item.imageUrl ?? '',
                      "semanticLabel": item.name,
                      "isVeg": item.isVegetarian,
                      "isBestseller": item.isBestseller,
                      "rating": double.tryParse(item.rating) ?? 0.0,
                      "customizable": false,
                    });
                  }

                  _menuCategories = groupedItems.entries.map((entry) {
                    return {
                      "id": "cat_${entry.key}",
                      "name": entry.key,
                      "itemCount": entry.value.length,
                      "items": entry.value,
                    };
                  }).toList();

                  _reviewsData = state.restaurant.reviews.map((review) {
                    return {
                      "id": review.id.toString(),
                      "userName": review.userName,
                      "userAvatar":
                          "https://img.rocket.new/generatedImages/rocket_gen_img_1e20f0ace-1763299053725.png",
                      "avatarSemanticLabel": "User avatar",
                      "rating": review.rating,
                      "date": review.date,
                      "comment": review.comment,
                      "images": [],
                    };
                  }).toList();
                });
              } else if (state is RestaurantError) {
                setState(() {
                  _isLoading = false;
                  _errorMessage = state.message;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              }
            },
          ),
        ],
        child: Scaffold(
          body: _isLoading
              ? Center(
                  child: CircularProgressIndicator(
                      color: theme.colorScheme.primary))
              : _restaurantData.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _errorMessage.isNotEmpty
                                ? _errorMessage
                                : "Unable to load restaurant details",
                            style: theme.textTheme.bodyLarge,
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 2.h),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _isLoading = true;
                                _errorMessage = '';
                              });
                              context.read<RestaurantBloc>().add(
                                  LoadRestaurantDetails(int.tryParse(
                                          args?['id']?.toString() ?? '1') ??
                                      1));
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : Stack(
                      children: [
                        NestedScrollView(
                          controller: _scrollController,
                          headerSliverBuilder: (context, innerBoxIsScrolled) {
                            return [
                              SliverAppBar(
                                expandedHeight: 40.h,
                                pinned: false,
                                backgroundColor: Colors.transparent,
                                leading: IconButton(
                                  icon: Container(
                                    padding: EdgeInsets.all(2.w),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.black.withValues(alpha: 0.3),
                                      shape: BoxShape.circle,
                                    ),
                                    child: CustomIconWidget(
                                      iconName: 'arrow_back_ios_new',
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                ),
                                actions: [
                                  IconButton(
                                    icon: Container(
                                      padding: EdgeInsets.all(2.w),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.black.withValues(alpha: 0.3),
                                        shape: BoxShape.circle,
                                      ),
                                      child: CustomIconWidget(
                                        iconName: 'search',
                                        size: 20,
                                        color: Colors.white,
                                      ),
                                    ),
                                    onPressed: () {
                                      setState(
                                          () => _isSearching = !_isSearching);
                                    },
                                  ),
                                  IconButton(
                                    icon: Container(
                                      padding: EdgeInsets.all(2.w),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.black.withValues(alpha: 0.3),
                                        shape: BoxShape.circle,
                                      ),
                                      child: CustomIconWidget(
                                        iconName: 'favorite_border',
                                        size: 20,
                                        color: Colors.white,
                                      ),
                                    ),
                                    onPressed: () {},
                                  ),
                                  IconButton(
                                    icon: Container(
                                      padding: EdgeInsets.all(2.w),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.black.withValues(alpha: 0.3),
                                        shape: BoxShape.circle,
                                      ),
                                      child: CustomIconWidget(
                                        iconName: 'share',
                                        size: 20,
                                        color: Colors.white,
                                      ),
                                    ),
                                    onPressed: () {},
                                  ),
                                  SizedBox(width: 2.w),
                                ],
                                flexibleSpace: FlexibleSpaceBar(
                                  background: RestaurantHeaderWidget(
                                    restaurantData: _restaurantData,
                                  ),
                                ),
                              ),
                              SliverToBoxAdapter(
                                child: RestaurantInfoCardWidget(
                                  restaurantData: _restaurantData,
                                ),
                              ),
                              if (_isSearching)
                                SliverToBoxAdapter(
                                  child: Container(
                                    padding: EdgeInsets.all(4.w),
                                    child: TextField(
                                      controller: _searchController,
                                      autofocus: true,
                                      onChanged: (value) {
                                        setState(() => _searchQuery = value);
                                      },
                                      decoration: InputDecoration(
                                        hintText: 'Search for dishes...',
                                        prefixIcon: CustomIconWidget(
                                          iconName: 'search',
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                          size: 20,
                                        ),
                                        suffixIcon: _searchQuery.isNotEmpty
                                            ? IconButton(
                                                icon: CustomIconWidget(
                                                  iconName: 'clear',
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant,
                                                  size: 20,
                                                ),
                                                onPressed: () {
                                                  _searchController.clear();
                                                  setState(
                                                      () => _searchQuery = '');
                                                },
                                              )
                                            : null,
                                        filled: true,
                                        fillColor: theme.colorScheme.surface,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: BorderSide(
                                            color: theme.colorScheme.outline
                                                .withValues(alpha: 0.2),
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: BorderSide(
                                            color: theme.colorScheme.outline
                                                .withValues(alpha: 0.2),
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: BorderSide(
                                            color: theme.colorScheme.primary,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              SliverPersistentHeader(
                                pinned: true,
                                delegate: _StickyTabBarDelegate(
                                  TabBar(
                                    controller: _tabController,
                                    tabs: const [
                                      Tab(text: 'Menu'),
                                      Tab(text: 'Reviews'),
                                      Tab(text: 'Info'),
                                    ],
                                  ),
                                  theme,
                                ),
                              ),
                            ];
                          },
                          body: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildMenuTab(filteredCategories, theme),
                              _buildReviewsTab(theme),
                              _buildInfoTab(theme),
                            ],
                          ),
                        ),
                        if (_showStickyHeader)
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: theme.scaffoldBackgroundColor,
                                boxShadow: [
                                  BoxShadow(
                                    color: theme.colorScheme.shadow
                                        .withValues(alpha: 0.08),
                                    offset: const Offset(0, 2),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: SafeArea(
                                bottom: false,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      height: kToolbarHeight,
                                      child: Row(
                                        children: [
                                          IconButton(
                                            icon: CustomIconWidget(
                                              iconName: 'arrow_back_ios_new',
                                              size: 20,
                                              color:
                                                  theme.colorScheme.onSurface,
                                            ),
                                            onPressed: () =>
                                                Navigator.pop(context),
                                          ),
                                          Expanded(
                                            child: Text(
                                              _restaurantData["name"] as String,
                                              style: theme.textTheme.titleLarge,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          IconButton(
                                            icon: CustomIconWidget(
                                              iconName: 'search',
                                              size: 20,
                                              color:
                                                  theme.colorScheme.onSurface,
                                            ),
                                            onPressed: () {
                                              setState(() =>
                                                  _isSearching = !_isSearching);
                                            },
                                          ),
                                          IconButton(
                                            icon: CustomIconWidget(
                                              iconName: 'favorite_border',
                                              size: 20,
                                              color:
                                                  theme.colorScheme.onSurface,
                                            ),
                                            onPressed: () {},
                                          ),
                                          SizedBox(width: 2.w),
                                        ],
                                      ),
                                    ),
                                    TabBar(
                                      controller: _tabController,
                                      tabs: const [
                                        Tab(text: 'Menu'),
                                        Tab(text: 'Reviews'),
                                        Tab(text: 'Info'),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (_cartItems.isNotEmpty)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: FloatingCartSummaryWidget(
                              itemCount: _getTotalCartItems(),
                              total: _cartTotal,
                              onViewCart: () {
                                Navigator.pushNamed(context, '/shopping-cart');
                              },
                            ),
                          ),
                      ],
                    ),
        ),
      ),
    );
  }

  Widget _buildMenuTab(List<Map<String, dynamic>> categories, ThemeData theme) {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(seconds: 1));
        setState(() {});
      },
      child: Column(
        children: [
          // Veg filter toggle
          Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Pure Veg',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Switch(
                  value: _isVegOnly,
                  onChanged: (value) {
                    setState(() => _isVegOnly = value);
                  },
                ),
              ],
            ),
          ),

          // Menu categories
          Expanded(
            child: categories.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'search_off',
                          size: 64,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'No items found',
                          style: theme.textTheme.titleMedium,
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          'Try adjusting your filters',
                          style: theme.textTheme.bodyMedium!.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.only(
                      bottom: _cartItems.isNotEmpty ? 12.h : 2.h,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return MenuCategoryWidget(
                        category: category,
                        cartItems: _cartItems,
                        onAddToCart: _addToCart,
                        onRemoveFromCart: _removeFromCart,
                        onItemTap: (item) {
                          // Open bottom sheet for item details
                          // showModalBottomSheet(
                          //   context: context,
                          //   isScrollControlled: true,
                          //   backgroundColor: Colors.transparent,
                          //   builder: (context) => _buildItemBottomSheet(
                          //     item,
                          //     theme,
                          //   ),
                          // );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Item details not available')),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsTab(ThemeData theme) {
    return ListView(
      padding: EdgeInsets.all(4.w),
      children: [
        // Overall rating summary
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        _restaurantData["rating"].toString(),
                        style: theme.textTheme.displaySmall!.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      CustomIconWidget(
                        iconName: 'star',
                        color: Colors.amber,
                        size: 32,
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    '${_restaurantData["totalRatings"]} ratings',
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        SizedBox(height: 3.h),

        // Reviews list
        ..._reviewsData.map((review) {
          return Container(
            margin: EdgeInsets.only(bottom: 3.h),
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: CustomImageWidget(
                        imageUrl: review["userAvatar"] as String,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        semanticLabel: review["avatarSemanticLabel"] as String,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            review["userName"] as String,
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            review["date"] as String,
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.w,
                        vertical: 0.5.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            review["rating"].toString(),
                            style: theme.textTheme.labelMedium!.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 1.w),
                          CustomIconWidget(
                            iconName: 'star',
                            color: Colors.white,
                            size: 12,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  review["comment"] as String,
                  style: theme.textTheme.bodyMedium,
                ),
                if ((review["images"] as List).isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  SizedBox(
                    height: 20.h,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: (review["images"] as List).length,
                      separatorBuilder: (context, index) =>
                          SizedBox(width: 2.w),
                      itemBuilder: (context, index) {
                        final image = (review["images"] as List)[index] as Map;
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CustomImageWidget(
                            imageUrl: image["url"] as String,
                            width: 30.w,
                            height: 20.h,
                            fit: BoxFit.cover,
                            semanticLabel: image["semanticLabel"] as String,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildInfoTab(ThemeData theme) {
    return ListView(
      padding: EdgeInsets.all(4.w),
      children: [
        // About section
        _buildInfoSection(
          theme,
          'About',
          [
            _buildInfoRow(
              theme,
              'description',
              _restaurantData["description"] as String,
            ),
          ],
        ),

        SizedBox(height: 3.h),

        // Cuisines section
        _buildInfoSection(
          theme,
          'Cuisines',
          [
            Wrap(
              spacing: 2.w,
              runSpacing: 1.h,
              children: (_restaurantData["cuisines"] as List<dynamic>)
                  .cast<String>()
                  .map((cuisine) {
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 3.w,
                    vertical: 1.h,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    cuisine,
                    style: theme.textTheme.labelMedium!.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),

        SizedBox(height: 3.h),

        // Contact section
        _buildInfoSection(
          theme,
          'Contact',
          [
            _buildInfoRow(
              theme,
              'location_on',
              _restaurantData["address"] as String,
            ),
            SizedBox(height: 2.h),
            _buildInfoRow(
              theme,
              'phone',
              _restaurantData["phone"] as String,
            ),
          ],
        ),

        SizedBox(height: 3.h),

        // Timings section
        _buildInfoSection(
          theme,
          'Timings',
          [
            _buildInfoRow(
              theme,
              'schedule',
              _restaurantData["timings"] as String,
            ),
          ],
        ),

        SizedBox(height: 3.h),

        // Cost section
        _buildInfoSection(
          theme,
          'Cost for Two',
          [
            Text(
              _restaurantData["costForTwo"] as String,
              style: theme.textTheme.titleLarge!.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoSection(
    ThemeData theme,
    String title,
    List<Widget> children,
  ) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleLarge,
          ),
          SizedBox(height: 2.h),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(ThemeData theme, String iconName, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomIconWidget(
          iconName: iconName,
          size: 20,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final ThemeData theme;

  _StickyTabBarDelegate(this.tabBar, this.theme);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: theme.scaffoldBackgroundColor,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) {
    return true;
  }
}
