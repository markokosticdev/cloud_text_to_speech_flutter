import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_minimizer.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_splitter.dart';
import 'package:xml/xml.dart';

typedef SsmlRootTemplateMapper = String Function(String ssml);

class SsmlSplitter {
  SsmlSplitter._();

  static List<String> split(
    String ssml,
    SsmlRootTemplateMapper rootTemplate,
    SsmlOptions options, {
    int Function(String value)? measure,
  }) {
    int size(String value) => measure?.call(value) ?? value.length;
    String rootTemplateMinimized(String value) => SsmlMinimizer.minimize(rootTemplate(value));
    final rootTemplateLength = size(rootTemplateMinimized(''));
    final adjustedSplitLimit = options.splitLimit - rootTemplateLength;
    const minimumContentLength = 50;

    if (adjustedSplitLimit <= minimumContentLength) {
      throw Exception(
        'Split limit is too small to split the SSML. '
        'It must be greater than the length of the root template plus '
        '$minimumContentLength, which is ${rootTemplateLength + minimumContentLength}.',
      );
    }

    final processingSsml =
        ssml.trim().startsWith('<speak') ? ssml : '<speak>$ssml</speak>';
    final document = XmlDocument.parse(processingSsml);
    final rootElement = document.rootElement;

    final chunks = <String>[];
    var currentChunk = '';
    var currentTextLength = 0;
    var hasTextContent = false;

    String getOpenTag(XmlElement element) {
      final attrs = element.attributes
          .map((a) => '${a.name}="${a.value}"')
          .join(' ');
      if (element.children.isEmpty) {
        return '<${element.name}${attrs.isNotEmpty ? ' $attrs' : ''}/>';
      }
      return '<${element.name}${attrs.isNotEmpty ? ' $attrs' : ''}>';
    }

    String getCloseTag(XmlElement element) {
      if (element.children.isEmpty) return '';
      return '</${element.name}>';
    }

    int getAncestorTagsLength(List<XmlElement> ancestors) {
      final open = ancestors.fold<int>(0, (sum, e) => sum + getOpenTag(e).length);
      final close = ancestors.reversed
          .fold<int>(0, (sum, e) => sum + getCloseTag(e).length);
      return open + close;
    }

    void processNode(XmlNode node, List<XmlElement> ancestors) {
      if (node is XmlElement) {
        if (node.children.isEmpty) {
          currentChunk += getOpenTag(node);
          return;
        }

        currentChunk += getOpenTag(node);
        ancestors.add(node);
        for (final child in node.children) {
          processNode(child, ancestors);
        }
        ancestors.removeLast();
        currentChunk += getCloseTag(node);
        return;
      }

      if (node is XmlText || node is XmlCDATA) {
        final text = node.value ?? '';
        var currentPosition = 0;

        while (currentPosition < text.length) {
          final ancestorTagsLength = getAncestorTagsLength(ancestors);
          final availableLength = adjustedSplitLimit - ancestorTagsLength;
          int splitPosition;

          if (availableLength <= 0) {
            splitPosition = currentPosition + 15;
            final nextSpace = text.indexOf(' ', splitPosition);
            if (nextSpace != -1) {
              splitPosition = nextSpace + 1;
            } else {
              splitPosition =
                  splitPosition < text.length ? splitPosition : text.length;
            }
          } else if (measure == null) {
            splitPosition = currentPosition + availableLength - currentTextLength;
            if (splitPosition > text.length) {
              splitPosition = text.length;
            }

            var nearestDelimiter = -1;
            for (final delimiter in const ['.', ';', ',', ' ']) {
              final index = text.lastIndexOf(delimiter, splitPosition);
              if (index > currentPosition) {
                nearestDelimiter = index + 1;
                break;
              }
            }
            if (nearestDelimiter > currentPosition) {
              splitPosition = nearestDelimiter;
            }
          } else {
            final budget = availableLength - currentTextLength;
            splitPosition = endIndexWithinBudget(
              text,
              currentPosition,
              budget,
              measure,
            );
            if (splitPosition <= currentPosition && currentPosition < text.length) {
              splitPosition = currentPosition + 1;
            }
            var nearestDelimiter = -1;
            for (final delimiter in const ['.', ';', ',', ' ']) {
              final index = text.lastIndexOf(delimiter, splitPosition);
              if (index > currentPosition) {
                nearestDelimiter = index + 1;
                break;
              }
            }
            if (nearestDelimiter > currentPosition) {
              splitPosition = nearestDelimiter;
            }
          }

          final chunkText = text.substring(currentPosition, splitPosition);
          currentChunk += chunkText;
          currentTextLength += size(chunkText);
          currentPosition = splitPosition;

          if (chunkText.trim().isNotEmpty) {
            hasTextContent = true;
          }

          if (currentTextLength >= availableLength && currentPosition < text.length) {
            currentChunk += ancestors.reversed.map(getCloseTag).join();
            if (hasTextContent && currentChunk.trim().isNotEmpty) {
              chunks.add(rootTemplateMinimized(currentChunk));
            }

            currentChunk = '';
            currentTextLength = 0;
            hasTextContent = false;
            currentChunk += ancestors.map(getOpenTag).join();
          }
        }
      }
    }

    currentChunk += getOpenTag(rootElement);
    for (final child in rootElement.children) {
      processNode(child, [rootElement]);
    }
    currentChunk += getCloseTag(rootElement);

    if (hasTextContent && currentChunk.trim().isNotEmpty) {
      chunks.add(rootTemplateMinimized(currentChunk));
    }

    return chunks;
  }
}
