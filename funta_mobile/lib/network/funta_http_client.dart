import 'dart:async';
import 'dart:math' as math;
import 'package:http/http.dart' as http;

typedef FuntaRetryDelayFn = Future<void> Function(int attempt);
typedef FuntaUnauthorizedCallback = void Function(Uri url, int statusCode);

/// Resilient HTTP client wrapper adding standardized request timeouts,
/// exponential-backoff retries for transient failures on idempotent GET/HEAD
/// calls, correlation headers (`X-Request-Id`), and unified `401` session hooks.
class FuntaHttpClient extends http.BaseClient {
  static const Duration defaultTimeout = Duration(seconds: 15);
  static const int defaultMaxRetries = 2;
  static const Set<int> defaultRetryStatusCodes = {429, 502, 503, 504};

  /// Global callback invoked whenever an authenticated API request receives
  /// `401 Unauthorized` (excluding login credential errors).
  static FuntaUnauthorizedCallback? onUnauthorized;

  final http.Client _inner;
  final Duration timeout;
  final int maxRetries;
  final Set<int> retryStatusCodes;
  final FuntaRetryDelayFn _retryDelay;
  final FuntaUnauthorizedCallback? _instanceUnauthorized;

  int _requestCounter = 0;

  FuntaHttpClient({
    required http.Client inner,
    this.timeout = defaultTimeout,
    this.maxRetries = defaultMaxRetries,
    this.retryStatusCodes = defaultRetryStatusCodes,
    FuntaRetryDelayFn? retryDelay,
    FuntaUnauthorizedCallback? onUnauthorized,
  })  : _inner = inner,
        _retryDelay = retryDelay ?? _defaultRetryDelay,
        _instanceUnauthorized = onUnauthorized;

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
    if (path.endsWith('/auth/login') || path.endsWith('/auth/register')) {
      return false;
    }
    return true;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final canRetry = _isIdempotentMethod(request.method);
    final totalAttempts = canRetry ? (1 + math.max(0, maxRetries)) : 1;
    final requestId = 'ft_${DateTime.now().millisecondsSinceEpoch}_${++_requestCounter}';

    Object? lastError;
    StackTrace? lastStack;

    for (var attempt = 0; attempt < totalAttempts; attempt++) {
      final attemptRequest = _cloneRequest(request, requestId: requestId);
      try {
        final response = await _inner.send(attemptRequest).timeout(timeout);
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
    throw http.ClientException('Request failed after $totalAttempts attempts', request.url);
  }

  http.BaseRequest _cloneRequest(
    http.BaseRequest source, {
    required String requestId,
  }) {
    final cloned = http.Request(source.method, source.url)
      ..followRedirects = source.followRedirects
      ..maxRedirects = source.maxRedirects
      ..persistentConnection = source.persistentConnection;
    cloned.headers.addAll(source.headers);
    cloned.headers.putIfAbsent('X-Request-Id', () => requestId);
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
