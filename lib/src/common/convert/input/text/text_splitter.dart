import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_minimizer.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';

typedef TextRootTemplateMapper = String Function(String text);

class TextSplitter {
  TextSplitter._();

  static List<String> split(
    String text,
    TextRootTemplateMapper rootTemplate,
    TextOptions options, {
    int Function(String value)? measure,
  }) {
    int size(String value) => measure?.call(value) ?? value.length;
    String rootTemplateMinimized(String value) => SsmlMinimizer.minimize(rootTemplate(value));
    final rootTemplateLength = size(rootTemplateMinimized(''));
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

      final int splitPosition;
      if (measure == null) {
        splitPosition = (currentPosition + adjustedSplitLimit < text.length)
            ? currentPosition + adjustedSplitLimit
            : text.length;
      } else {
        splitPosition = endIndexWithinBudget(
          text,
          currentPosition,
          adjustedSplitLimit,
          measure,
        );
      }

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

/// Last code-unit index whose measured length from [start] stays within [budget].
int endIndexWithinBudget(
  String text,
  int start,
  int budget,
  int Function(String value) measure,
) {
  if (budget <= 0 || start >= text.length) return start;
  final buffer = StringBuffer();
  var end = start;
  for (final rune in text.substring(start).runes) {
    buffer.writeCharCode(rune);
    if (measure(buffer.toString()) > budget) return end;
    end = start + buffer.length;
  }
  return end;
}
