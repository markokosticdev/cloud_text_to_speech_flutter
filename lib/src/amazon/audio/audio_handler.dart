import 'dart:typed_data';

import 'package:cloud_text_to_speech/src/amazon/audio/audio_client.dart';
import 'package:cloud_text_to_speech/src/amazon/audio/audio_request_param.dart';
import 'package:cloud_text_to_speech/src/amazon/audio/audio_responses.dart';
import 'package:cloud_text_to_speech/src/amazon/common/aws_exception_mapper.dart';
import 'package:cloud_text_to_speech/src/amazon/ssml/ssml.dart';

class AudioHandlerAmazon {
  Future<AudioSuccessAmazon> getAudio(AudioRequestParamsAmazon params) async {
    final audioClient = AudioClientAmazon();

    try {
      final ssml =
          SsmlAmazon(text: params.text, rate: params.rate, pitch: params.pitch);

      final response = await audioClient.synthesizeSpeech(
        audioFormat: params.audioFormat,
        text: ssml.sanitizedSsml,
        voiceCode: params.voice.code,
        supportedEngines: params.voice.engines,
      );

      return AudioSuccessAmazon(audio: response.audioStream ?? Uint8List(0));
    } catch (error) {
      throw mapAudioExceptionAmazon(error);
    }
  }
}
