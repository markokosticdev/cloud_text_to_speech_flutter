import 'package:cloud_text_to_speech/src/common/convert/input/ssml/prosody_wrap.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';
import 'package:cloud_text_to_speech/src/microsoft/common/secondary_locale.dart';
import 'package:cloud_text_to_speech/src/microsoft/voices/voice_model.dart';

const int microsoftTextSplitLimit = 10000;

class TextMicrosoft extends TextBase<VoiceMicrosoft, TextOptions> {
  TextMicrosoft({
    super.text,
    super.textChunks,
    required super.rate,
    required super.pitch,
    required VoiceMicrosoft super.voice,
    TextOptions? options,
    this.secondaryLocale,
  }) : super(
          options: options ??
              TextOptions(
                defaults: const TextOptionsDefaults(
                    splitLimit: microsoftTextSplitLimit),
              ),
        );

  final String? secondaryLocale;

  @override
  String textRootTemplate(String text) {
    final selected = voice;
    if (selected == null) {
      throw StateError('Microsoft text processing requires a voice.');
    }
    final spoken = wrapMicrosoftSecondaryLocale(
      content: text,
      secondaryLocale: secondaryLocale,
      voice: selected,
    );
    final ssmlWithRoot = '<speak version="1.0" '
        'xmlns="http://www.w3.org/2001/10/synthesis" '
        'xml:lang="${selected.locale.code}">'
        '<voice xml:lang="${selected.locale.code}" '
        'xml:gender="${selected.gender}" '
        'name="${selected.code}">'
        '${prosodyWrap(rate, pitch, spoken)}</voice></speak>';
    return ssmlWithRoot.replaceAll(RegExp(r'\s*\n\s*'), '').replaceAllMapped(
        RegExp(r'\s*(<[^>]+>)\s*'), (match) => '${match.group(1)}');
  }
}
