import 'package:aws_client/polly_2016_06_10.dart' as polly;

import 'package:cloud_text_to_speech/src/amazon/common/config.dart';

class AudioClientAmazon {
  Future<polly.SynthesizeSpeechOutput> synthesizeSpeech({
    required String audioFormat,
    required String text,
    required String voiceCode,
    required List<String> supportedEngines,
  }) async {
    final client = polly.Polly(
      region: ConfigAmazon.region,
      credentials: ConfigAmazon.credentials,
    );

    try {
      return await client.synthesizeSpeech(
        outputFormat: polly.OutputFormat.fromString(audioFormat),
        text: text,
        textType: polly.TextType.ssml,
        voiceId: polly.VoiceId.fromString(voiceCode),
        engine: _resolveEngine(supportedEngines),
      );
    } finally {
      client.close();
    }
  }

  polly.Engine? _resolveEngine(List<String> supportedEngines) {
    const preferredOrder = <String>[
      'standard',
      'neural',
      'long-form',
      'generative',
    ];

    for (final engineName in preferredOrder) {
      if (supportedEngines.contains(engineName)) {
        return polly.Engine.fromString(engineName);
      }
    }

    return supportedEngines.isEmpty
        ? null
        : polly.Engine.fromString(supportedEngines.first);
  }
}
