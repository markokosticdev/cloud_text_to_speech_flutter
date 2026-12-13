import 'package:cloud_text_to_speech/src/microsoft/audio/audio_request_param.dart';

/// Microsoft synthesis request.
///
/// [rate] and [pitch] are SSML prosody strings. Text and SSML are both wrapped
/// in `<prosody>`, so the values apply to either input.
///
/// Rate accepts `x-slow`, `slow`, `medium`, `fast`, `x-fast`, a percentage
/// such as `80%` or `120%`, or a relative change such as `+10%`.
/// Pitch accepts `x-low`, `low`, `medium`, `high`, `x-high`, or a relative
/// change such as `+2st`, `-10Hz`, or `+5%`.
///
/// `default` is this library's placeholder for the voice's native rate and
/// pitch. It is omitted from `<prosody>`.
///
/// [secondaryLocale] wraps the spoken content in `<lang xml:lang="...">` for a
/// multilingual voice. When the voice lists secondary locales, the value must
/// be one of them.
class TtsParamsMicrosoft extends AudioRequestParamsMicrosoft {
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
    super.secondaryLocale,
    super.processOptions,
    super.textOptions,
    super.ssmlOptions,
  }) : super(
          rate: rate ?? 'default',
          pitch: pitch ?? 'default',
        );
}
