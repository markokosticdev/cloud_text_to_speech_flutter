import 'package:cloud_text_to_speech/src/common/http/http_rate_limiter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HttpRateLimiter', () {
    test('enforces minimum interval between acquires', () async {
      final limiter = HttpRateLimiter(
        minInterval: const Duration(milliseconds: 25),
      );

      await limiter.acquire();
      final watch = Stopwatch()..start();
      await limiter.acquire();
      watch.stop();

      expect(watch.elapsedMilliseconds >= 20, true);
    });
  });
}
