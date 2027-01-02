/// Metadata entry describing a Funta REST API endpoint.
class FuntaEndpointDescriptor {
  final String method;
  final String path;
  final String domain;
  final bool requiresAuth;
  final String summary;

  const FuntaEndpointDescriptor({
    required this.method,
    required this.path,
    required this.domain,
    required this.requiresAuth,
    required this.summary,
  });
}

/// Centralized, single-source-of-truth endpoint constants and URI path builders
/// for all Funta backend domains.
class FuntaApiEndpoints {
  const FuntaApiEndpoints._();

  // Health
  static const String health = '/api/v1/health';

  // Auth
  static const String authLogin = '/api/v1/auth/login';
  static const String authRegister = '/api/v1/auth/register';
  static const String authRefresh = '/api/v1/auth/refresh';
  static const String authLogout = '/api/v1/auth/logout';
  static const String authForgotPassword = '/api/v1/auth/forgot-password';
  static const String authVerifyResetOtp = '/api/v1/auth/verify-reset-otp';
  static const String authResetPassword = '/api/v1/auth/reset-password';

  // Trips, Itineraries & Progress
  static const String trips = '/api/v1/trips';
  static String tripById(String tripId) =>
      '/api/v1/trips/${Uri.encodeComponent(tripId)}';
  static String tripItinerary(String tripId) =>
      '/api/v1/trips/${Uri.encodeComponent(tripId)}/itinerary';
  static String tripProgress(String tripId) =>
      '/api/v1/trips/${Uri.encodeComponent(tripId)}/progress';

  // Saved Trips Sync
  static const String savedTrips = '/api/v1/saved-trips';
  static const String savedTripsSync = '/api/v1/saved-trips/sync';
  static String savedTripById(String savedTripId) =>
      '/api/v1/saved-trips/${Uri.encodeComponent(savedTripId)}';

  // Destinations & Reviews
  static const String destinations = '/api/v1/destinations';
  static String destinationById(String destinationId) =>
      '/api/v1/destinations/${Uri.encodeComponent(destinationId)}';
  static String destinationReviews(String destinationId) =>
      '/api/v1/destinations/${Uri.encodeComponent(destinationId)}/reviews';

  // Festivals & Tips
  static const String festivals = '/api/v1/festivals';
  static String festivalById(String festivalId) =>
      '/api/v1/festivals/${Uri.encodeComponent(festivalId)}';
  static const String tips = '/api/v1/tips';

  // Routing & Places
  static const String routePresets = '/api/v1/routes/presets';
  static String routePresetById(String presetId) =>
      '/api/v1/routes/presets/${Uri.encodeComponent(presetId)}';
  static const String routesCompute = '/api/v1/routes/compute';
  static const String placesAutocomplete = '/api/v1/places/autocomplete';

  // Profile & Preferences
  static const String profile = '/api/v1/profile';
  static const String profilePreferences = '/api/v1/profile/preferences';

  // Favorites
  static const String favorites = '/api/v1/favorites';
  static String favoriteById(String destinationId) =>
      '/api/v1/favorites/${Uri.encodeComponent(destinationId)}';

