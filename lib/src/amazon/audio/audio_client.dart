import 'package:cloud_text_to_speech/src/amazon/auth/request_signer.dart';
import 'package:cloud_text_to_speech/src/common/http/base_client.dart';
import 'package:cloud_text_to_speech/src/common/http/http_rate_limiter.dart';
import 'package:http/http.dart' as http;

import '../common/config.dart';

class AudioClientAmazon extends BaseClient {
  AudioClientAmazon({
    required super.client,
    bool useConfigRateLimiter = true,
    super.retries,
    super.retryDelay,
    this.algorithmGate,
  }) : super(
          rateLimiter: useConfigRateLimiter && ConfigAmazon.enableRateLimiter
              ? HttpRateLimiter(
                  minInterval: Duration(
                    milliseconds: ConfigAmazon.minRequestIntervalMs,
                  ),
                )
              : null,
        );

  final RateLimitGate? algorithmGate;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final gate = algorithmGate;
    if (gate != null) {
      await gate.acquire();
    }
    request.headers['Content-Type'] = 'application/json';
    signAmazonRequest(request);
    return sendWithReliability(request);
  }
}
