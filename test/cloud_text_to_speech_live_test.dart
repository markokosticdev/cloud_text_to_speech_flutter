import 'package:cloud_text_to_speech/cloud_text_to_speech.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/live_tts_credentials.dart';

void main() {
  final credentials = LiveTtsCredentials.load();
  var initialized = false;

  Future<void> ensureInitialized() async {
    if (initialized || !credentials.hasAnyProvider) {
      return;
    }

    TtsUniversal.init(
      provider: credentials.initialProvider,
      googleParams: credentials.googleParams,
      microsoftParams: credentials.microsoftParams,
      amazonParams: credentials.amazonParams,
      withLogs: false,
    );

    initialized = true;
  }

  VoiceUniversal pickVoice(List<VoiceUniversal> voices, String provider) {
    final providerVoices =
        voices.where((voice) => voice.provider == provider).toList();

    expect(providerVoices, isNotEmpty,
        reason: 'Expected at least one voice for provider "$provider".');

    for (final voice in providerVoices) {
      if (voice.locale.code.startsWith('en-')) {
        return voice;
      }
    }

    return providerVoices.first;
  }

  Future<List<VoiceUniversal>> fetchVoicesFor(String provider) async {
    await ensureInitialized();
    TtsUniversal.setProvider(provider);
    final response = await TtsUniversal.getVoices();

    expect(response.code, 200);
    expect(response.voices, isNotEmpty);

    return response.voices;
  }

  group('TtsUniversal live integration', () {
    for (final provider in TtsProviders.allSingle()) {
      test(
        '$provider getVoices returns at least one voice',
        () async {
          final voices = await fetchVoicesFor(provider);
          expect(
            voices.any((voice) => voice.provider == provider),
            isTrue,
          );
        },
        skip: credentials.skipReasonForProvider(provider),
      );

      test(
        '$provider convertTts returns non-empty audio',
        () async {
          final voices = await fetchVoicesFor(provider);
          final voice = pickVoice(voices, provider);

          final response = await TtsUniversal.convertTts(
            TtsParamsUniversal(
              voice: voice,
              audioFormat: AudioOutputFormatUniversal.mp3_64k,
              text: credentials.sampleText,
              rate: 'default',
              pitch: 'default',
            ),
          );

          expect(response.code, 200);
          expect(response.audio, isNotEmpty);
        },
        skip: credentials.skipReasonForProvider(provider),
      );
    }

    test(
      'combine mode aggregates voices from configured providers',
      () async {
        await ensureInitialized();
        TtsUniversal.setProvider(TtsProviders.combine);

        final response = await TtsUniversal.getVoices();
        final providersInResponse =
            response.voices.map((voice) => voice.provider).toSet();

        expect(response.code, 200);
        expect(response.voices, isNotEmpty);

        for (final provider in credentials.configuredProviders) {
          expect(providersInResponse.contains(provider), isTrue);
        }
      },
      skip: credentials.skipReasonForProvider(TtsProviders.combine),
    );
  });
}
