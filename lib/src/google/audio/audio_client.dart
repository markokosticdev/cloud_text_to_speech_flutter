import 'package:cloud_text_to_speech/src/common/http/base_client.dart';
import 'package:cloud_text_to_speech/src/common/http/http_rate_limiter.dart';
import 'package:cloud_text_to_speech/src/google/auth/authentication_types.dart';
import 'package:cloud_text_to_speech/src/google/common/config.dart';
import 'package:http/http.dart' as http;

class AudioClientGoogle extends BaseClient {
  AudioClientGoogle({
    required super.client,
    required AuthenticationHeaderGoogle authHeader,
    bool useConfigRateLimiter = true,
    super.retries,
    super.retryDelay,
    this.algorithmGate,
  }) : super(
          header: authHeader,
          rateLimiter: useConfigRateLimiter && ConfigGoogle.enableRateLimiter
              ? HttpRateLimiter(
                  minInterval: Duration(
                    milliseconds: ConfigGoogle.minRequestIntervalMs,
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
    request.headers[header!.type] = header!.value;
    request.headers['Content-Type'] = 'application/json';
    return sendWithReliability(request);
  }
}
