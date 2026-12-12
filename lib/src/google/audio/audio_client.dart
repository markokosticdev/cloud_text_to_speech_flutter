import 'package:cloud_text_to_speech/src/common/http/base_client.dart';
import 'package:cloud_text_to_speech/src/common/http/http_rate_limiter.dart';
import 'package:cloud_text_to_speech/src/google/auth/authentication_types.dart';
import 'package:cloud_text_to_speech/src/google/common/config.dart';
import 'package:http/http.dart' as http;

class AudioClientGoogle extends BaseClient {
  AudioClientGoogle(
      {required http.Client client,
      required AuthenticationHeaderGoogle authHeader})
      : super(
          client: client,
          header: authHeader,
          rateLimiter: ConfigGoogle.enableRateLimiter
              ? HttpRateLimiter(
                  minInterval:
                      Duration(milliseconds: ConfigGoogle.minRequestIntervalMs),
                )
              : null,
        );

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers[header!.type] = header!.value;
    request.headers['Content-Type'] = "application/json";

    return sendWithReliability(request);
  }
}
