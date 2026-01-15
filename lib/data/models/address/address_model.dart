class AddressModel {
  final int? id;
  final int? customerId;
  final double latitude;
  final double longitude;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String pincode;
  final String? landmark;
  final String addressType;
  final bool isDefault;

  AddressModel({
    this.id,
    this.customerId,
    required this.latitude,
    required this.longitude,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.pincode,
    this.landmark,
    required this.addressType,
    required this.isDefault,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'],
      customerId: json['customer_id'],
      latitude: double.tryParse(json['latitude'].toString()) ?? 0.0,
      longitude: double.tryParse(json['longitude'].toString()) ?? 0.0,
      addressLine1: json['address_line_1'] ?? '',
      addressLine2: json['address_line_2'],
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
      landmark: json['landmark'],
      addressType: json['address_type'] ?? 'home',
      isDefault: json['is_default'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'address_line_1': addressLine1,
      'address_line_2': (addressLine2?.isEmpty ?? true) ? null : addressLine2,
      'city': city,
      'state': state,
      'pincode': pincode,
      'landmark': (landmark?.isEmpty ?? true) ? null : landmark,
      'address_type': addressType.toLowerCase(),
      'is_default': isDefault,
    };
  }
}
