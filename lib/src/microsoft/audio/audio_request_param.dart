import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';
import 'package:cloud_text_to_speech/src/common/convert/input_selection.dart';
import 'package:cloud_text_to_speech/src/common/convert/process_options.dart';
import 'package:cloud_text_to_speech/src/microsoft/voices/voice_model.dart';

class AudioRequestParamsMicrosoft {
  final VoiceMicrosoft voice;
  final String? text;
  final List<String>? textChunks;
  final String? ssml;
  final List<String>? ssmlChunks;
  final String audioFormat;
  final String? audioStreamFormat;
  /// SSML prosody rate. The accepted tokens are documented on TtsParamsMicrosoft.
  final String rate;

  /// SSML prosody pitch. The accepted tokens are documented on TtsParamsMicrosoft.
  final String pitch;

  /// Optional multilingual locale wrapped in `<lang xml:lang="...">`.
  ///
  /// When [voice.secondaryLocales] is present, this must be one of those values.
  final String? secondaryLocale;
  final ConvertProcessOptions processOptions;
  final TextOptions? textOptions;
  final SsmlOptions? ssmlOptions;

  AudioRequestParamsMicrosoft({
    required this.voice,
    this.text,
    this.textChunks,
    this.ssml,
    this.ssmlChunks,
    required this.audioFormat,
    this.audioStreamFormat,
    required this.rate,
    required this.pitch,
    this.secondaryLocale,
    ConvertProcessOptions? processOptions,
    this.textOptions,
    this.ssmlOptions,
  }) : processOptions = processOptions ?? ConvertProcessOptions() {
    assertExactlyOneInput(
      text: text,
      textChunks: textChunks,
      ssml: ssml,
      ssmlChunks: ssmlChunks,
    );
  }

  bool get isSsml => inputIsSsml(ssml: ssml, ssmlChunks: ssmlChunks);
}
