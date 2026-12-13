import 'dart:convert';

import 'package:cloud_text_to_speech/src/common/convert/input/ssml/prosody_wrap.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:cloud_text_to_speech/src/common/utils/helpers.dart';

/// Cloud TTS limits each synthesis input, including SSML, to 5000 UTF-8 bytes.
const int googleSsmlSplitLimit = 5000;

class SsmlGoogle extends SsmlBase<Never, SsmlOptions> {
  SsmlGoogle({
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
          voiceId: 'google',
          options: options ??
              SsmlOptions(
                defaults:
                    const SsmlOptionsDefaults(splitLimit: googleSsmlSplitLimit),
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
    String ssmlWithRoot =
        '<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis">'
        '$spoken'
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

  @override
  int Function(String value)? get inputMeasure => _utf8Length;
}

int _utf8Length(String value) => utf8.encode(value).length;
