import 'package:cloud_text_to_speech/src/common/errors/retry_handler.dart';
import 'package:cloud_text_to_speech/src/common/http/base_header.dart';
import 'package:cloud_text_to_speech/src/common/http/http_interceptors.dart';
import 'package:cloud_text_to_speech/src/common/http/http_rate_limiter.dart';
import 'package:http/http.dart' as http;
import 'package:http/retry.dart';

abstract class BaseClient extends http.BaseClient {
  BaseClient({
    required http.Client client,
    BaseHeader? header,
    int retries = 3,
    Duration retryDelay = const Duration(milliseconds: 200),
    HttpRateLimiter? rateLimiter,
    List<RequestInterceptor>? interceptors,
  })
      : _header = header,
        _rateLimiter = rateLimiter,
        _interceptor = HttpInterceptors.compose(interceptors ?? const []),
        _client = RetryClient(
          client,
          retries: retries,
          when: (response) =>
              RetryHandler.shouldRetryStatusCode(response.statusCode),
          delay: (attempt) =>
              RetryHandler.exponentialBackoff(attempt, baseDelay: retryDelay),
        );

  final BaseHeader? _header;
  final HttpRateLimiter? _rateLimiter;
  final RequestInterceptor _interceptor;
  final RetryClient _client;

  BaseHeader? get header => _header;

  http.Client get client => _client;

  Future<http.StreamedResponse> sendWithReliability(http.BaseRequest request) async {
    _interceptor(request);
    final limiter = _rateLimiter;
    if (limiter != null) {
      await limiter.acquire();
    }
    return client.send(request);
  }
}
