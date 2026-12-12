import 'package:cloud_text_to_speech/src/amazon/common/config.dart';
import 'package:cloud_text_to_speech/src/google/common/config.dart';
import 'package:cloud_text_to_speech/src/microsoft/common/config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Provider rate-limit config', () {
    test('google config stores limiter options', () {
      ConfigGoogle.init(
        apiKey: 'api-key',
        enableRateLimiter: false,
        minRequestIntervalMs: 250,
      );

      expect(ConfigGoogle.enableRateLimiter, false);
      expect(ConfigGoogle.minRequestIntervalMs, 250);
    });

    test('microsoft config stores limiter options', () {
      ConfigMicrosoft.init(
        subscriptionKey: 'sub-key',
        region: 'eastus',
        enableRateLimiter: true,
        minRequestIntervalMs: 180,
      );

      expect(ConfigMicrosoft.enableRateLimiter, true);
      expect(ConfigMicrosoft.minRequestIntervalMs, 180);
    });

    test('amazon config stores limiter options', () {
      ConfigAmazon.init(
        keyId: 'key-id',
        accessKey: 'access-key',
        region: 'us-east-1',
        enableRateLimiter: true,
        minRequestIntervalMs: 220,
      );

      expect(ConfigAmazon.enableRateLimiter, true);
      expect(ConfigAmazon.minRequestIntervalMs, 220);
    });
  });
}
