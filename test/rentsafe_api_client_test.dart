import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rent_easy/services/rentsafe_api_client.dart';

void main() {
  test('login returns parsed RentSafeAuthResponse', () async {
    final mock = MockClient((req) async {
      expect(req.method, 'POST');
      expect(req.url.path, '/api/auth/login');
      return http.Response(
        jsonEncode({
          'accessToken': 'jwt-123',
          'user': {
            'id': 'u-1',
            'fullName': 'Test Tenant',
            'email': 'tenant@example.com',
            'role': 'TENANT',
          },
        }),
        200,
      );
    });

    final client = RentSafeApiClient(client: mock);
    final res = await client.login(
      email: 'tenant@example.com',
      password: 'Password123!',
    );
    expect(res.accessToken, 'jwt-123');
    expect(res.user.fullName, 'Test Tenant');
  });

  test('fetchProperties parses paginated data list', () async {
    final mock = MockClient((req) async {
      expect(req.url.path, '/api/properties');
      expect(req.url.queryParameters['city'], 'Dire Dawa');
      return http.Response(
        jsonEncode({
          'data': [
            {
              'id': 'p-1',
              'ownerId': 'u-2',
              'title': 'Sabian Flat',
              'description': 'Nice flat',
              'propertyType': 'APARTMENT',
              'monthlyRent': '9000',
              'city': 'Dire Dawa',
              'area': 'Sabian',
              'bedrooms': 2,
              'bathrooms': 1,
              'status': 'AVAILABLE',
              'images': [],
            },
          ],
          'meta': {'page': 1, 'limit': 20, 'total': 1, 'totalPages': 1},
        }),
        200,
      );
    });

    final client = RentSafeApiClient(client: mock);
    final items = await client.fetchProperties(city: 'Dire Dawa');
    expect(items, hasLength(1));
    expect(items.first.title, 'Sabian Flat');
    expect(items.first.monthlyRent, 9000.0);
  });

  test('throws RentSafeApiException with server message on 401', () async {
    final mock = MockClient((_) async {
      return http.Response(
        jsonEncode({'message': 'Invalid credentials'}),
        401,
      );
    });

    final client = RentSafeApiClient(client: mock);
    expect(
      () => client.login(email: 'a@b.com', password: 'wrong'),
      throwsA(
        isA<RentSafeApiException>()
            .having((e) => e.statusCode, 'statusCode', 401)
            .having((e) => e.message, 'message', 'Invalid credentials'),
      ),
    );
  });
}
