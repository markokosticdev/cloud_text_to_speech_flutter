import 'package:cloud_text_to_speech/src/google/audio/audio_request_param.dart';

/// Google synthesis request.
///
/// [rate] and [pitch] are SSML prosody strings. They are written into
/// `<prosody>` on the SSML path. Plain [text] is sent as `input.text` and does
/// not apply them, which is what Journey voices require.
///
/// Rate accepts `x-slow`, `slow`, `medium`, `fast`, `x-fast`, a percentage
/// such as `80%` or `120%`, or a relative change such as `+10%`.
/// Pitch accepts `x-low`, `low`, `medium`, `high`, `x-high`, or a relative
/// change such as `+2st`, `-10Hz`, or `+5%`.
///
/// `default` is this library's placeholder for the voice's native rate and
/// pitch. It is omitted from `<prosody>`.
/// These strings are not the Google `audioConfig.speakingRate` or `pitch` doubles.
class TtsParamsGoogle extends AudioRequestParamsGoogle {
  TtsParamsGoogle({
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
