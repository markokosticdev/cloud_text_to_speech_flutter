import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:cloud_text_to_speech/src/common/utils/helpers.dart';

class SsmlGoogle extends SsmlBase<Never, SsmlOptions> {
  SsmlGoogle({
    required String text,
    required String rate,
    required String pitch,
  }) : super(
          ssml: text,
          rate: rate,
          pitch: pitch,
          voiceId: 'google',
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
    String ssmlWithRoot =
        '<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis">'
        '<prosody rate="$rate" pitch="$pitch">'
        '$ssml'
        '</prosody>'
        '</speak>';

    return ssmlWithRoot.replaceAll(RegExp(r'\s*\n\s*'), '').replaceAllMapped(
        RegExp(r'\s*(<[^>]+>)\s*'), (match) => '${match.group(1)}');
  }

  @override
  Map<String, List<String>> get allowedElements => const {
        'audio': [
          'src',
          'clipBegin',
          'clipEnd',
          'speed',
          'repeatCount',
          'repeatDur',
          'soundLevel'
        ],
        'break': ['time', 'strength'],
        'emphasis': ['level'],
        'lang': ['xml:lang'],
        'mark': ['name'],
        'media': [
          'xml:id',
          'begin',
          'end',
          'repeatCount',
          'repeatDur',
          'soundLevel',
          'fadeInDur',
          'fadeOutDur'
        ],
        'p': [],
        'par': [],
        'phoneme': ['alphabet', 'ph'],
        's': [],
        'say-as': ['interpret-as', 'language', 'google:style', 'format', 'detail'],
        'seq': [],
        'sub': ['alias'],
      };

  String sanitizeSsml(String ssml) {
    return Helpers.sanitizeSsml(ssml, allowedElements);
  }
}
