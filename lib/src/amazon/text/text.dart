import 'package:cloud_text_to_speech/src/amazon/voices/voice_model.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';

const int amazonTextSplitLimit = 3000;

class TextAmazon extends TextBase<VoiceAmazon, TextOptions> {
  TextAmazon({
    String? text,
    List<String>? textChunks,
    required String rate,
    required String pitch,
    required VoiceAmazon voice,
    TextOptions? options,
  }) : super(
          text: text,
          textChunks: textChunks,
          rate: rate,
          pitch: pitch,
          voice: voice,
          options: options ??
              TextOptions(
                defaults:
                    const TextOptionsDefaults(splitLimit: amazonTextSplitLimit),
              ),
        );
}
