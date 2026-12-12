import 'dart:typed_data';

import 'package:cloud_text_to_speech/src/amazon/audio/audio_response_mapper.dart';
import 'package:cloud_text_to_speech/src/amazon/audio/audio_responses.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  group('AudioResponseMapperAmazon', () {
    final mapper = AudioResponseMapperAmazon();

    test('maps 200 to AudioSuccessAmazon with body bytes', () {
      final bytes = Uint8List.fromList([7, 8, 9]);
      final response = http.Response.bytes(bytes, 200);
      final mapped = mapper.map(response);
      expect(mapped, isA<AudioSuccessAmazon>());
      expect((mapped as AudioSuccessAmazon).audio, bytes);
    });

    test('maps 401 to AudioFailedUnauthorizedAmazon', () {
      final response = http.Response('', 401);
      expect(mapper.map(response), isA<AudioFailedUnauthorizedAmazon>());
    });

    test('maps unknown status to AudioFailedUnknownErrorAmazon', () {
      final response = http.Response('x', 500);
      final mapped = mapper.map(response);
      expect(mapped, isA<AudioFailedUnknownErrorAmazon>());
      expect((mapped as AudioFailedUnknownErrorAmazon).code, 500);
    });
  });
}
