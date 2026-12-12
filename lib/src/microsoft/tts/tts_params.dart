import 'package:cloud_text_to_speech/src/microsoft/audio/audio_request_param.dart';

class TtsParamsMicrosoft extends AudioRequestParamsMicrosoft {
  /// Rate is the speed at which the voice will speak.
  ///
  /// * `rate` defaults to `default`.
  TtsParamsMicrosoft({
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
