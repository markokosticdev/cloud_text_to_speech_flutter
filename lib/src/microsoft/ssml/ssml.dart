import 'package:cloud_text_to_speech/src/common/convert/input/ssml/prosody_wrap.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:cloud_text_to_speech/src/common/utils/helpers.dart';
import 'package:cloud_text_to_speech/src/microsoft/common/secondary_locale.dart';
import 'package:cloud_text_to_speech/src/microsoft/voices/voice_model.dart';

const int microsoftSsmlSplitLimit = 10000;

class SsmlMicrosoft extends SsmlBase<VoiceMicrosoft, SsmlOptions> {
  SsmlMicrosoft({
    @Deprecated(
      'Use ssml. This parameter is SSML markup, while request text is plain text.',
    )
    String? text,
    String? ssml,
    super.ssmlChunks,
    required super.rate,
    required super.pitch,
    required VoiceMicrosoft super.voice,
    SsmlOptions? options,
    super.validateEnabled,
    super.validationMode = SsmlValidationMode.warn,
    this.secondaryLocale,
  }) : super(
          ssml: ssml ?? text,
          options: options ??
              SsmlOptions(
                defaults: const SsmlOptionsDefaults(
                    splitLimit: microsoftSsmlSplitLimit),
              ),
        );

  final String? secondaryLocale;

  @Deprecated('Use processedSsmlChunks(). rawSsml skips sanitizing and splitting.')
  String get rawSsml {
    return ssmlRootTemplate(ssml ?? '');
  }

  @Deprecated(
    'Use processedSsmlChunks(). This getter returns one chunk and throws when the input splits.',
  )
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
    final selected = voice;
    if (selected == null) {
      throw StateError('Microsoft SSML processing requires a voice.');
    }
    final spoken = wrapMicrosoftSecondaryLocale(
      content: ssml,
      secondaryLocale: secondaryLocale,
      voice: selected,
    );
    String ssmlWithRoot = '<speak version="1.0" '
        'xmlns="http://www.w3.org/2001/10/synthesis" '
        'xml:lang="${selected.locale.code}">'
        '<voice xml:lang="${selected.locale.code}" '
        'xml:gender="${selected.gender}" '
        'name="${selected.code}">'
        '${prosodyWrap(rate, pitch, spoken)}</voice></speak>';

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
