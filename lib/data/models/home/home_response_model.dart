class HomeResponseModel {
  final List<CategoryModel> categories;
  final List<RestaurantModel> restaurants;
  final List<OfferModel> offers;

  HomeResponseModel({
    required this.categories,
    required this.restaurants,
    required this.offers,
  });

  factory HomeResponseModel.fromJson(Map<String, dynamic> json) {
    return HomeResponseModel(
      categories: (json['categories'] as List?)
              ?.map((e) => CategoryModel.fromJson(e))
              .toList() ??
          [],
      restaurants: (json['restaurants'] as List?)
              ?.map((e) => RestaurantModel.fromJson(e))
              .toList() ??
          [],
      offers: (json['offers'] as List?)
              ?.map((e) => OfferModel.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class CategoryModel {
  final int id;
  final String name;
  final String? icon;
  final bool isActive;
  final int displayOrder;

  CategoryModel({
    required this.id,
    required this.name,
    this.icon,
    required this.isActive,
    required this.displayOrder,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      icon: json['icon'],
      isActive: json['is_active'] ?? true,
      displayOrder: json['display_order'] ?? 0,
    );
  }
}

class RestaurantModel {
  final int id;
  final String name;
  final String restaurantType;
  final String fssaiLicenseNumber;
  final String openingTime;
  final String closingTime;
  final String? description;
  final int? costForTwo;
  final bool isActive;
  final bool isOpen;
  final String averageRating;
  final String verificationStatus;
  final String createdAt;

  // Optional fields for UI (may not be in API response)
  final String? coverImage;
  final List<String> cuisines;
  final String? deliveryTime;
  final String? distance;
  final String? offer;
  final bool isPureVeg;

  RestaurantModel({
    required this.id,
    required this.name,
    required this.restaurantType,
    required this.fssaiLicenseNumber,
    required this.openingTime,
    required this.closingTime,
    this.description,
    this.costForTwo,
    required this.isActive,
    required this.isOpen,
    required this.averageRating,
    required this.verificationStatus,
    required this.createdAt,
    this.coverImage,
    this.cuisines = const [],
    this.deliveryTime,
    this.distance,
    this.offer,
    this.isPureVeg = false,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'] ?? 0,
      name: json['restaurant_name'] ?? '',
      restaurantType: json['restaurant_type'] ?? '',
      fssaiLicenseNumber: json['fssai_license_number'] ?? '',
      openingTime: json['opening_time'] ?? '',
      closingTime: json['closing_time'] ?? '',
      description: json['description'],
      costForTwo: json['cost_for_two'],
      isActive: json['is_active'] ?? true,
      isOpen: json['is_open'] ?? true,
      averageRating: json['average_rating']?.toString() ?? '0.00',
      verificationStatus: json['verification_status'] ?? 'pending',
      createdAt: json['created_at'] ?? '',
      coverImage: json['cover_image'],
      cuisines:
          (json['cuisines'] as List?)?.map((e) => e.toString()).toList() ?? [],
      deliveryTime: json['delivery_time'],
      distance: json['distance'],
      offer: json['offer'],
      isPureVeg: json['is_pure_veg'] ?? false,
    );
  }

  // Helper getter for rating as double
  double get rating => double.tryParse(averageRating) ?? 0.0;
}

class OfferModel {
  final int id;
  final String title;
  final String description;
  final String imageUrl;
  final String code;

  OfferModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.code,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['image_url'] ?? '',
      code: json['code'] ?? '',
    );
  }
}
