import 'package:cloud_text_to_speech/src/common/errors/retry_handler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RetryHandler', () {
    test('marks retryable status codes', () {
      expect(RetryHandler.shouldRetryStatusCode(500), true);
      expect(RetryHandler.shouldRetryStatusCode(503), true);
      expect(RetryHandler.shouldRetryStatusCode(429), true);
      expect(RetryHandler.shouldRetryStatusCode(404), false);
    });

    test('computes exponential backoff', () {
      final base = const Duration(milliseconds: 100);
      expect(
        RetryHandler.exponentialBackoff(0, baseDelay: base),
        const Duration(milliseconds: 100),
      );
      expect(
        RetryHandler.exponentialBackoff(1, baseDelay: base),
        const Duration(milliseconds: 200),
      );
      expect(
        RetryHandler.exponentialBackoff(2, baseDelay: base),
        const Duration(milliseconds: 400),
      );
    });
  });
}
