import 'dart:typed_data';

import 'package:cloud_text_to_speech/src/microsoft/audio/audio_response_mapper.dart';
import 'package:cloud_text_to_speech/src/microsoft/audio/audio_responses.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  group('AudioResponseMapperMicrosoft', () {
    final mapper = AudioResponseMapperMicrosoft();

    test('maps 200 to AudioSuccessMicrosoft with body bytes', () {
      final bytes = Uint8List.fromList([10, 20, 30]);
      final response = http.Response.bytes(bytes, 200);
      final mapped = mapper.map(response);
      expect(mapped, isA<AudioSuccessMicrosoft>());
      expect((mapped as AudioSuccessMicrosoft).audio, bytes);
    });

    test('maps 401 to AudioFailedUnauthorizedMicrosoft', () {
      final response = http.Response('', 401);
      expect(mapper.map(response), isA<AudioFailedUnauthorizedMicrosoft>());
    });

    test('maps 429 to AudioFailedTooManyRequestMicrosoft', () {
      final response = http.Response('', 429);
      expect(mapper.map(response), isA<AudioFailedTooManyRequestMicrosoft>());
    });

    test('maps unknown status to AudioFailedUnknownErrorMicrosoft', () {
      final response = http.Response('err', 503);
      final mapped = mapper.map(response);
      expect(mapped, isA<AudioFailedUnknownErrorMicrosoft>());
      expect((mapped as AudioFailedUnknownErrorMicrosoft).code, 503);
    });
  });
}
