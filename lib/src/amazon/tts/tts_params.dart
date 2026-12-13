import 'package:cloud_text_to_speech/src/amazon/audio/audio_request_param.dart';

/// Amazon Polly synthesis request.
///
/// [rate] and [pitch] are SSML prosody strings. They are written into
/// `<prosody>` on the SSML path. Plain [text] is sent with `TextType: text`
/// and does not apply them.
///
/// Rate accepts `x-slow`, `slow`, `medium`, `fast`, `x-fast`, a percentage
/// such as `80%` or `120%`, or a relative change such as `+10%`.
/// Pitch accepts `x-low`, `low`, `medium`, `high`, `x-high`, or a relative
/// change such as `+2st`, `-10Hz`, or `+5%`.
///
/// `default` is this library's placeholder for the voice's native rate and
/// pitch. It is omitted from `<prosody>`.
///
/// [engine] is the Polly engine: `standard`, `neural`, `long-form`, or
/// `generative` (`AmazonEngine`). When omitted, `Engine` is left unset if the
/// voice supports standard or lists no engines. A non-standard engine is sent
/// only when standard is unsupported. An explicit engine must be one the voice
/// lists.
class TtsParamsAmazon extends AudioRequestParamsAmazon {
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
    super.engine,
    super.processOptions,
    super.textOptions,
    super.ssmlOptions,
  }) : super(
          rate: rate ?? 'default',
          pitch: pitch ?? 'default',
        );
}
