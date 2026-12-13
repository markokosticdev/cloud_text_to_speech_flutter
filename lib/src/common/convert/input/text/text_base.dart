import 'package:cloud_text_to_speech/src/common/convert/input/text/text_minimizer.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_sanitizer.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_splitter.dart';

abstract class TextBase<V, O extends TextOptions> {
  TextBase({
    this.text,
    this.textChunks,
    required this.rate,
    required this.pitch,
    this.voice,
    this.voiceId,
    required this.options,
  }) {
    if (voice == null && voiceId == null) {
      throw Exception('Either voice or voiceId must be provided.');
    }
    if (voice != null && voiceId != null) {
      throw Exception('Only voice or voiceId must be provided.');
    }
    if (text == null && textChunks == null) {
      throw Exception('Either input or textChunks must be provided.');
    }
    if (text != null && textChunks != null) {
      throw Exception('Only input or textChunks must be provided.');
    }
  }

  final String? text;
  final List<String>? textChunks;
  final String rate;
  final String pitch;
  final V? voice;
  final String? voiceId;
  final O options;

  List<String> processedTextChunks() {
    if (textChunks != null) {
      return textChunks!.map((chunk) {
        final sanitized = TextSanitizer.sanitize(chunk);
        final minimized = TextMinimizer.minimize(sanitized);
        return textRootTemplate(minimized);
      }).toList(growable: false);
    }

    final sanitized = TextSanitizer.sanitize(text!);
    final minimized = TextMinimizer.minimize(sanitized);
    return TextSplitter.split(
      minimized,
      (chunk) => textRootTemplate(chunk),
      options,
      measure: inputMeasure,
    );
  }

  /// When set, [TextSplitter] counts input with this function.
  /// Google uses UTF-8 bytes because the API limit is 5000 bytes.
  int Function(String value)? get inputMeasure => null;

  String textRootTemplate(String text) => text;
}
