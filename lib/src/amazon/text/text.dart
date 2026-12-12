import 'package:cloud_text_to_speech/src/amazon/voices/voice_model.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';

const int amazonTextSplitLimit = 3000;

class TextAmazon extends TextBase<VoiceAmazon, TextOptions> {
  TextAmazon({
    super.text,
    super.textChunks,
    required super.rate,
    required super.pitch,
    required VoiceAmazon super.voice,
    TextOptions? options,
  }) : super(
          options: options ??
              TextOptions(
                defaults:
                    const TextOptionsDefaults(splitLimit: amazonTextSplitLimit),
              ),
        );
}
