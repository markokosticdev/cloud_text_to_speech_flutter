import 'package:cloud_text_to_speech/src/common/http/base_client.dart';
import 'package:cloud_text_to_speech/src/common/http/http_rate_limiter.dart';
import 'package:cloud_text_to_speech/src/microsoft/audio/audio_type_header.dart';
import 'package:cloud_text_to_speech/src/microsoft/auth/authentication_types.dart';
import 'package:cloud_text_to_speech/src/microsoft/common/config.dart';
import 'package:http/http.dart' as http;

class AudioClientMicrosoft extends BaseClient {
  AudioClientMicrosoft({
    required http.Client client,
    required AuthenticationHeaderMicrosoft authHeader,
    required AudioTypeHeaderMicrosoft audioTypeHeader,
    bool useConfigRateLimiter = true,
    int retries = 3,
    Duration retryDelay = const Duration(milliseconds: 200),
    this.algorithmGate,
  })  : _audioTypeHeader = audioTypeHeader,
        super(
          client: client,
          header: authHeader,
          retries: retries,
          retryDelay: retryDelay,
          rateLimiter: useConfigRateLimiter && ConfigMicrosoft.enableRateLimiter
              ? HttpRateLimiter(
                  minInterval: Duration(
                    milliseconds: ConfigMicrosoft.minRequestIntervalMs,
                  ),
                )
              : null,
        );

  final AudioTypeHeaderMicrosoft _audioTypeHeader;
  final RateLimitGate? algorithmGate;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final gate = algorithmGate;
    if (gate != null) {
      await gate.acquire();
    }
    request.headers[header!.type] = header!.value;
    request.headers[_audioTypeHeader.type] = _audioTypeHeader.value;
    request.headers['Content-Type'] = 'application/ssml+xml';
    return sendWithReliability(request);
  }
}
