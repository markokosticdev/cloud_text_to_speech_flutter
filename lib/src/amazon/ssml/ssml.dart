import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:cloud_text_to_speech/src/common/utils/helpers.dart';

const int amazonSsmlSplitLimit = 3000;

class SsmlAmazon extends SsmlBase<Never, SsmlOptions> {
  SsmlAmazon({
    String? text,
    String? ssml,
    List<String>? ssmlChunks,
    required String rate,
    required String pitch,
    SsmlOptions? options,
    bool validateEnabled = true,
    SsmlValidationMode validationMode = SsmlValidationMode.warn,
  }) : super(
          ssml: ssml ?? text,
          ssmlChunks: ssmlChunks,
          rate: rate,
          pitch: pitch,
          voiceId: 'amazon',
          options: options ??
              SsmlOptions(
                defaults:
                    const SsmlOptionsDefaults(splitLimit: amazonSsmlSplitLimit),
              ),
          validateEnabled: validateEnabled,
          validationMode: validationMode,
        );

  String get rawSsml {
    return ssmlRootTemplate(ssml ?? '');
  }

  String get sanitizedSsml {
    final chunks = processedSsmlChunks();
    if (chunks.isEmpty) return ssmlRootTemplate('');
    if (chunks.length == 1) return chunks.single;
    throw StateError(
      'SSML produced ${chunks.length} chunks. Synthesize each chunk and join the audio.',
    );
  }

  @override
  String ssmlRootTemplate(String ssml) {
    String ssmlWithRoot = '<speak version="1.0" '
        'xmlns="http://www.w3.org/2001/10/synthesis">'
        '<prosody rate="$rate" pitch="$pitch">'
        '$ssml'
        '</prosody></speak>';

    return ssmlWithRoot.replaceAll(RegExp(r'\s*\n\s*'), '').replaceAllMapped(
        RegExp(r'\s*(<[^>]+>)\s*'), (match) => '${match.group(1)}');
  }

  @override
  Map<String, List<String>> get allowedElements => const {
        'amazon:domain': ['name'],
        'amazon:effect': ['name', 'phonation', 'vocal-tract-length'],
        'break': ['time', 'strength'],
        'emphasis': ['level'],
        'lang': [],
        'mark': [],
        'p': [],
        'phoneme': [],
        's': [],
        'say-as': [],
        'sub': [],
        'w': [],
      };

  String sanitizeSsml(String ssml) {
    return Helpers.sanitizeSsml(ssml, allowedElements);
  }
}
