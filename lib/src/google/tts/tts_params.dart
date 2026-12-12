import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';
import 'package:cloud_text_to_speech/src/common/convert/process_options.dart';
import 'package:cloud_text_to_speech/src/google/audio/audio_request_param.dart';
import 'package:cloud_text_to_speech/src/google/voices/voice_model.dart';

class TtsParamsGoogle extends AudioRequestParamsGoogle {
  /// Rate is the speed at which the voice will speak.
  ///
  /// * `rate` defaults to `default` and is applied on the SSML path.
  TtsParamsGoogle({
    required VoiceGoogle voice,
    required String audioFormat,
    String? text,
    List<String>? textChunks,
    String? ssml,
    List<String>? ssmlChunks,
    String? audioStreamFormat,
    String? rate,
    String? pitch,
    ConvertProcessOptions? processOptions,
    TextOptions? textOptions,
    SsmlOptions? ssmlOptions,
  }) : super(
          voice: voice,
          audioFormat: audioFormat,
          text: text,
          textChunks: textChunks,
          ssml: ssml,
          ssmlChunks: ssmlChunks,
          audioStreamFormat: audioStreamFormat,
          rate: rate ?? 'default',
          pitch: pitch ?? 'default',
          processOptions: processOptions,
          textOptions: textOptions,
          ssmlOptions: ssmlOptions,
        );
}
