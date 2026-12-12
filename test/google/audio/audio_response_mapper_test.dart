import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_text_to_speech/src/google/audio/audio_response_mapper.dart';
import 'package:cloud_text_to_speech/src/google/audio/audio_responses.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  group('AudioResponseMapperGoogle', () {
    final mapper = AudioResponseMapperGoogle();

    test('maps 200 to AudioSuccessGoogle with decoded audio', () {
      final raw = Uint8List.fromList([1, 2, 3, 255]);
      final body = jsonEncode({'audioContent': base64Encode(raw)});
      final response = http.Response(body, 200);
      final mapped = mapper.map(response);
      expect(mapped, isA<AudioSuccessGoogle>());
      expect((mapped as AudioSuccessGoogle).audio, raw);
    });

    test('maps 401 to AudioFailedUnauthorizedGoogle', () {
      final response = http.Response('', 401);
      expect(mapper.map(response), isA<AudioFailedUnauthorizedGoogle>());
    });

    test('maps 429 to AudioFailedTooManyRequestGoogle', () {
      final response = http.Response('', 429);
      expect(mapper.map(response), isA<AudioFailedTooManyRequestGoogle>());
    });

    test('maps 502 to AudioFailedBadGatewayGoogle', () {
      final response = http.Response('', 502);
      expect(mapper.map(response), isA<AudioFailedBadGatewayGoogle>());
    });

    test('maps unknown status to AudioFailedUnknownErrorGoogle', () {
      final response = http.Response('oops', 503);
      final mapped = mapper.map(response);
      expect(mapped, isA<AudioFailedUnknownErrorGoogle>());
      expect((mapped as AudioFailedUnknownErrorGoogle).code, 503);
    });
  });
}
