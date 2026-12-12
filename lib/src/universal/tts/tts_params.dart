import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';
import 'package:cloud_text_to_speech/src/common/convert/input_selection.dart';
import 'package:cloud_text_to_speech/src/common/convert/process_options.dart';
import 'package:cloud_text_to_speech/src/universal/audio/audio_output_format_mapper.dart';
import 'package:cloud_text_to_speech/src/universal/audio/audio_output_stream_format_mapper.dart';
import 'package:cloud_text_to_speech/src/universal/voices/voice_model.dart';

class TtsParamsUniversal {
  final VoiceUniversal voice;
  final String? text;
  final List<String>? textChunks;
  final String? ssml;
  final List<String>? ssmlChunks;
  final String audioFormat;
  final String? audioStreamFormat;
  final String rate;
  final String pitch;
  final ConvertProcessOptions processOptions;
  final AudioOutputFormatMapperUniversal audioFormatMapper;
  final AudioOutputStreamFormatMapperUniversal audioStreamFormatMapper;
  final TextOptions? textOptions;
  final SsmlOptions? ssmlOptions;

  TtsParamsUniversal({
    required this.voice,
    this.text,
    this.textChunks,
    this.ssml,
    this.ssmlChunks,
    required this.audioFormat,
    this.audioStreamFormat,
    required this.rate,
    required this.pitch,
    ConvertProcessOptions? processOptions,
    AudioOutputFormatMapperUniversal? audioFormatMapper,
    AudioOutputStreamFormatMapperUniversal? audioStreamFormatMapper,
    this.textOptions,
    this.ssmlOptions,
  })  : processOptions = processOptions ?? ConvertProcessOptions(),
        audioFormatMapper =
            audioFormatMapper ?? const AudioOutputFormatMapperUniversal(),
        audioStreamFormatMapper = audioStreamFormatMapper ??
            const AudioOutputStreamFormatMapperUniversal() {
    assertExactlyOneInput(
      text: text,
      textChunks: textChunks,
      ssml: ssml,
      ssmlChunks: ssmlChunks,
    );
  }
}
