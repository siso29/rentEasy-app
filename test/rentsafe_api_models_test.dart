import 'package:flutter_test/flutter_test.dart';
import 'package:rent_easy/services/rentsafe_api_models.dart';

void main() {
  test('parses RentSafeAuthResponse from API JSON', () {
    final res = RentSafeAuthResponse.fromJson({
      'accessToken': 'test-jwt-token',
      'user': {
        'id': 'u-1',
        'fullName': 'Abebe Bikila',
        'email': 'abebe@example.com',
        'role': 'TENANT',
        'phone': null,
      },
    });

    expect(res.accessToken, 'test-jwt-token');
    expect(res.user.id, 'u-1');
    expect(res.user.role, 'TENANT');
    expect(res.user.phone, isNull);
  });

  test('parses RentSafeApiProperty with string monthlyRent and images', () {
    final prop = RentSafeApiProperty.fromJson({
      'id': 'p-1',
      'ownerId': 'u-2',
      'title': 'Modern Apartment in Sabian',
      'description': 'Clean 2-bedroom apartment.',
      'propertyType': 'APARTMENT',
      'monthlyRent': '12500.00',
      'city': 'Dire Dawa',
      'area': 'Sabian',
      'bedrooms': 2,
      'bathrooms': 1,
      'status': 'AVAILABLE',
      'images': [
        {'id': 'img-1', 'storageKey': 'abc.jpg', 'position': 0},
      ],
    });

    expect(prop.id, 'p-1');
    expect(prop.monthlyRent, 12500.0);
    expect(prop.bedrooms, 2);
    expect(prop.imageStorageKeys, ['abc.jpg']);
  });
}
