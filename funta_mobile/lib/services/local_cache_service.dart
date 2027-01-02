import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistent local JSON cache backed by [SharedPreferences].
///
/// Stores API payloads (destinations, festivals, tips, reviews, trips, and
/// active itineraries) plus offline mutation queues so the app stays usable
/// when signal drops during travel.
class FuntaLocalCacheService {
  FuntaLocalCacheService._();

  static final FuntaLocalCacheService instance = FuntaLocalCacheService._();

  static const String _keyPrefix = 'funta_cache_v1_';
  static const String _destinationsIndexKey = 'destinations_catalog_index';
  static const String _offlineTripsKey = 'offline_created_trips';

  SharedPreferences? _prefsOverride;
  final Map<String, String> _memoryFallback = <String, String>{};

  /// Optional callback invoked when a remote API call succeeds so background
  /// sync workers can flush queued offline mutations immediately.
  void Function()? onNetworkActivitySucceeded;

  void notifyNetworkActivitySucceeded() {
    onNetworkActivitySucceeded?.call();
  }

  /// Allows injecting an in-memory or custom [SharedPreferences] instance in tests.
  void setPreferencesForTest(SharedPreferences? prefs) {
    _prefsOverride = prefs;
    _memoryFallback.clear();
  }

  Future<SharedPreferences?> _getPrefs() async {
    if (_prefsOverride != null) return _prefsOverride;
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      // Safe fallback to in-memory map if plugin binding is unavailable.
      return null;
    }
  }

  String _fullKey(String key) => '$_keyPrefix$key';

  Future<void> writeString(String key, String value) async {
    final fullKey = _fullKey(key);
    _memoryFallback[fullKey] = value;
    final prefs = await _getPrefs();
    if (prefs == null) return;
    try {
      await prefs.setString(fullKey, value);
    } catch (_) {
      // Keep memory fallback intact on storage error.
    }
  }

  Future<String?> readString(String key) async {
    final fullKey = _fullKey(key);
    final prefs = await _getPrefs();
    if (prefs != null) {
      try {
        final diskValue = prefs.getString(fullKey);
        if (diskValue != null) {
          _memoryFallback[fullKey] = diskValue;
          return diskValue;
        }
      } catch (_) {
        // Fallback to memory cache below.
      }
    }
    return _memoryFallback[fullKey];
  }

  Future<void> remove(String key) async {
    final fullKey = _fullKey(key);
    _memoryFallback.remove(fullKey);
    final prefs = await _getPrefs();
    if (prefs == null) return;
    try {
      await prefs.remove(fullKey);
    } catch (_) {
      // Ignore storage removal errors.
    }
  }

  Future<void> writeJsonMap(String key, Map<String, dynamic> data) async {
    try {
      await writeString(key, jsonEncode(data));
    } catch (_) {
      // Ignore non-encodable payloads.
    }
  }

  Future<Map<String, dynamic>?> readJsonMap(String key) async {
    final raw = await readString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      // Ignore corrupted cache entries.
    }
    return null;
  }

  Future<void> writeJsonList(
    String key,
    List<Map<String, dynamic>> items,
  ) async {
    try {
      await writeString(key, jsonEncode(items));
    } catch (_) {
      // Ignore non-encodable payloads.
    }
  }

  Future<List<Map<String, dynamic>>?> readJsonList(String key) async {
    final raw = await readString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<Map<String, dynamic>>().toList();
      }
    } catch (_) {
      // Ignore corrupted cache entries.
    }
    return null;
  }

  /// Stores a timestamped JSON envelope for offline stale-if-error reads.
  Future<void> writeCachedPayload(
    String cacheKey,
    dynamic data, {
    int? cachedAtMs,
  }) async {
    await writeJsonMap(cacheKey, {
      'cached_at_ms': cachedAtMs ?? DateTime.now().millisecondsSinceEpoch,
      'data': data,
    });
  }

  /// Reads cached JSON payload. When [maxAge] is provided, returns `null` if the
  /// cached timestamp is older than [maxAge].
  Future<dynamic> readCachedPayload(
    String cacheKey, {
    Duration? maxAge,
    int? nowMs,
  }) async {
    final map = await readJsonMap(cacheKey);
    if (map == null) return null;
    if (maxAge != null) {
      final cachedAtMs = (map['cached_at_ms'] as num?)?.toInt();
      if (cachedAtMs == null || cachedAtMs <= 0) {
        return null;
      }
      final currentMs = nowMs ?? DateTime.now().millisecondsSinceEpoch;
      if (currentMs - cachedAtMs > maxAge.inMilliseconds) {
        return null;
      }
    }
    return map['data'];
  }

  /// Purges authenticated user-scoped cache entries (profile, preferences,
  /// favorites, trips, and saved trips) without clearing shared public catalogs.
  Future<void> clearAuthScopedCaches() async {
    const prefixes = [
      '${_keyPrefix}user_profile_',
      '${_keyPrefix}user_preferences_',
      '${_keyPrefix}user_favorites_',
      '${_keyPrefix}my_trips_',
      '${_keyPrefix}trip_detail_',
      '${_keyPrefix}trip_itinerary_',
      '${_keyPrefix}saved_trips_remote_',
    ];

    _memoryFallback.removeWhere(
      (fullKey, _) => prefixes.any(fullKey.startsWith),
    );

    final prefs = await _getPrefs();
    if (prefs == null) return;
    try {
      final keysToRemove = prefs
          .getKeys()
          .where((k) => prefixes.any(k.startsWith))
          .toList();
      for (final key in keysToRemove) {
        await prefs.remove(key);
      }
    } catch (_) {
      // Ignore storage cleanup errors.
    }
  }

  /// Merges destination JSON objects into a shared offline catalog index
  /// so filtered/detail queries still work offline even for unvisited filters.
  Future<void> mergeDestinationCatalog(
    List<Map<String, dynamic>> items,
  ) async {
    if (items.isEmpty) return;
    final existing = await readJsonList(_destinationsIndexKey) ?? const [];
    final byId = <String, Map<String, dynamic>>{
      for (final item in existing)
        if ((item['id'] as String?)?.isNotEmpty ?? false)
          item['id'] as String: item,
    };
    for (final item in items) {
      final id = (item['id'] as String?) ?? '';
      if (id.isNotEmpty) {
        byId[id] = item;
      }
    }
    await writeJsonList(_destinationsIndexKey, byId.values.toList());
  }

  Future<List<Map<String, dynamic>>> readDestinationCatalog() async {
    return (await readJsonList(_destinationsIndexKey)) ?? const [];
  }

  Future<Map<String, dynamic>?> readCachedDestinationById(String id) async {
    final direct = await readCachedPayload('dest_detail_$id');
    if (direct is Map<String, dynamic>) {
      return direct;
    }
    final catalog = await readDestinationCatalog();
    for (final item in catalog) {
      if (item['id'] == id) return item;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> readOfflineCreatedTrips() async {
    return (await readJsonList(_offlineTripsKey)) ?? const [];
  }

  Future<void> addOfflineCreatedTrip(Map<String, dynamic> tripJson) async {
    final current = List<Map<String, dynamic>>.from(
      await readOfflineCreatedTrips(),
    );
    final id = (tripJson['id'] as String?) ?? '';
    current.removeWhere((item) => item['id'] == id);
    current.insert(0, tripJson);
    await writeJsonList(_offlineTripsKey, current);
  }

  Future<void> removeOfflineCreatedTrip(String id) async {
    final current = List<Map<String, dynamic>>.from(
      await readOfflineCreatedTrips(),
    );
    final before = current.length;
    current.removeWhere((item) => item['id'] == id);
    if (current.length != before) {
      await writeJsonList(_offlineTripsKey, current);
    }
  }

  static String safeCacheSegment(String value) {
    final normalized = value.trim().toLowerCase().replaceAll(
          RegExp(r'[^a-z0-9_-]+'),
          '_',
        );
    return normalized.isEmpty ? 'all' : normalized;
  }
}
