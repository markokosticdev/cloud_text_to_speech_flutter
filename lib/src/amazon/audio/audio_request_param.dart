import 'package:cloud_text_to_speech/src/amazon/voices/voice_model.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';
import 'package:cloud_text_to_speech/src/common/convert/input_selection.dart';
import 'package:cloud_text_to_speech/src/common/convert/process_options.dart';

class AudioRequestParamsAmazon {
  final VoiceAmazon voice;
  final String? text;
  final List<String>? textChunks;
  final String? ssml;
  final List<String>? ssmlChunks;
  final String audioFormat;
  final String? audioStreamFormat;
  final String rate;
  final String pitch;

  /// Polly `Engine`. When omitted, `Engine` is left unset if the voice supports
  /// standard or lists no engines. A non-standard engine is sent only when
  /// standard is unsupported.
  final String? engine;
  final ConvertProcessOptions processOptions;
  final TextOptions? textOptions;
  final SsmlOptions? ssmlOptions;

  AudioRequestParamsAmazon({
    required this.voice,
    this.text,
    this.textChunks,
    this.ssml,
    this.ssmlChunks,
    required this.audioFormat,
    this.audioStreamFormat,
    required this.rate,
    required this.pitch,
    this.engine,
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