  /// Complete endpoint catalog exposed by the Funta REST API (36 endpoints).
  static const List<FuntaEndpointDescriptor> catalog = [
    FuntaEndpointDescriptor(
      method: 'GET',
      path: health,
      domain: 'system',
      requiresAuth: false,
      summary: 'Service health and endpoint readiness probe',
    ),
    FuntaEndpointDescriptor(
      method: 'POST',
      path: authLogin,
      domain: 'auth',
      requiresAuth: false,
      summary: 'Authenticate with email and password',
    ),
    FuntaEndpointDescriptor(
      method: 'POST',
      path: authRegister,
      domain: 'auth',
      requiresAuth: false,
      summary: 'Register a new Funta user account',
    ),
    FuntaEndpointDescriptor(
      method: 'POST',
      path: authRefresh,
      domain: 'auth',
      requiresAuth: true,
      summary: 'Refresh active Bearer access token',
    ),
    FuntaEndpointDescriptor(
      method: 'POST',
      path: authLogout,
      domain: 'auth',
      requiresAuth: true,
      summary: 'Revoke active Bearer session token',
    ),
    FuntaEndpointDescriptor(
      method: 'POST',
      path: authForgotPassword,
      domain: 'auth',
      requiresAuth: false,
      summary: 'Request password reset OTP code',
    ),
    FuntaEndpointDescriptor(
      method: 'POST',
      path: authVerifyResetOtp,
      domain: 'auth',
      requiresAuth: false,
      summary: 'Verify password reset OTP and issue reset token',
    ),
    FuntaEndpointDescriptor(
      method: 'POST',
      path: authResetPassword,
      domain: 'auth',
      requiresAuth: false,
      summary: 'Reset account password using reset token or OTP',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: trips,
      domain: 'trips',
      requiresAuth: true,
      summary: 'List user trips filtered by status, type, or plan mode',
    ),
    FuntaEndpointDescriptor(
      method: 'POST',
      path: trips,
      domain: 'trips',
      requiresAuth: true,
      summary: 'Create a new trip record',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: '/api/v1/trips/{id}',
      domain: 'trips',
      requiresAuth: true,
      summary: 'Retrieve single trip detail',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: '/api/v1/trips/{id}/itinerary',
      domain: 'trips',
      requiresAuth: true,
      summary: 'Retrieve day-by-day trip itinerary',
    ),
    FuntaEndpointDescriptor(
      method: 'PUT',
      path: '/api/v1/trips/{id}/itinerary',
      domain: 'trips',
      requiresAuth: true,
      summary: 'Replace trip itinerary stops and metadata',
    ),
    FuntaEndpointDescriptor(
      method: 'PATCH',
      path: '/api/v1/trips/{id}/progress',
      domain: 'trips',
      requiresAuth: true,
      summary: 'Update active stop check-ins and completion state',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: savedTrips,
      domain: 'saved_trips',
      requiresAuth: true,
      summary: 'List synced saved trip snapshots',
    ),
    FuntaEndpointDescriptor(
      method: 'POST',
      path: savedTripsSync,
      domain: 'saved_trips',
      requiresAuth: true,
      summary: 'Two-way saved trips merge and tombstone sync',
    ),
    FuntaEndpointDescriptor(
      method: 'PUT',
      path: '/api/v1/saved-trips/{id}',
      domain: 'saved_trips',
      requiresAuth: true,
      summary: 'Upsert a saved trip snapshot by ID',
    ),
    FuntaEndpointDescriptor(
      method: 'DELETE',
      path: '/api/v1/saved-trips/{id}',
      domain: 'saved_trips',
      requiresAuth: true,
      summary: 'Delete a saved trip snapshot by ID',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: destinations,
      domain: 'destinations',
      requiresAuth: false,
      summary: 'Query paginated destinations with city, geo, and category filters',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: '/api/v1/destinations/{id}',
      domain: 'destinations',
      requiresAuth: false,
      summary: 'Fetch single destination detail',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: '/api/v1/destinations/{id}/reviews',
      domain: 'destinations',
      requiresAuth: false,
      summary: 'List reviews for a destination',
    ),
    FuntaEndpointDescriptor(
      method: 'POST',
      path: '/api/v1/destinations/{id}/reviews',
      domain: 'destinations',
      requiresAuth: true,
      summary: 'Submit a destination review',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: festivals,
      domain: 'catalog',
      requiresAuth: false,
      summary: 'List festivals and seasonal events',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: '/api/v1/festivals/{id}',
      domain: 'catalog',
      requiresAuth: false,
      summary: 'Fetch festival detail by ID',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: tips,
      domain: 'catalog',
      requiresAuth: false,
      summary: 'List curated travel tips optionally filtered by city',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: routePresets,
      domain: 'routing',
      requiresAuth: false,
      summary: 'List curated Smart Loop route presets',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: '/api/v1/routes/presets/{id}',
      domain: 'routing',
      requiresAuth: false,
      summary: 'Fetch single Smart Loop route preset',
    ),
    FuntaEndpointDescriptor(
      method: 'POST',
      path: routesCompute,
      domain: 'routing',
      requiresAuth: false,
      summary: 'Compute optimized loop route, schedule, and legs',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: placesAutocomplete,
      domain: 'routing',
      requiresAuth: false,
      summary: 'Autocomplete hotels, stations, and POIs',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: profile,
      domain: 'profile',
      requiresAuth: true,
      summary: 'Fetch authenticated traveler profile and stats',
    ),
    FuntaEndpointDescriptor(
      method: 'PUT',
      path: profile,
      domain: 'profile',
      requiresAuth: true,
      summary: 'Update authenticated traveler profile',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: profilePreferences,
      domain: 'profile',
      requiresAuth: true,
      summary: 'Fetch travel pace, budget, and transport preferences',
    ),
    FuntaEndpointDescriptor(
      method: 'PUT',
      path: profilePreferences,
      domain: 'profile',
      requiresAuth: true,
      summary: 'Update travel pace, budget, and transport preferences',
    ),
    FuntaEndpointDescriptor(
      method: 'GET',
      path: favorites,
      domain: 'favorites',
      requiresAuth: true,
      summary: 'List authenticated user favorite destinations',
    ),
    FuntaEndpointDescriptor(
      method: 'POST',
      path: favorites,
      domain: 'favorites',
      requiresAuth: true,
      summary: 'Add destination to favorites',
    ),
    FuntaEndpointDescriptor(
      method: 'DELETE',
      path: '/api/v1/favorites/{id}',
      domain: 'favorites',
      requiresAuth: true,
      summary: 'Remove destination from favorites',
    ),
  ];
}
