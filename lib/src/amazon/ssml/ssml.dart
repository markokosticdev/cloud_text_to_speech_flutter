import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:cloud_text_to_speech/src/common/utils/helpers.dart';

class SsmlAmazon extends SsmlBase<Never, SsmlOptions> {
  SsmlAmazon({
    required String text,
    required String rate,
    required String pitch,
  }) : super(
          ssml: text,
          rate: rate,
          pitch: pitch,
          voiceId: 'amazon',
          options: SsmlOptions(
            defaults: const SsmlOptionsDefaults(splitLimit: 1000000),
          ),
          validateEnabled: false,
        );

  String get rawSsml {
    return ssmlRootTemplate(ssml ?? '');
  }

  String get sanitizedSsml {
    final chunks = processedSsmlChunks();
    return chunks.isEmpty ? ssmlRootTemplate('') : chunks.first;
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
