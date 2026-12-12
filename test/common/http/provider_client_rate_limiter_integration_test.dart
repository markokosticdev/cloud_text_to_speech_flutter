import 'package:cloud_text_to_speech/src/google/auth/authentication_types.dart';
import 'package:cloud_text_to_speech/src/google/common/config.dart';
import 'package:cloud_text_to_speech/src/google/voices/voices_client.dart';
import 'package:cloud_text_to_speech/src/microsoft/audio/audio_client.dart';
import 'package:cloud_text_to_speech/src/microsoft/audio/audio_type_header.dart';
import 'package:cloud_text_to_speech/src/microsoft/auth/authentication_types.dart';
import 'package:cloud_text_to_speech/src/microsoft/common/config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class _OkClient extends http.BaseClient {
  int calls = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    calls++;
    return http.StreamedResponse(Stream<List<int>>.value(<int>[]), 200);
  }
}

Future<int> _measureSecondRequestDelay(
  Future<http.StreamedResponse> Function(http.Request request) sendFn,
) async {
  await sendFn(http.Request('GET', Uri.parse('https://example.com/one')));
  final watch = Stopwatch()..start();
  await sendFn(http.Request('GET', Uri.parse('https://example.com/two')));
  watch.stop();
  return watch.elapsedMilliseconds;
}

void main() {
  group('Provider client limiter integration', () {
    test('google voices client applies limiter when enabled', () async {
      final innerEnabled = _OkClient();
      ConfigGoogle.init(
        apiKey: 'api-key',
        enableRateLimiter: true,
        minRequestIntervalMs: 30,
      );
      final enabledClient = VoicesClientGoogle(
        client: innerEnabled,
        header: ApiKeyAuthenticationHeaderGoogle(apiKey: 'api-key'),
      );
      final enabledDelay = await _measureSecondRequestDelay(
        (request) => enabledClient.send(request),
      );

      expect(enabledDelay >= 20, true);
      expect(innerEnabled.calls, 2);
    });

    test('microsoft audio client applies limiter when enabled', () async {
      final innerEnabled = _OkClient();
      ConfigMicrosoft.init(
        subscriptionKey: 'sub-key',
        region: 'eastus',
        enableRateLimiter: true,
        minRequestIntervalMs: 30,
      );
      final enabledClient = AudioClientMicrosoft(
        client: innerEnabled,
        authHeader: SubscriptionKeyAuthenticationHeaderMicrosoft(
          subscriptionKey: 'sub-key',
        ),
        audioTypeHeader:
            AudioTypeHeaderMicrosoft(audioFormat: 'audio-16khz-32kbitrate-mono-mp3'),
      );
      final enabledDelay = await _measureSecondRequestDelay(
        (request) => enabledClient.send(request),
      );

      expect(enabledDelay >= 20, true);
      expect(innerEnabled.calls, 2);
    });
  });
}
