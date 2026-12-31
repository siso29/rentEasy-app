import 'dart:convert';

import 'package:http/http.dart' as http;

import 'rentsafe_api_config.dart';
import 'rentsafe_api_models.dart';

class RentSafeApiException implements Exception {
  const RentSafeApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'RentSafeApiException($statusCode): $message';
}

/// Cross-platform REST client for the NestJS `rentsafe-api` backend.
class RentSafeApiClient {
  RentSafeApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Map<String, String> _headers({String? token}) => {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  Future<RentSafeAuthResponse> login({
    required String email,
    required String password,
  }) async {
    final res = await _client.post(
      Uri.parse(RentSafeApiConfig.login),
      headers: _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = _decodeJson(res);
    return RentSafeAuthResponse.fromJson(data as Map<String, dynamic>);
  }

  Future<RentSafeAuthResponse> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
    String? phone,
  }) async {
    final res = await _client.post(
      Uri.parse(RentSafeApiConfig.register),
      headers: _headers(),
      body: jsonEncode({
        'fullName': fullName,
        'email': email,
        'password': password,
        'role': role,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      }),
    );
    final data = _decodeJson(res);
    return RentSafeAuthResponse.fromJson(data as Map<String, dynamic>);
  }

  Future<RentSafeApiUser> fetchMe(String token) async {
    final res = await _client.get(
      Uri.parse(RentSafeApiConfig.me),
      headers: _headers(token: token),
    );
    final data = _decodeJson(res);
    return RentSafeApiUser.fromJson(data as Map<String, dynamic>);
  }

  Future<List<RentSafeApiProperty>> fetchProperties({
    String? query,
    String? city,
    int limit = 20,
  }) async {
    final params = <String, String>{
      'limit': '$limit',
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
    };
    final uri = Uri.parse(RentSafeApiConfig.properties)
        .replace(queryParameters: params);
    final res = await _client.get(uri, headers: _headers());
    final data = _decodeJson(res);
    if (data is Map<String, dynamic> && data['data'] is List) {
      return (data['data'] as List)
          .whereType<Map<String, dynamic>>()
          .map(RentSafeApiProperty.fromJson)
          .toList();
    }
    return const [];
  }

  Future<void> addFavorite(String propertyId, String token) async {
    final res = await _client.post(
      Uri.parse('${RentSafeApiConfig.favorites}/$propertyId'),
      headers: _headers(token: token),
    );
    if (res.statusCode >= 400) {
      _throwError(res);
    }
  }

  Future<void> removeFavorite(String propertyId, String token) async {
    final res = await _client.delete(
      Uri.parse('${RentSafeApiConfig.favorites}/$propertyId'),
      headers: _headers(token: token),
    );
    if (res.statusCode >= 400) {
      _throwError(res);
    }
  }

  Future<void> submitApplication({
    required String propertyId,
    required String message,
    required String token,
  }) async {
    final res = await _client.post(
      Uri.parse('${RentSafeApiConfig.properties}/$propertyId/applications'),
      headers: _headers(token: token),
      body: jsonEncode({'message': message}),
    );
    if (res.statusCode >= 400) {
      _throwError(res);
    }
  }

  dynamic _decodeJson(http.Response res) {
    if (res.statusCode >= 400) {
      _throwError(res);
    }
    if (res.body.isEmpty) return null;
    return jsonDecode(res.body);
  }

  Never _throwError(http.Response res) {
    String message = 'Request failed (${res.statusCode})';
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        final raw = decoded['message'];
        if (raw is List) {
          message = raw.join(' ');
        } else if (raw is String && raw.isNotEmpty) {
          message = raw;
        }
      }
    } catch (_) {
      // Keep default message.
    }
    throw RentSafeApiException(res.statusCode, message);
  }

  void close() => _client.close();
}
