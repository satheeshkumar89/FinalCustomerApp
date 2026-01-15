class CustomerModel {
  final int id;
  final String? fullName;
  final String? email;
  final String phoneNumber;
  final String? profilePhoto;
  final bool isActive;
  final String createdAt;

  CustomerModel({
    required this.id,
    this.fullName,
    this.email,
    required this.phoneNumber,
    this.profilePhoto,
    required this.isActive,
    required this.createdAt,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'] ?? 0,
      fullName: json['full_name'],
      email: json['email'],
      phoneNumber: json['phone_number'] ?? '',
      profilePhoto: json['profile_photo'],
      isActive: json['is_active'] ?? false,
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone_number': phoneNumber,
      'profile_photo': profilePhoto,
      'is_active': isActive,
      'created_at': createdAt,
    };
  }
}
