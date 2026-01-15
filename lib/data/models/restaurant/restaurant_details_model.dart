class RestaurantDetailsModel {
  final int id;
  final String restaurantName;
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
  final RestaurantAddress? address;
  final List<String> cuisines;
  final List<RestaurantMenuItem> menu;
  final List<RestaurantReview> reviews;

  RestaurantDetailsModel({
    required this.id,
    required this.restaurantName,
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
    this.address,
    this.cuisines = const [],
    this.menu = const [],
    this.reviews = const [],
  });

  factory RestaurantDetailsModel.fromJson(Map<String, dynamic> json) {
    return RestaurantDetailsModel(
      id: json['id'] ?? 0,
      restaurantName: json['restaurant_name'] ?? '',
      restaurantType: json['restaurant_type'] ?? '',
      fssaiLicenseNumber: json['fssai_license_number']?.toString() ?? '',
      openingTime: json['opening_time'] ?? '',
      closingTime: json['closing_time'] ?? '',
      description: json['description'],
      costForTwo: json['cost_for_two'],
      isActive: json['is_active'] ?? true,
      isOpen: json['is_open'] ?? true,
      averageRating: json['average_rating']?.toString() ?? '0.00',
      verificationStatus: json['verification_status'] ?? 'pending',
      createdAt: json['created_at'] ?? '',
      address: json['address'] != null
          ? RestaurantAddress.fromJson(json['address'])
          : null,
      cuisines: (json['cuisines'] as List?)?.map((e) {
            if (e is Map<String, dynamic>) {
              return e['name']?.toString() ?? '';
            }
            return e.toString();
          }).toList() ??
          [],
      menu: (json['menu'] as List?)
              ?.map((e) => RestaurantMenuItem.fromJson(e))
              .toList() ??
          [],
      reviews: (json['reviews'] as List?)
              ?.map((e) => RestaurantReview.fromJson(e))
              .toList() ??
          [],
    );
  }

  // Helper getter for rating as double
  double get rating => double.tryParse(averageRating) ?? 0.0;

  // Helper getter for review count
  int get reviewCount => reviews.length;

  // Helper getter for image URL (can be added later)
  String get imageUrl => '';
}

class RestaurantAddress {
  final String street;
  final String city;
  final String state;
  final String zipCode;

  RestaurantAddress({
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
  });

  factory RestaurantAddress.fromJson(Map<String, dynamic> json) {
    String streetAddress = json['address_line_1'] ?? '';
    if (json['address_line_2'] != null &&
        json['address_line_2'].toString().isNotEmpty) {
      streetAddress += ', ${json['address_line_2']}';
    }

    return RestaurantAddress(
      street: streetAddress.isNotEmpty ? streetAddress : (json['street'] ?? ''),
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      zipCode: (json['pincode'] ?? json['zip_code'])?.toString() ?? '',
    );
  }
}

class MenuCategory {
  final int id;
  final String name;
  final String? icon;
  final bool isActive;
  final int displayOrder;

  MenuCategory({
    required this.id,
    required this.name,
    this.icon,
    required this.isActive,
    required this.displayOrder,
  });

  factory MenuCategory.fromJson(Map<String, dynamic> json) {
    return MenuCategory(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      icon: json['icon'],
      isActive: json['is_active'] ?? true,
      displayOrder: json['display_order'] ?? 0,
    );
  }
}

class RestaurantMenuItem {
  final int id;
  final String name;
  final String? description;
  final String price;
  final String discountPrice;
  final String? imageUrl;
  final int categoryId;
  final MenuCategory category;
  final bool isVegetarian;
  final bool isAvailable;
  final bool isBestseller;
  final String rating;
  final String? preparationTime;
  final String createdAt;

  RestaurantMenuItem({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.discountPrice,
    this.imageUrl,
    required this.categoryId,
    required this.category,
    required this.isVegetarian,
    required this.isAvailable,
    required this.isBestseller,
    required this.rating,
    this.preparationTime,
    required this.createdAt,
  });

  factory RestaurantMenuItem.fromJson(Map<String, dynamic> json) {
    return RestaurantMenuItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      price: json['price']?.toString() ?? '0.00',
      discountPrice: json['discount_price']?.toString() ?? '0.00',
      imageUrl: json['image_url'],
      categoryId: json['category_id'] ?? 0,
      category: MenuCategory.fromJson(json['category'] ?? {}),
      isVegetarian: json['is_vegetarian'] ?? false,
      isAvailable: json['is_available'] ?? true,
      isBestseller: json['is_bestseller'] ?? false,
      rating: json['rating']?.toString() ?? '0.00',
      preparationTime: json['preparation_time']?.toString(),
      createdAt: json['created_at'] ?? '',
    );
  }

  // Helper getter for price as double
  double get priceValue => double.tryParse(price) ?? 0.0;

  // Helper getter for discount price as double
  double get discountPriceValue => double.tryParse(discountPrice) ?? 0.0;

  // Helper getter for final price (with discount if available)
  double get finalPrice =>
      discountPriceValue > 0 ? discountPriceValue : priceValue;

  // Helper getter to check if item has discount
  bool get hasDiscount =>
      discountPriceValue > 0 && discountPriceValue < priceValue;
}

class RestaurantReview {
  final int id;
  final String userName;
  final double rating;
  final String comment;
  final String date;

  RestaurantReview({
    required this.id,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.date,
  });

  factory RestaurantReview.fromJson(Map<String, dynamic> json) {
    return RestaurantReview(
      id: json['id'] ?? 0,
      userName: json['user_name'] ?? 'Anonymous',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      comment: json['comment'] ?? '',
      date: json['date'] ?? '',
    );
  }
}
