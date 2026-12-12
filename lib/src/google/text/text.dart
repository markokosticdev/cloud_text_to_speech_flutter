import 'package:cloud_text_to_speech/src/common/convert/input/text/text_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';

const int googleTextSplitLimit = 5000;

class TextGoogle extends TextBase<Never, TextOptions> {
  TextGoogle({
    String? text,
    List<String>? textChunks,
    required String rate,
    required String pitch,
    TextOptions? options,
  }) : super(
          text: text,
          textChunks: textChunks,
          rate: rate,
          pitch: pitch,
          voiceId: 'google',
          options: options ??
              TextOptions(
                defaults:
                    const TextOptionsDefaults(splitLimit: googleTextSplitLimit),
              ),
        );
}
