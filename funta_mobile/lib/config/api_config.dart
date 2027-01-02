import 'package:http/http.dart' as http;
import '../network/funta_http_client.dart';
import '../network/mock_rest_server.dart';

/// Environment-driven API and transport configuration compatible with both
/// monolith/API-gateway and direct microservices backends.
///
/// Defaults to `USE_REAL_API=false` so the app keeps using [MockRestServer]
/// (fake API) until a live backend server is ready.
///
/// Example (Monolith / API Gateway):
/// ```bash
/// flutter run --dart-define=USE_REAL_API=true --dart-define=API_BASE_URL=https://api.funta.id
/// ```
///
/// Example (Microservices with per-domain overrides):
/// ```bash
/// flutter run \
///   --dart-define=USE_REAL_API=true \
///   --dart-define=API_BASE_URL=https://api.funta.id \
///   --dart-define=AUTH_API_URL=https://auth.funta.id \
///   --dart-define=CATALOG_API_URL=https://catalog.funta.id \
///   --dart-define=USER_API_URL=https://users.funta.id \
///   --dart-define=GEO_API_URL=https://geo.funta.id
/// ```
class FuntaApiConfig {
  const FuntaApiConfig._();

  static const bool useRealApi = bool.fromEnvironment(
    'USE_REAL_API',
    defaultValue: false,
  );

  static const String _rawBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.funta.id',
  );

  static const String _rawAuthUrl = String.fromEnvironment(
    'AUTH_API_URL',
    defaultValue: '',
  );

  static const String _rawCatalogUrl = String.fromEnvironment(
    'CATALOG_API_URL',
    defaultValue: '',
  );

  static const String _rawUserUrl = String.fromEnvironment(
    'USER_API_URL',
    defaultValue: '',
  );

  static const String _rawGeoUrl = String.fromEnvironment(
    'GEO_API_URL',
    defaultValue: '',
  );

  static String get baseUrl => _normalizeBaseUrl(_rawBaseUrl);

  /// Auth & Trips domain base URL (falls back to [baseUrl] when empty).
  static String get authBaseUrl => _rawAuthUrl.trim().isNotEmpty
      ? _normalizeBaseUrl(_rawAuthUrl)
      : baseUrl;

  /// Destinations, Festivals, Tips & Reviews catalog base URL.
  static String get catalogBaseUrl => _rawCatalogUrl.trim().isNotEmpty
      ? _normalizeBaseUrl(_rawCatalogUrl)
      : baseUrl;

  /// Profile, Preferences & Favorites domain base URL.
  static String get userBaseUrl => _rawUserUrl.trim().isNotEmpty
      ? _normalizeBaseUrl(_rawUserUrl)
      : baseUrl;

  /// Places Autocomplete, Route Presets & Google Routes proxy base URL.
  static String get geoBaseUrl =>
      _rawGeoUrl.trim().isNotEmpty ? _normalizeBaseUrl(_rawGeoUrl) : baseUrl;

  /// Resolves relative media paths (e.g. `/media/x.jpg`) against [baseUrl].
  static String resolveMediaUrl(String rawSource) {
    final trimmed = rawSource.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('/')) {
      return '$baseUrl$trimmed';
    }
    return trimmed;
  }

  /// Creates either a real [http.Client] or the in-memory [MockRestServer] client,
  /// wrapped in [FuntaHttpClient] for standardized timeouts, retries, and 401 hooks.
  static http.Client createClient({http.Client? overrideClient}) {
    if (overrideClient != null) return overrideClient;
    final rawClient = useRealApi ? http.Client() : MockRestServer.createClient();
    return FuntaHttpClient(inner: rawClient);
  }

  static String _normalizeBaseUrl(String raw) {
    var s = raw.trim();
    while (s.endsWith('/')) {
      s = s.substring(0, s.length - 1);
    }
    return s.isEmpty ? 'https://api.funta.id' : s;
  }
}
