import 'package:cloud_text_to_speech/src/common/convert/input/text/text_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';
import 'package:cloud_text_to_speech/src/microsoft/voices/voice_model.dart';

const int microsoftTextSplitLimit = 10000;

class TextMicrosoft extends TextBase<VoiceMicrosoft, TextOptions> {
  TextMicrosoft({
    String? text,
    List<String>? textChunks,
    required String rate,
    required String pitch,
    required VoiceMicrosoft voice,
    TextOptions? options,
  }) : super(
          text: text,
          textChunks: textChunks,
          rate: rate,
          pitch: pitch,
          voice: voice,
          options: options ??
              TextOptions(
                defaults: const TextOptionsDefaults(
                    splitLimit: microsoftTextSplitLimit),
              ),
        );

  @override
  String textRootTemplate(String text) {
    final selected = voice;
    if (selected == null) {
      throw StateError('Microsoft text processing requires a voice.');
    }
    final ssmlWithRoot = '<speak version="1.0" '
        'xmlns="http://www.w3.org/2001/10/synthesis" '
        'xml:lang="${selected.locale.code}">'
        '<voice xml:lang="${selected.locale.code}" '
        'xml:gender="${selected.gender}" '
        'name="${selected.code}">'
        '<prosody rate="$rate" pitch="$pitch">'
        '$text'
        '</prosody></voice></speak>';
    return ssmlWithRoot.replaceAll(RegExp(r'\s*\n\s*'), '').replaceAllMapped(
        RegExp(r'\s*(<[^>]+>)\s*'), (match) => '${match.group(1)}');
  }
}
