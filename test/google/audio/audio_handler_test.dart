import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_text_to_speech/src/common/convert/process_options.dart';
import 'package:cloud_text_to_speech/src/common/locale/locale_model.dart';
import 'package:cloud_text_to_speech/src/google/audio/audio_handler.dart';
import 'package:cloud_text_to_speech/src/google/audio/audio_output_format.dart';
import 'package:cloud_text_to_speech/src/google/auth/authentication_types.dart';
import 'package:cloud_text_to_speech/src/google/tts/tts_params.dart';
import 'package:cloud_text_to_speech/src/google/voices/voice_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/scripted_client.dart';

void main() {
  VoiceGoogle voice(String code) {
    return VoiceGoogle(
      engines: const <String>['standard'],
      code: code,
      name: code,
      nativeName: code,
      gender: 'FEMALE',
      locale: VoiceLocale.code(code: 'en-US'),
    );
  }

  final auth = ApiKeyAuthenticationHeaderGoogle(apiKey: 'test-key');

  group('AudioHandlerGoogle', () {
    test('sends plain text and joins chunk audio in order', () async {
      final client = ScriptedClient((request, call) async {
        return googleAudio(call == 1 ? <int>[1, 2] : <int>[3, 4]);
      });
      final handler = AudioHandlerGoogle();
      final result = await handler.getAudio(
        TtsParamsGoogle(
          voice: voice('en-US-Journey-F'),
          audioFormat: AudioOutputFormatGoogle.mp3,
          text: repeatedSentence(400),
          rate: 'slow',
          pitch: 'high',
          processOptions: ConvertProcessOptions(processAsync: false),
        ),
        auth,
        httpClient: client,
      );

      expect(client.calls, greaterThan(1));
      expect(result.audio, Uint8List.fromList(<int>[1, 2, 3, 4]));
      final firstBody = jsonDecode(client.bodies.first) as Map<String, dynamic>;
      final input = firstBody['input'] as Map<String, dynamic>;
      expect(input.containsKey('ssml'), false);
      expect(input['text'], isA<String>());
      expect((input['text'] as String).contains('<speak'), false);
    });

    test('sends each SSML chunk as ssml input', () async {
      final client = ScriptedClient((request, call) async {
        return googleAudio(<int>[call]);
      });
      final handler = AudioHandlerGoogle();
      final result = await handler.getAudio(
        TtsParamsGoogle(
          voice: voice('en-US-Standard-A'),
          audioFormat: AudioOutputFormatGoogle.mp3,
          ssmlChunks: const <String>['Hello.', 'World.'],
          rate: 'medium',
          pitch: 'medium',
          processOptions: ConvertProcessOptions(processAsync: false),
        ),
        auth,
        httpClient: client,
      );

      expect(client.calls, 2);
      expect(result.audio, Uint8List.fromList(<int>[1, 2]));
      for (final bodyText in client.bodies) {
        final body = jsonDecode(bodyText) as Map<String, dynamic>;
        final input = body['input'] as Map<String, dynamic>;
        expect(input.containsKey('text'), false);
        expect(input['ssml'], contains('<speak'));
        expect(input['ssml'], contains('rate="medium"'));
      }
    });
  });
}
