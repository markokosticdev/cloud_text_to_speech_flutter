import 'package:cloud_text_to_speech/src/common/convert/input/ssml/prosody_wrap.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:cloud_text_to_speech/src/common/utils/helpers.dart';

const int amazonSsmlSplitLimit = 3000;

class SsmlAmazon extends SsmlBase<Never, SsmlOptions> {
  SsmlAmazon({
    @Deprecated(
      'Use ssml. This parameter is SSML markup, while request text is plain text.',
    )
    String? text,
    String? ssml,
    super.ssmlChunks,
    required super.rate,
    required super.pitch,
    SsmlOptions? options,
    super.validateEnabled,
    super.validationMode = SsmlValidationMode.warn,
  }) : super(
          ssml: ssml ?? text,
          voiceId: 'amazon',
          options: options ??
              SsmlOptions(
                defaults:
                    const SsmlOptionsDefaults(splitLimit: amazonSsmlSplitLimit),
              ),
        );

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
    final spoken = prosodyWrap(rate, pitch, ssml);
    String ssmlWithRoot = '<speak version="1.0" '
        'xmlns="http://www.w3.org/2001/10/synthesis">'
        '$spoken</speak>';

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
