import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/delivery_partner_card_widget.dart';
import './widgets/order_timeline_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/bloc/order/order_bloc.dart';
import '../../../logic/bloc/order/order_event.dart';
import '../../../logic/bloc/order/order_state.dart';

class OrderTracking extends StatefulWidget {
  const OrderTracking({super.key});

  @override
  State<OrderTracking> createState() => _OrderTrackingState();
}

class _OrderTrackingState extends State<OrderTracking> {
  GoogleMapController? _mapController;
  Timer? _locationUpdateTimer;
  bool _isLoading = true;
  bool _trackingEnabled = true;
  int _currentStatusIndex = 2; // Out for Delivery
  bool _isInit = true;

  // Map markers
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  // Mock data for order tracking
  final Map<String, dynamic> _orderData = {
    "orderId": "#FE2024112701",
    "orderDate": DateTime.now().subtract(const Duration(minutes: 35)),
    "estimatedDelivery": DateTime.now().add(const Duration(minutes: 15)),
    "restaurant": {
      "name": "Spice Garden Restaurant",
      "image": "https://images.unsplash.com/photo-1552342294-b6cac11f3cec",
      "semanticLabel":
          "Modern restaurant interior with warm lighting and wooden tables",
      "location": const LatLng(28.6139, 77.2090),
    },
    "deliveryPartner": {
      "name": "Rajesh Kumar",
      "photo": "https://images.unsplash.com/photo-1616915939238-2a7a363d45c4",
      "semanticLabel":
          "Profile photo of delivery partner wearing red uniform and helmet",
      "rating": 4.8,
      "phone": "+91 98765 43210",
      "vehicleNumber": "DL 01 AB 1234",
      "currentLocation": const LatLng(28.6129, 77.2095),
    },
    "userAddress": {
      "label": "Home",
      "address": "A-123, Sector 15, Noida, Uttar Pradesh 201301",
      "location": const LatLng(28.6149, 77.2085),
    },
    "items": [
      {
        "name": "Paneer Butter Masala",
        "quantity": 2,
        "price": "\$12.99",
      },
      {
        "name": "Garlic Naan",
        "quantity": 4,
        "price": "\$3.99",
      },
      {
        "name": "Gulab Jamun",
        "quantity": 1,
        "price": "\$4.99",
      },
    ],
    "billAmount": {
      "subtotal": "\$34.96",
      "deliveryFee": "\$2.00",
      "taxes": "\$2.80",
      "total": "\$39.76",
    },
    "timeline": [
      {
        "status": "Order Confirmed",
        "description": "Your order has been confirmed by the restaurant",
        "timestamp": DateTime.now().subtract(const Duration(minutes: 35)),
        "completed": true,
      },
      {
        "status": "Preparing",
        "description": "Restaurant is preparing your delicious food",
        "timestamp": DateTime.now().subtract(const Duration(minutes: 25)),
        "completed": true,
      },
      {
        "status": "Out for Delivery",
        "description": "Your order is on the way",
        "timestamp": DateTime.now().subtract(const Duration(minutes: 10)),
        "completed": true,
      },
      {
        "status": "Delivered",
        "description": "Enjoy your meal!",
        "timestamp": null,
        "completed": false,
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _initializeMap();
    _startLocationUpdates();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args.containsKey('orderId')) {
        final orderId = args['orderId'] as int;
        context.read<OrderBloc>().add(TrackOrderEvent(orderId));
      } else {
        // Fallback for testing
        context.read<OrderBloc>().add(TrackOrderEvent(501));
      }
      _isInit = false;
    }
  }

  @override
  void dispose() {
    _locationUpdateTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _initializeMap() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _updateMapMarkers();
    _updateRoute();
    setState(() => _isLoading = false);
  }

