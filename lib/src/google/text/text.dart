import 'dart:convert';

import 'package:cloud_text_to_speech/src/common/convert/input/text/text_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';

/// Cloud TTS limits each synthesis input to 5000 UTF-8 bytes.
const int googleTextSplitLimit = 5000;

class TextGoogle extends TextBase<Never, TextOptions> {
  TextGoogle({
    super.text,
    super.textChunks,
    required super.rate,
    required super.pitch,
    TextOptions? options,
  }) : super(
          voiceId: 'google',
          options: options ??
              TextOptions(
                defaults:
                    const TextOptionsDefaults(splitLimit: googleTextSplitLimit),
              ),
        );

  @override
  int Function(String value)? get inputMeasure => _utf8Length;
}

int _utf8Length(String value) => utf8.encode(value).length;
