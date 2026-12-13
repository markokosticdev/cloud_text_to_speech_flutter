import 'package:cloud_text_to_speech/src/common/http/http_rate_limiter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('provider rate defaults follow the published quotas', () {
    expect(ProviderRateLimits.google.maxRequests, 1000);
    expect(ProviderRateLimits.google.windowMs, 60000);

    expect(ProviderRateLimits.microsoft.maxRequests, 30);
    expect(ProviderRateLimits.microsoft.windowMs, 1000);

    expect(ProviderRateLimits.amazon.maxRequests, 8);
    expect(ProviderRateLimits.amazon.windowMs, 1000);
    expect(ProviderRateLimits.amazon.burstLimit, 10);
  });
}
