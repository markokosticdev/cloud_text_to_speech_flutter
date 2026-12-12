import 'package:cloud_text_to_speech/src/amazon/audio/audio_request_param.dart';

class TtsParamsAmazon extends AudioRequestParamsAmazon {
  /// Rate is the speed at which the voice will speak.
  ///
  /// * `rate` defaults to `default` and is applied on the SSML path.
  TtsParamsAmazon({
    required super.voice,
    required super.audioFormat,
    super.text,
    super.textChunks,
    super.ssml,
    super.ssmlChunks,
    super.audioStreamFormat,
    String? rate,
    String? pitch,
    super.processOptions,
    super.textOptions,
    super.ssmlOptions,
  }) : super(
          rate: rate ?? 'default',
          pitch: pitch ?? 'default',
        );
}
