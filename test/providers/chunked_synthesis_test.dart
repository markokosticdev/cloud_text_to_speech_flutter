import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_text_to_speech/src/amazon/audio/audio_handler.dart';
import 'package:cloud_text_to_speech/src/amazon/audio/audio_output_format.dart';
import 'package:cloud_text_to_speech/src/amazon/common/config.dart';
import 'package:cloud_text_to_speech/src/amazon/tts/tts_params.dart';
import 'package:cloud_text_to_speech/src/amazon/voices/voice_model.dart';
import 'package:cloud_text_to_speech/src/common/convert/process_options.dart';
import 'package:cloud_text_to_speech/src/common/locale/locale_model.dart';
import 'package:cloud_text_to_speech/src/microsoft/audio/audio_handler.dart';
import 'package:cloud_text_to_speech/src/microsoft/audio/audio_output_format.dart';
import 'package:cloud_text_to_speech/src/microsoft/auth/authentication_types.dart';
import 'package:cloud_text_to_speech/src/microsoft/common/config.dart';
import 'package:cloud_text_to_speech/src/microsoft/tts/tts_params.dart';
import 'package:cloud_text_to_speech/src/microsoft/voices/voice_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/scripted_client.dart';

void main() {
  setUpAll(() {
    ConfigMicrosoft.init(
      subscriptionKey: 'test-subscription-key',
      region: 'eastus',
      enableRateLimiter: false,
    );
    ConfigAmazon.init(
      keyId: 'test-key-id',
      accessKey: 'test-access-key',
      region: 'us-east-1',
      enableRateLimiter: false,
    );
  });

  test('Microsoft synthesizes every text chunk and joins audio', () async {
    final client = ScriptedClient((request, call) async {
      return bytesResponse(<int>[10 + call]);
    });
    final voice = VoiceMicrosoft(
      engines: const <String>['neural'],
      code: 'en-US-AriaNeural',
      name: 'Aria',
      nativeName: 'Aria',
      gender: 'Female',
      locale: VoiceLocale.code(code: 'en-US'),
    );
    final result = await AudioHandlerMicrosoft().getAudio(
      TtsParamsMicrosoft(
        voice: voice,
        audioFormat: AudioOutputFormatMicrosoft.audio16Khz32kBitrateMonoMp3,
        textChunks: const <String>['Hello.', 'World.'],
        processOptions: ConvertProcessOptions(processAsync: false),
      ),
      SubscriptionKeyAuthenticationHeaderMicrosoft(
        subscriptionKey: 'test-subscription-key',
      ),
      httpClient: client,
    );

    expect(client.calls, 2);
    expect(result.audio, Uint8List.fromList(<int>[11, 12]));
    expect(_header(client.headers.first, 'user-agent'), 'cloud_text_to_speech');
    expect(client.bodies.first, contains('<speak'));
    expect(client.bodies.first, contains('Hello.'));
    expect(client.bodies.last, contains('World.'));
  });

  test('Amazon plain text uses TextType text and joins chunk audio', () async {
    final client = ScriptedClient((request, call) async {
      return bytesResponse(<int>[call]);
    });
    final voice = VoiceAmazon(
      engines: const <String>['neural'],
      code: 'Joanna',
      name: 'Joanna',
      nativeName: 'Joanna',
      gender: 'Female',
      locale: VoiceLocale.code(code: 'en-US'),
    );
    final result = await AudioHandlerAmazon().getAudio(
      TtsParamsAmazon(
        voice: voice,
        audioFormat: AudioOutputFormatAmazon.mp3,
        textChunks: const <String>['Hello.', 'World.'],
        processOptions: ConvertProcessOptions(processAsync: false),
      ),
      httpClient: client,
    );

    expect(client.calls, 2);
    expect(result.audio, Uint8List.fromList(<int>[1, 2]));
    final first = jsonDecode(client.bodies.first) as Map<String, dynamic>;
    final second = jsonDecode(client.bodies.last) as Map<String, dynamic>;
    expect(first['TextType'], 'text');
    expect(first['Engine'], 'neural');
    expect(second['Engine'], 'neural');
    expect(first['Text'], 'Hello.');
    expect(second['Text'], 'World.');
    expect(_authorization(client.headers.first), startsWith('AWS4-HMAC-SHA256'));
    expect(_authorization(client.headers.last), startsWith('AWS4-HMAC-SHA256'));
  });

  test('Amazon SSML uses TextType ssml', () async {
    final client = ScriptedClient((request, call) async {
      return bytesResponse(<int>[7]);
    });
    final voice = VoiceAmazon(
      engines: const <String>['neural'],
      code: 'Joanna',
      name: 'Joanna',
      nativeName: 'Joanna',
      gender: 'Female',
      locale: VoiceLocale.code(code: 'en-US'),
    );
    await AudioHandlerAmazon().getAudio(
      TtsParamsAmazon(
        voice: voice,
        audioFormat: AudioOutputFormatAmazon.mp3,
        ssml: 'Hello.',
        rate: 'fast',
        pitch: 'low',
        processOptions: ConvertProcessOptions(processAsync: false),
      ),
      httpClient: client,
    );

    final body = jsonDecode(client.bodies.single) as Map<String, dynamic>;
    expect(body['TextType'], 'ssml');
    expect(body['Engine'], 'neural');
    expect(body['Text'], contains('<prosody'));
    expect(body['Text'], contains('rate="fast"'));
    expect(body['Text'], contains('pitch="low"'));
    expect(_authorization(client.headers.single), startsWith('AWS4-HMAC-SHA256'));
  });

  test('Amazon sends the requested engine when the voice lists it', () async {
    final client = ScriptedClient((request, call) async {
      return bytesResponse(<int>[1]);
    });
    final voice = VoiceAmazon(
      engines: const <String>['standard', 'neural', 'long-form', 'generative'],
      code: 'Joanna',
      name: 'Joanna',
      nativeName: 'Joanna',
      gender: 'Female',
      locale: VoiceLocale.code(code: 'en-US'),
    );
    await AudioHandlerAmazon().getAudio(
      TtsParamsAmazon(
        voice: voice,
        audioFormat: AudioOutputFormatAmazon.mp3,
        text: 'Hello.',
        engine: 'generative',
      ),
      httpClient: client,
    );
    final body = jsonDecode(client.bodies.single) as Map<String, dynamic>;
    expect(body['Engine'], 'generative');
  });

  test('Amazon rejects an engine the voice does not list', () {
    final voice = VoiceAmazon(
      engines: const <String>['neural'],
      code: 'Joanna',
      name: 'Joanna',
      nativeName: 'Joanna',
      gender: 'Female',
      locale: VoiceLocale.code(code: 'en-US'),
    );
    expect(
      AudioHandlerAmazon().getAudio(
        TtsParamsAmazon(
          voice: voice,
          audioFormat: AudioOutputFormatAmazon.mp3,
          text: 'Hello.',
          engine: 'standard',
        ),
        httpClient: ScriptedClient((request, call) async {
          return bytesResponse(<int>[1]);
        }),
      ),
      throwsArgumentError,
    );
  });

  test('Amazon omits Engine when the voice lists none', () async {
    final client = ScriptedClient((request, call) async {
      return bytesResponse(<int>[1]);
    });
    final voice = VoiceAmazon(
      engines: const <String>[],
      code: 'Joanna',
      name: 'Joanna',
      nativeName: 'Joanna',
      gender: 'Female',
      locale: VoiceLocale.code(code: 'en-US'),
    );
    await AudioHandlerAmazon().getAudio(
      TtsParamsAmazon(
        voice: voice,
        audioFormat: AudioOutputFormatAmazon.mp3,
        text: 'Hello.',
      ),
      httpClient: client,
    );
    final body = jsonDecode(client.bodies.single) as Map<String, dynamic>;
    expect(body.containsKey('Engine'), false);
  });

  test('Amazon mulaw uses the 8000 Hz sample rate', () async {
    final client = ScriptedClient((request, call) async {
      return bytesResponse(<int>[1]);
    });
    final voice = VoiceAmazon(
      engines: const <String>['standard'],
      code: 'Joanna',
      name: 'Joanna',
      nativeName: 'Joanna',
      gender: 'Female',
      locale: VoiceLocale.code(code: 'en-US'),
    );
    await AudioHandlerAmazon().getAudio(
      TtsParamsAmazon(
        voice: voice,
        audioFormat: AudioOutputFormatAmazon.mulaw,
        text: 'Hello.',
      ),
      httpClient: client,
    );
    final body = jsonDecode(client.bodies.single) as Map<String, dynamic>;
    expect(body['OutputFormat'], 'mulaw');
    expect(body['SampleRate'], '8000');
    expect(body.containsKey('Engine'), false);
  });

  test('Amazon rejects more than 3000 billed characters', () {
    final voice = VoiceAmazon(
      engines: const <String>['neural'],
      code: 'Joanna',
      name: 'Joanna',
      nativeName: 'Joanna',
      gender: 'Female',
      locale: VoiceLocale.code(code: 'en-US'),
    );
    expect(
      AudioHandlerAmazon().getAudio(
        TtsParamsAmazon(
          voice: voice,
          audioFormat: AudioOutputFormatAmazon.mp3,
          textChunks: <String>['a' * 3001],
        ),
        httpClient: ScriptedClient((request, call) async {
          return bytesResponse(<int>[1]);
        }),
      ),
      throwsArgumentError,
    );
  });
}

String _authorization(Map<String, String> headers) {
  return _header(headers, 'authorization') ?? '';
}

String? _header(Map<String, String> headers, String name) {
  for (final entry in headers.entries) {
    if (entry.key.toLowerCase() == name) return entry.value;
  }
  return null;
}
