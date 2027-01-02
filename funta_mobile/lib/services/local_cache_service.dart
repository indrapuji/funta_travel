import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:shared_preferences/shared_preferences.dart';
import 'cache_codec_stub.dart' if (dart.library.io) 'cache_codec_io.dart'
    as cache_codec;

class _BoundedCacheEntry {
  final int lastAccessedMs;
  final int seq;
  final int bytes;

  const _BoundedCacheEntry({
    required this.lastAccessedMs,
    required this.seq,
    required this.bytes,
  });

  Map<String, dynamic> toJson() => {
        'ts': lastAccessedMs,
        'seq': seq,
        'bytes': bytes,
      };

  factory _BoundedCacheEntry.fromJson(Map<String, dynamic> json) {
    return _BoundedCacheEntry(
      lastAccessedMs: (json['ts'] as num?)?.toInt() ?? 0,
      seq: (json['seq'] as num?)?.toInt() ?? 0,
      bytes: (json['bytes'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Persistent local JSON cache backed by [SharedPreferences].
///
/// Stores API payloads (destinations, festivals, tips, reviews, trips, and
/// active itineraries) plus offline mutation queues so the app stays usable
/// when signal drops during travel. Large JSON payloads are transparently
/// compressed on VM/mobile platforms, and volatile query/detail caches are
/// bounded with automatic LRU eviction.
class FuntaLocalCacheService {
  FuntaLocalCacheService._();

  static final FuntaLocalCacheService instance = FuntaLocalCacheService._();

  static const String _keyPrefix = 'funta_cache_v1_';
  static const String _destinationsIndexKey = 'destinations_catalog_index';
  static const String _offlineTripsKey = 'offline_created_trips';
  static const String _lruIndexKey = 'bounded_cache_lru_v1';

  static const int defaultMaxBoundedEntries = 40;
  static const int defaultMaxBoundedBytes = 512 * 1024;

  static const List<String> _boundedPrefixes = [
    'dest_list_',
    'places_ac_',
    'route_compute_',
    'dest_detail_',
    'festival_detail_',
    'festivals_',
    'tips_',
    'route_presets_',
    'route_preset_detail_',
    'dest_reviews_',
  ];

  SharedPreferences? _prefsOverride;
  final Map<String, String> _memoryFallback = <String, String>{};
  final Map<String, _BoundedCacheEntry> _lruEntries =
      <String, _BoundedCacheEntry>{};
  bool _lruLoaded = false;
  int _lruSequence = 0;
  int _maxBoundedEntries = defaultMaxBoundedEntries;
  int _maxBoundedBytes = defaultMaxBoundedBytes;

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
    _lruEntries.clear();
    _lruLoaded = false;
    _lruSequence = 0;
    _maxBoundedEntries = defaultMaxBoundedEntries;
    _maxBoundedBytes = defaultMaxBoundedBytes;
  }

  @visibleForTesting
  void setCacheLimitsForTest({
    int? maxEntries,
    int? maxBytes,
  }) {
    if (maxEntries != null && maxEntries > 0) {
      _maxBoundedEntries = maxEntries;
    }
    if (maxBytes != null && maxBytes > 0) {
      _maxBoundedBytes = maxBytes;
    }
  }

  @visibleForTesting
  int get boundedCacheEntryCount => _lruEntries.length;

  @visibleForTesting
  int get boundedCacheTotalBytes =>
      _lruEntries.values.fold<int>(0, (sum, entry) => sum + entry.bytes);

  @visibleForTesting
  List<String> get boundedCacheKeysMruFirst {
    final entries = _lruEntries.entries.toList()
      ..sort((a, b) {
        final byTime = b.value.lastAccessedMs.compareTo(a.value.lastAccessedMs);
        if (byTime != 0) return byTime;
        return b.value.seq.compareTo(a.value.seq);
      });
    return entries.map((e) => e.key).toList();
  }

  static bool isBoundedCacheKey(String cacheKey) {
    return _boundedPrefixes.any(cacheKey.startsWith);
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
    if (_lruEntries.remove(key) != null) {
      await _persistLruIndex();
    }
    final prefs = await _getPrefs();
    if (prefs == null) return;
    try {
      await prefs.remove(fullKey);
    } catch (_) {
      // Ignore storage removal errors.
    }
  }

  Future<void> _removeRawKeyOnly(String key) async {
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
      final rawJson = jsonEncode(data);
      final encoded = key == _lruIndexKey
          ? rawJson
          : cache_codec.compressCacheValue(rawJson);
      await writeString(key, encoded);
    } catch (_) {
      // Ignore non-encodable payloads.
    }
  }

  Future<Map<String, dynamic>?> readJsonMap(String key) async {
    final stored = await readString(key);
    if (stored == null || stored.isEmpty) return null;
    try {
      final rawJson = cache_codec.decompressCacheValue(stored);
      final decoded = jsonDecode(rawJson);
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
      final rawJson = jsonEncode(items);
      final encoded = cache_codec.compressCacheValue(rawJson);
      await writeString(key, encoded);
    } catch (_) {
      // Ignore non-encodable payloads.
    }
  }

  Future<List<Map<String, dynamic>>?> readJsonList(String key) async {
    final stored = await readString(key);
    if (stored == null || stored.isEmpty) return null;
    try {
      final rawJson = cache_codec.decompressCacheValue(stored);
      final decoded = jsonDecode(rawJson);
      if (decoded is List) {
        return decoded.whereType<Map<String, dynamic>>().toList();
      }
    } catch (_) {
      // Ignore corrupted cache entries.
    }
    return null;
  }

  Future<void> _ensureLruLoaded() async {
    if (_lruLoaded) return;
    _lruLoaded = true;
    final stored = await readString(_lruIndexKey);
    if (stored == null || stored.isEmpty) return;
    try {
      final decoded = jsonDecode(stored);
      if (decoded is Map<String, dynamic>) {
        var maxSeq = 0;
        decoded.forEach((key, value) {
          if (value is Map) {
            final entry =
                _BoundedCacheEntry.fromJson(Map<String, dynamic>.from(value));
            _lruEntries[key] = entry;
            if (entry.seq > maxSeq) maxSeq = entry.seq;
          }
        });
        _lruSequence = maxSeq;
      }
    } catch (_) {
      // Ignore corrupted LRU metadata.
    }
  }

  Future<void> _persistLruIndex() async {
    final serialized = <String, dynamic>{
      for (final e in _lruEntries.entries) e.key: e.value.toJson(),
    };
    await writeString(_lruIndexKey, jsonEncode(serialized));
  }

  Future<void> _recordBoundedAccess(
    String cacheKey, {
    required int byteSize,
    int? nowMs,
  }) async {
    await _ensureLruLoaded();
    _lruEntries[cacheKey] = _BoundedCacheEntry(
      lastAccessedMs: nowMs ?? DateTime.now().millisecondsSinceEpoch,
      seq: ++_lruSequence,
      bytes: byteSize,
    );
    await _evictLruIfNeeded(protectedKey: cacheKey);
    await _persistLruIndex();
  }

  Future<void> _touchBoundedAccess(
    String cacheKey, {
    int? byteSize,
    int? nowMs,
  }) async {
    await _ensureLruLoaded();
    final previous = _lruEntries[cacheKey];
    if (previous == null && byteSize == null) return;
    _lruEntries[cacheKey] = _BoundedCacheEntry(
      lastAccessedMs: nowMs ?? DateTime.now().millisecondsSinceEpoch,
      seq: ++_lruSequence,
      bytes: byteSize ?? previous?.bytes ?? 0,
    );
    await _persistLruIndex();
  }

  Future<void> _evictLruIfNeeded({required String protectedKey}) async {
    if (_lruEntries.isEmpty) return;

    int totalBytes() =>
        _lruEntries.values.fold<int>(0, (sum, entry) => sum + entry.bytes);

    if (_lruEntries.length <= _maxBoundedEntries &&
        totalBytes() <= _maxBoundedBytes) {
      return;
    }

    final victims = _lruEntries.entries.toList()
      ..sort((a, b) {
        final byTime = a.value.lastAccessedMs.compareTo(b.value.lastAccessedMs);
        if (byTime != 0) return byTime;
        return a.value.seq.compareTo(b.value.seq);
      });

    for (final candidate in victims) {
      if (_lruEntries.length <= _maxBoundedEntries &&
          totalBytes() <= _maxBoundedBytes) {
        break;
      }
      if (candidate.key == protectedKey && _lruEntries.length <= 1) {
        continue;
      }
      _lruEntries.remove(candidate.key);
      await _removeRawKeyOnly(candidate.key);
    }
  }

  /// Stores a timestamped JSON envelope (and optional ETag) for offline
  /// stale-if-error and conditional `304 Not Modified` reads.
  ///
  /// Bounded volatile query caches (`dest_list_*`, `places_ac_*`, etc.) are
  /// compressed when large and automatically subject to LRU eviction.
  Future<void> writeCachedPayload(
    String cacheKey,
    dynamic data, {
    int? cachedAtMs,
    String? etag,
  }) async {
    await writeJsonMap(cacheKey, {
      'cached_at_ms': cachedAtMs ?? DateTime.now().millisecondsSinceEpoch,
      if (etag != null && etag.trim().isNotEmpty) 'etag': etag.trim(),
      'data': data,
    });

    if (isBoundedCacheKey(cacheKey)) {
      final stored = _memoryFallback[_fullKey(cacheKey)] ?? '';
      await _recordBoundedAccess(
        cacheKey,
        byteSize: utf8.encode(stored).length,
        nowMs: cachedAtMs,
      );
    }
  }

  /// Reads the stored HTTP `ETag` header for [cacheKey], if any.
  Future<String?> readCachedEtag(String cacheKey) async {
    final map = await readJsonMap(cacheKey);
    if (map == null) return null;
    final raw = (map['etag'] as String?)?.trim();
    return (raw != null && raw.isNotEmpty) ? raw : null;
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
    final data = map['data'];
    if (data != null && isBoundedCacheKey(cacheKey)) {
      final stored = _memoryFallback[_fullKey(cacheKey)];
      unawaited(
        _touchBoundedAccess(
          cacheKey,
          byteSize: stored != null ? utf8.encode(stored).length : null,
          nowMs: nowMs,
        ),
      );
    }
    return data;
  }

  /// Clears only bounded volatile query/detail caches while preserving user
  /// trips, saved plans, offline sync queues, and profiles.
  Future<void> clearBoundedCaches() async {
    await _ensureLruLoaded();
    final trackedKeys = _lruEntries.keys.toList();
    _lruEntries.clear();
    for (final key in trackedKeys) {
      await _removeRawKeyOnly(key);
    }

    final memoryBoundedFullKeys = _memoryFallback.keys
        .where((fullKey) => _boundedPrefixes
            .any((prefix) => fullKey.startsWith('$_keyPrefix$prefix')))
        .toList();
    for (final fullKey in memoryBoundedFullKeys) {
      _memoryFallback.remove(fullKey);
    }

    await _removeRawKeyOnly(_lruIndexKey);

    final prefs = await _getPrefs();
    if (prefs == null) return;
    try {
      final keysToRemove = prefs
          .getKeys()
          .where((k) => _boundedPrefixes
              .any((prefix) => k.startsWith('$_keyPrefix$prefix')))
          .toList();
      for (final key in keysToRemove) {
        await prefs.remove(key);
      }
    } catch (_) {
      // Ignore storage cleanup errors.
    }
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
