// ignore_for_file: implementation_imports

import 'dart:typed_data';

import 'package:aws_client/src/shared/shared.dart' as aws;
import 'package:cloud_text_to_speech/src/amazon/common/config.dart';

class AudioClientAmazon {
  Future<Uint8List> synthesizeSpeech({
    required String audioFormat,
    required String text,
    required String voiceCode,
    required List<String> supportedEngines,
  }) async {
    final protocol = aws.RestJsonProtocol(
      service: const aws.ServiceMetadata(endpointPrefix: 'polly'),
      region: ConfigAmazon.region,
      credentials: ConfigAmazon.credentials,
    );

    try {
      final response = await protocol.sendRaw(
        method: 'POST',
        requestUri: '/v1/speech',
        exceptionFnMap: const <String, aws.AwsExceptionFn>{},
        payload: <String, dynamic>{
          'OutputFormat': audioFormat,
          'Text': text,
          'TextType': 'ssml',
          'VoiceId': voiceCode,
          if (_resolveEngine(supportedEngines) case final engine?)
            'Engine': engine,
        },
      );

      return await response.stream.toBytes();
    } finally {
      protocol.close();
    }
  }

  String? _resolveEngine(List<String> supportedEngines) {
    const preferredOrder = <String>[
      'standard',
      'neural',
      'long-form',
      'generative',
    ];

    for (final engineName in preferredOrder) {
      if (supportedEngines.contains(engineName)) {
        return engineName;
      }
    }

    return supportedEngines.isEmpty ? null : supportedEngines.first;
  }
}
