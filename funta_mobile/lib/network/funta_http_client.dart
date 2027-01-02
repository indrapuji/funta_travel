import 'dart:async';
import 'dart:math' as math;
import 'package:http/http.dart' as http;

typedef FuntaRetryDelayFn = Future<void> Function(int attempt);
typedef FuntaUnauthorizedCallback = void Function(Uri url, int statusCode);
typedef FuntaTokenRefresher = Future<String?> Function(String failedToken);

/// Resilient HTTP client wrapper adding standardized request timeouts,
/// exponential-backoff retries for transient failures on idempotent GET/HEAD
/// calls, correlation headers (`X-Request-Id`), single-flight silent token
/// refresh on `401`, and unified session-expiry hooks.
class FuntaHttpClient extends http.BaseClient {
  static const Duration defaultTimeout = Duration(seconds: 15);
  static const int defaultMaxRetries = 2;
  static const Set<int> defaultRetryStatusCodes = {429, 502, 503, 504};

  /// Global callback invoked whenever an authenticated API request fails with
  /// `401 Unauthorized` (and cannot be recovered via [tokenRefresher]).
  static FuntaUnauthorizedCallback? onUnauthorized;

  /// Optional global silent token refresher invoked on `401 Unauthorized`
  /// using a single-flight lock so concurrent 401s share one refresh request.
  static FuntaTokenRefresher? tokenRefresher;

  final http.Client _inner;
  final Duration timeout;
  final int maxRetries;
  final Set<int> retryStatusCodes;
  final FuntaRetryDelayFn _retryDelay;
  final FuntaUnauthorizedCallback? _instanceUnauthorized;
  final FuntaTokenRefresher? _instanceTokenRefresher;

  int _requestCounter = 0;
  Future<String?>? _inFlightRefresh;

  FuntaHttpClient({
    required http.Client inner,
    this.timeout = defaultTimeout,
    this.maxRetries = defaultMaxRetries,
    this.retryStatusCodes = defaultRetryStatusCodes,
    FuntaRetryDelayFn? retryDelay,
    FuntaUnauthorizedCallback? onUnauthorized,
    FuntaTokenRefresher? tokenRefresher,
  })  : _inner = inner,
        _retryDelay = retryDelay ?? _defaultRetryDelay,
        _instanceUnauthorized = onUnauthorized,
        _instanceTokenRefresher = tokenRefresher;

  static Future<void> _defaultRetryDelay(int attempt) {
    final ms = math.min(200 * (1 << attempt), 2000);
    return Future<void>.delayed(Duration(milliseconds: ms));
  }

  static bool _isIdempotentMethod(String method) {
    final upper = method.toUpperCase();
    return upper == 'GET' || upper == 'HEAD';
  }

  static bool _shouldNotifyUnauthorized(Uri url, int statusCode) {
    if (statusCode != 401) return false;
    final path = url.path;
    if (path.endsWith('/auth/login') ||
        path.endsWith('/auth/register') ||
        path.endsWith('/auth/logout')) {
      return false;
    }
    return true;
  }

