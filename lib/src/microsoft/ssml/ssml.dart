import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:cloud_text_to_speech/src/common/utils/helpers.dart';
import 'package:cloud_text_to_speech/src/microsoft/voices/voice_model.dart';

class SsmlMicrosoft extends SsmlBase<VoiceMicrosoft, SsmlOptions> {
  SsmlMicrosoft(
      {required this.text,
      required this.rate,
      required this.pitch,
      required this.voice})
      : super(
          ssml: text,
          rate: rate,
          pitch: pitch,
          voice: voice,
          options: SsmlOptions(
            defaults: const SsmlOptionsDefaults(splitLimit: 1000000),
          ),
          validateEnabled: false,
        );

  final String text;
  final String rate;
  final String pitch;
  final VoiceMicrosoft voice;

  String get rawSsml {
    return ssmlRootTemplate(text);
  }

  String get sanitizedSsml {
    final chunks = processedSsmlChunks();
    return chunks.isEmpty ? ssmlRootTemplate('') : chunks.first;
  }

  @override
  String ssmlRootTemplate(String ssml) {
    String ssmlWithRoot = '<speak version="1.0" '
        'xmlns="http://www.w3.org/2001/10/synthesis" '
        'xml:lang="${voice.locale.code}">'
        '<voice xml:lang="${voice.locale.code}" '
        'xml:gender="${voice.gender}" '
        'name="${voice.code}">'
        '<prosody rate="$rate" pitch="$pitch">'
        '$ssml'
        '</prosody></voice></speak>';

    return ssmlWithRoot.replaceAll(RegExp(r'\s*\n\s*'), '').replaceAllMapped(
        RegExp(r'\s*(<[^>]+>)\s*'), (match) => '${match.group(1)}');
  }

  @override
  Map<String, List<String>> get allowedElements => const {
        'audio': ['src'],
        'bookmark': ['mark'],
        'break': ['time', 'strength'],
        'emphasis': ['level'],
        'lang': ['xml:lang'],
        'lexicon': ['uri'],
        'math': ['xmlns'],
        'mstts:audioduration': ['value'],
        'mstts:express-as': ['style', 'styledegree', 'role'],
        'mstts:silence': ['type', 'value'],
        'mstts:viseme': ['type'],
        'p': [],
        'phoneme': ['alphabet', 'ph'],
        's': [],
        'say-as': ['interpret-as', 'format', 'detail'],
        'sub': ['alias'],
      };

  String sanitizeSsml(String ssml) {
    return Helpers.sanitizeSsml(ssml, allowedElements);
  }
}