  void _startLocationUpdates() {
    _locationUpdateTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_trackingEnabled && _currentStatusIndex == 2) {
        _updateDeliveryPartnerLocation();
      }
    });
  }

  void _updateDeliveryPartnerLocation() {
    // Simulate location update
    final currentLat =
        _orderData["deliveryPartner"]["currentLocation"].latitude;
    final currentLng =
        _orderData["deliveryPartner"]["currentLocation"].longitude;
    final targetLat = _orderData["userAddress"]["location"].latitude;
    final targetLng = _orderData["userAddress"]["location"].longitude;

    // Move slightly towards destination
    final newLat = currentLat + (targetLat - currentLat) * 0.1;
    final newLng = currentLng + (targetLng - currentLng) * 0.1;

    setState(() {
      _orderData["deliveryPartner"]["currentLocation"] = LatLng(newLat, newLng);
      _updateMapMarkers();
      _updateRoute();
    });
  }

  void _updateMapMarkers() {
    _markers.clear();

    // Restaurant marker
    _markers.add(
      Marker(
        markerId: const MarkerId('restaurant'),
        position: _orderData["restaurant"]["location"],
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: InfoWindow(
          title: _orderData["restaurant"]["name"],
          snippet: 'Restaurant',
        ),
      ),
    );

    // Delivery partner marker
    if (_currentStatusIndex >= 2) {
      _markers.add(
        Marker(
          markerId: const MarkerId('delivery_partner'),
          position: _orderData["deliveryPartner"]["currentLocation"],
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: InfoWindow(
            title: _orderData["deliveryPartner"]["name"],
            snippet: 'Delivery Partner',
          ),
        ),
      );
    }

    // User address marker
    _markers.add(
      Marker(
        markerId: const MarkerId('user_address'),
        position: _orderData["userAddress"]["location"],
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(
          title: _orderData["userAddress"]["label"],
          snippet: _orderData["userAddress"]["address"],
        ),
      ),
    );
  }

  void _updateRoute() {
    _polylines.clear();

    if (_currentStatusIndex >= 2) {
      final points = <LatLng>[
        _orderData["deliveryPartner"]["currentLocation"],
        _orderData["userAddress"]["location"],
      ];

      _polylines.add(
        Polyline(
          polylineId: const PolylineId('delivery_route'),
          points: points,
          color: Theme.of(context).colorScheme.primary,
          width: 4,
          patterns: [PatternItem.dash(20), PatternItem.gap(10)],
        ),
      );
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _fitMapBounds();
  }

  void _fitMapBounds() {
    if (_mapController == null) return;

    final bounds = LatLngBounds(
      southwest: LatLng(
        [
          _orderData["restaurant"]["location"].latitude,
          _orderData["deliveryPartner"]["currentLocation"].latitude,
          _orderData["userAddress"]["location"].latitude,
        ].reduce((a, b) => a < b ? a : b),
        [
          _orderData["restaurant"]["location"].longitude,
          _orderData["deliveryPartner"]["currentLocation"].longitude,
          _orderData["userAddress"]["location"].longitude,
        ].reduce((a, b) => a < b ? a : b),
      ),
      northeast: LatLng(
        [
          _orderData["restaurant"]["location"].latitude,
          _orderData["deliveryPartner"]["currentLocation"].latitude,
          _orderData["userAddress"]["location"].latitude,
        ].reduce((a, b) => a > b ? a : b),
        [
          _orderData["restaurant"]["location"].longitude,
          _orderData["deliveryPartner"]["currentLocation"].longitude,
          _orderData["userAddress"]["location"].longitude,
        ].reduce((a, b) => a > b ? a : b),
      ),
    );

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100),
    );
  }

  String _getEstimatedTime() {
    final estimated = _orderData["estimatedDelivery"];
    if (estimated is String && estimated.contains('min')) return estimated;
    if (estimated is DateTime) {
      final now = DateTime.now();
      final difference = estimated.difference(now);
      if (difference.isNegative) return "Arriving soon";
      final minutes = difference.inMinutes;
      return "$minutes min";
    } else if (estimated is String) {
      // Try to parse
      try {
        final date = DateTime.parse(estimated);
        final now = DateTime.now();
        final difference = date.difference(now);
        if (difference.isNegative) return "Arriving soon";
        final minutes = difference.inMinutes;
        return "$minutes min";
      } catch (e) {
        return estimated; // Return as is if not parseable
      }
    }
    return "Unknown";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderTrackingState) {
          setState(() {
            _isLoading = false;
            final data = state.trackData;
            _orderData['orderId'] = '#${data.orderId}';
            _orderData['statusTitle'] = data.statusTitle;
            _orderData['statusDescription'] = data.statusDescription;
            _orderData['progressPercentage'] = data.progressPercentage;
            _orderData['estimatedDelivery'] = data.estimatedArrivalTime;

            // Update timeline
            _orderData['timeline'] = data.timeline
                .map((item) => {
                      "status": item.title,
                      "description": item.subtitle,
                      "timestamp": item.time,
                      "completed": item.isCompleted,
                    })
                .toList();

            // Update current status index
            _currentStatusIndex =
                data.timeline.indexWhere((item) => item.isCurrent);
            if (_currentStatusIndex == -1) _currentStatusIndex = 0;

            // Update delivery partner
            if (data.deliveryPartner != null) {
              _orderData['deliveryPartner']['name'] =
                  data.deliveryPartner!.name;
              _orderData['deliveryPartner']['phone'] =
                  data.deliveryPartner!.phone;
              _orderData['deliveryPartner']['rating'] =
                  data.deliveryPartner!.rating;
            }

            // Update items
            _orderData['items'] = data.items
                .map((item) => {
                      "name": item.name,
                      "quantity": item.quantity,
                      "price": "\$${item.price}",
                    })
                .toList();
          });
          _updateMapMarkers();
          _updateRoute();
        } else if (state is OrderError) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: CustomAppBar(
            variant: CustomAppBarVariant.standard,
            title: "Track Order",
            centerTitle: true,
            actions: [
              IconButton(
                icon: CustomIconWidget(
                  iconName: _trackingEnabled
                      ? 'notifications_active'
                      : 'notifications_off',
                  color: theme.colorScheme.onSurface,
                  size: 24,
                ),
                onPressed: () {
                  setState(() => _trackingEnabled = !_trackingEnabled);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        _trackingEnabled
                            ? 'Order tracking notifications enabled'
                            : 'Order tracking notifications disabled',
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                tooltip: _trackingEnabled
                    ? 'Disable notifications'
                    : 'Enable notifications',
              ),
            ],
          ),
          body: _isLoading
              ? Center(
                  child: CircularProgressIndicator(
                    color: theme.colorScheme.primary,
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Map Section
                      _buildMapSection(theme),

                      // Order Info Header (Premium Flow)
                      _buildOrderInfoHeader(theme),

                      // Delivery Partner Card
                      if (_currentStatusIndex >= 2 &&
                          _orderData["deliveryPartner"] != null &&
                          _orderData["deliveryPartner"]["name"] != null)
                        DeliveryPartnerCardWidget(
                          partnerData: _orderData["deliveryPartner"],
                          onCallPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Calling delivery partner...'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                          onMessagePressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Opening chat with delivery partner...'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                        ),

                      // Order Timeline
                      OrderTimelineWidget(
                        timeline: (_orderData["timeline"] as List)
                            .cast<Map<String, dynamic>>(),
                        currentIndex: _currentStatusIndex,
                      ),

                      // Order Details Button
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              '/order-details',
                              arguments: {
                                'id': _orderData['orderId'],
                                'restaurantName': _orderData['restaurant']
                                        ['name'] ??
                                    'Restaurant',
                                'restaurantAddress':
                                    'Location coordinates: ${_orderData['restaurant']['location'].toString()}', // Mock address
                                'restaurantImage': _orderData['restaurant']
                                    ['image'],
                                'orderDate':
                                    _orderData['orderDate'] ?? DateTime.now(),
                                'status': _orderData['timeline']
                                    [_currentStatusIndex]['status'],
                                'totalAmount': double.parse(
                                    (_orderData['billAmount']['total'] ?? '0')
                                        .replaceAll(RegExp(r'[^0-9.]'), '')),
                                'items': _orderData['items'],
                              },
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(
                                color: theme.colorScheme.outline
                                    .withValues(alpha: 0.3)),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('View Order Details',
                                  style: theme.textTheme.titleMedium),
                              const SizedBox(width: 8),
                              Icon(Icons.arrow_forward_ios,
                                  size: 16, color: theme.colorScheme.onSurface),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
          bottomNavigationBar: CustomBottomBar(
            currentIndex: 2,
            onTap: (index) {
              if (index == 0) {
                Navigator.pushReplacementNamed(context, '/home-dashboard');
              } else if (index == 2) {
                Navigator.pushReplacementNamed(context, '/order-history');
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildMapSection(ThemeData theme) {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.08),
            offset: const Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _orderData["deliveryPartner"]["currentLocation"],
              zoom: 14,
            ),
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: false,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.shadow.withValues(alpha: 0.16),
                    offset: const Offset(0, 4),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: 'access_time',
                    color: theme.colorScheme.onPrimary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getEstimatedTime(),
                    style: theme.textTheme.titleMedium!.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 16,
            right: 16,
            child: FloatingActionButton.small(
              onPressed: _fitMapBounds,
              backgroundColor: theme.colorScheme.surface,
              child: CustomIconWidget(
                iconName: 'my_location',
                color: theme.colorScheme.primary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInfoHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _orderData["statusTitle"] ??
                          'Order ${_orderData["orderId"]}',
                      style: theme.textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _orderData["statusDescription"] ??
                          _orderData["timeline"][_currentStatusIndex]["status"],
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  _getEstimatedTime().contains('Arriving')
                      ? _getEstimatedTime()
                      : 'Arriving in ${_getEstimatedTime()}',
                  style: theme.textTheme.labelMedium!.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress Bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_orderData["progressPercentage"] ?? 0) / 100,
                  backgroundColor:
                      theme.colorScheme.primary.withValues(alpha: 0.1),
                  valueColor:
                      AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_orderData["progressPercentage"] ?? 0}% Complete',
                style: theme.textTheme.labelSmall!.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
