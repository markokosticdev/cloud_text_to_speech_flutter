import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_minimizer.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';

typedef TextRootTemplateMapper = String Function(String text);

class TextSplitter {
  TextSplitter._();

  static List<String> split(
    String text,
    TextRootTemplateMapper rootTemplate,
    TextOptions options,
  ) {
    final rootTemplateMinimized =
        (String value) => SsmlMinimizer.minimize(rootTemplate(value));
    final rootTemplateLength = rootTemplateMinimized('').length;
    final adjustedSplitLimit = options.splitLimit - rootTemplateLength;
    const minimumContentLength = 50;

    if (adjustedSplitLimit <= minimumContentLength) {
      throw Exception(
        'Split limit is too small to split the text. '
        'It must be greater than the length of the root template plus '
        '$minimumContentLength, which is ${rootTemplateLength + minimumContentLength}.',
      );
    }

    final chunks = <String>[];
    var currentPosition = 0;

    while (currentPosition < text.length) {
      while (currentPosition < text.length && text[currentPosition] == ' ') {
        currentPosition++;
      }

      final splitPosition = (currentPosition + adjustedSplitLimit < text.length)
          ? currentPosition + adjustedSplitLimit
          : text.length;

      var nearestDelimiter = text.lastIndexOf('.', splitPosition);
      while (nearestDelimiter >= 0 &&
          nearestDelimiter + 1 < text.length &&
          text[nearestDelimiter + 1] == '.') {
        nearestDelimiter++;
      }

      if (nearestDelimiter == -1 || nearestDelimiter <= currentPosition) {
        nearestDelimiter = text.lastIndexOf(';', splitPosition);
      }
      if (nearestDelimiter == -1 || nearestDelimiter <= currentPosition) {
        nearestDelimiter = text.lastIndexOf(',', splitPosition);
      }
      if (nearestDelimiter == -1 || nearestDelimiter <= currentPosition) {
        nearestDelimiter = text.lastIndexOf(' ', splitPosition);
      }
      if (nearestDelimiter == -1 || nearestDelimiter <= currentPosition) {
        nearestDelimiter = splitPosition - 1;
      }

      final nearestDelimiterAdjusted = nearestDelimiter + 1;
      final chunk = text.substring(currentPosition, nearestDelimiterAdjusted);
      final chunkWithRoot = rootTemplateMinimized(chunk);

      if (chunk.trim().isNotEmpty) {
        chunks.add(chunkWithRoot);
      }

      currentPosition = nearestDelimiterAdjusted;
    }

    return chunks;
  }
}
