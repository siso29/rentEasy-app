/// Typed DTO models matching the NestJS `rentsafe-api` REST contract.
class RentSafeApiUser {
  const RentSafeApiUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.phone,
  });

  final String id;
  final String fullName;
  final String email;
  final String role;
  final String? phone;

  factory RentSafeApiUser.fromJson(Map<String, dynamic> json) {
    return RentSafeApiUser(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      phone: json['phone'] as String?,
    );
  }
}

class RentSafeAuthResponse {
  const RentSafeAuthResponse({
    required this.user,
    required this.accessToken,
  });

  final RentSafeApiUser user;
  final String accessToken;

  factory RentSafeAuthResponse.fromJson(Map<String, dynamic> json) {
    return RentSafeAuthResponse(
      user: RentSafeApiUser.fromJson(json['user'] as Map<String, dynamic>),
      accessToken: json['accessToken'] as String,
    );
  }
}

class RentSafeApiProperty {
  const RentSafeApiProperty({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.propertyType,
    required this.monthlyRent,
    required this.city,
    required this.area,
    required this.bedrooms,
    required this.bathrooms,
    required this.status,
    required this.imageStorageKeys,
  });

  final String id;
  final String ownerId;
  final String title;
  final String description;
  final String propertyType;
  final double monthlyRent;
  final String city;
  final String area;
  final int bedrooms;
  final int bathrooms;
  final String status;
  final List<String> imageStorageKeys;

  factory RentSafeApiProperty.fromJson(Map<String, dynamic> json) {
    final rawRent = json['monthlyRent'];
    final parsedRent = rawRent is num
        ? rawRent.toDouble()
        : double.tryParse(rawRent?.toString() ?? '') ?? 0.0;

    final rawImages = json['images'];
    final keys = <String>[];
    if (rawImages is List) {
      for (final item in rawImages) {
        if (item is Map<String, dynamic> && item['storageKey'] is String) {
          keys.add(item['storageKey'] as String);
        }
      }
    }

    return RentSafeApiProperty(
      id: json['id'] as String,
      ownerId: json['ownerId'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      propertyType: json['propertyType'] as String,
      monthlyRent: parsedRent,
      city: json['city'] as String,
      area: json['area'] as String,
      bedrooms: (json['bedrooms'] as num?)?.toInt() ?? 0,
      bathrooms: (json['bathrooms'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'AVAILABLE',
      imageStorageKeys: keys,
    );
  }
}