  static String? _extractBearerToken(Map<String, String> headers) {
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == 'authorization') {
        final raw = entry.value.trim();
        if (raw.toLowerCase().startsWith('bearer ')) {
          final token = raw.substring(7).trim();
          return token.isEmpty ? null : token;
        }
      }
    }
    return null;
  }

  static bool _canAttemptRefresh(http.BaseRequest request) {
    final path = request.url.path;
    if (path.endsWith('/auth/login') ||
        path.endsWith('/auth/register') ||
        path.endsWith('/auth/refresh') ||
        path.endsWith('/auth/logout')) {
      return false;
    }
    if (request.headers.containsKey('X-Funta-Refreshed')) {
      return false;
    }
    return _extractBearerToken(request.headers) != null;
  }

  Future<String?> _refreshSingleFlight(
    FuntaTokenRefresher refresher,
    String failedToken,
  ) {
    final active = _inFlightRefresh;
    if (active != null) return active;
    final future = refresher(failedToken).whenComplete(() {
      _inFlightRefresh = null;
    });
    _inFlightRefresh = future;
    return future;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final canRetry = _isIdempotentMethod(request.method);
    final totalAttempts = canRetry ? (1 + math.max(0, maxRetries)) : 1;
    final requestId =
        'ft_${DateTime.now().millisecondsSinceEpoch}_${++_requestCounter}';

    Object? lastError;
    StackTrace? lastStack;

    for (var attempt = 0; attempt < totalAttempts; attempt++) {
      final attemptRequest = _cloneRequest(request, requestId: requestId);
      try {
        final response = await _inner.send(attemptRequest).timeout(timeout);

        if (response.statusCode == 401 && _canAttemptRefresh(attemptRequest)) {
          final refresher = _instanceTokenRefresher ?? tokenRefresher;
          final failedToken = _extractBearerToken(attemptRequest.headers);
          if (refresher != null && failedToken != null) {
            String? newToken;
            try {
              newToken = await _refreshSingleFlight(refresher, failedToken);
            } catch (_) {
              newToken = null;
            }
            if (newToken != null && newToken.trim().isNotEmpty) {
              await response.stream.drain<void>();
              final replayRequest = _cloneRequest(
                request,
                requestId: requestId,
                overrideHeaders: {
                  'Authorization': 'Bearer ${newToken.trim()}',
                  'X-Funta-Refreshed': '1',
                },
              );
              final replayed =
                  await _inner.send(replayRequest).timeout(timeout);
              if (_shouldNotifyUnauthorized(
                  request.url, replayed.statusCode)) {
                (_instanceUnauthorized ?? onUnauthorized)?.call(
                  request.url,
                  replayed.statusCode,
                );
              }
              return replayed;
            }
          }
        }

        if (_shouldNotifyUnauthorized(request.url, response.statusCode)) {
          (_instanceUnauthorized ?? onUnauthorized)?.call(
            request.url,
            response.statusCode,
          );
        }

        final shouldRetryStatus = canRetry &&
            attempt + 1 < totalAttempts &&
            retryStatusCodes.contains(response.statusCode);
        if (shouldRetryStatus) {
          await response.stream.drain<void>();
          await _retryDelay(attempt);
          continue;
        }
        return response;
      } on TimeoutException catch (e, st) {
        lastError = e;
        lastStack = st;
        if (canRetry && attempt + 1 < totalAttempts) {
          await _retryDelay(attempt);
          continue;
        }
        rethrow;
      } on http.ClientException catch (e, st) {
        lastError = e;
        lastStack = st;
        if (canRetry && attempt + 1 < totalAttempts) {
          await _retryDelay(attempt);
          continue;
        }
        rethrow;
      }
    }

    if (lastError != null && lastStack != null) {
      Error.throwWithStackTrace(lastError, lastStack);
    }
    throw http.ClientException(
      'Request failed after $totalAttempts attempts',
      request.url,
    );
  }

  http.BaseRequest _cloneRequest(
    http.BaseRequest source, {
    required String requestId,
    Map<String, String>? overrideHeaders,
  }) {
    final cloned = http.Request(source.method, source.url)
      ..followRedirects = source.followRedirects
      ..maxRedirects = source.maxRedirects
      ..persistentConnection = source.persistentConnection;
    cloned.headers.addAll(source.headers);
    cloned.headers.putIfAbsent('X-Request-Id', () => requestId);
    if (overrideHeaders != null) {
      overrideHeaders.forEach((key, value) {
        cloned.headers.removeWhere(
          (existing, _) => existing.toLowerCase() == key.toLowerCase(),
        );
        cloned.headers[key] = value;
      });
    }
    if (source is http.Request) {
      cloned.bodyBytes = source.bodyBytes;
    }
    return cloned;
  }

  @override
  void close() {
    _inner.close();
    super.close();
  }
}
