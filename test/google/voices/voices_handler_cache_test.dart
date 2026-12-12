import 'dart:convert';

import 'package:cloud_text_to_speech/src/common/cache/cache_manager.dart';
import 'package:cloud_text_to_speech/src/google/auth/authentication_types.dart';
import 'package:cloud_text_to_speech/src/google/voices/voices_handler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../support/scripted_client.dart';

void main() {
  final auth = ApiKeyAuthenticationHeaderGoogle(apiKey: 'test-key');
  const payload = '''
{"voices":[{"name":"en-US-Standard-A","ssmlGender":"FEMALE","languageCodes":["en-US"],"naturalSampleRateHertz":24000}]}
''';

  setUp(CacheInstances.destroyAll);

  tearDown(CacheInstances.destroyAll);

  test('Google voice list is served from cache on the second call', () async {
    final client = ScriptedClient((request, call) async {
      return http.StreamedResponse(
        Stream<List<int>>.value(utf8.encode(payload)),
        200,
        headers: <String, String>{'content-type': 'application/json'},
      );
    });
    final handler = VoicesHandlerGoogle();

    final first = await handler.getVoices(auth, httpClient: client);
    final second = await handler.getVoices(auth, httpClient: client);

    expect(client.calls, 1);
    expect(first.voices, isNotEmpty);
    expect(second.voices.single.code, first.voices.single.code);
    expect(VoicesHandlerGoogle.getCacheStats().entries, 1);
    expect(VoicesHandlerGoogle.getCacheStats().hitRate, greaterThan(0));
  });

  test('clearCache makes the next voice list hit HTTP', () async {
    final client = ScriptedClient((request, call) async {
      return http.StreamedResponse(
        Stream<List<int>>.value(utf8.encode(payload)),
        200,
        headers: <String, String>{'content-type': 'application/json'},
      );
    });
    final handler = VoicesHandlerGoogle();

    await handler.getVoices(auth, httpClient: client);
    VoicesHandlerGoogle.clearCache();
    final again = await handler.getVoices(auth, httpClient: client);

    expect(client.calls, 2);
    expect(again.voices.single.code, 'en-US-Standard-A');
    expect(VoicesHandlerGoogle.getCacheStats().entries, 1);
  });
}
