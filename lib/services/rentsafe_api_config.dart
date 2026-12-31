/// Shared REST API configuration matching the NestJS `rentsafe-api` backend.
abstract final class RentSafeApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'RENTSAFE_API_URL',
    defaultValue: 'http://localhost:4000/api',
  );

  static String get health => '$baseUrl/health';
  static String get login => '$baseUrl/auth/login';
  static String get register => '$baseUrl/auth/register';
  static String get me => '$baseUrl/auth/me';
  static String get properties => '$baseUrl/properties';
  static String get recommendations => '$baseUrl/recommendations';
  static String get favorites => '$baseUrl/favorites';
  static String get tenantApplications => '$baseUrl/tenant/applications';
  static String get landlordApplications => '$baseUrl/landlord/applications';

  static String propertyImageUrl(String storageKey) =>
      '$baseUrl/property-images/file/$storageKey';
}
