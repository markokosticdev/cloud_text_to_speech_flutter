import 'package:cloud_text_to_speech/src/common/convert/input/text/text_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestTextProcessor extends TextBase<String, TextOptions> {
  _TestTextProcessor({
    String? text,
    List<String>? textChunks,
    String? voiceId,
    String? voice,
    required TextOptions options,
  }) : super(
          text: text,
          textChunks: textChunks,
          rate: '1.0',
          pitch: '0',
          voiceId: voiceId,
          voice: voice,
          options: options,
        );

  @override
  String textRootTemplate(String text) => '<speak>$text</speak>';
}

void main() {
  final options = TextOptions(
    defaults: const TextOptionsDefaults(splitLimit: 1000),
  );

  group('TextBase', () {
    test('processes single text input', () {
      final processor = _TestTextProcessor(
        text: 'Hello world',
        voiceId: 'voice-id',
        options: options,
      );
      final result = processor.processedTextChunks();
      expect(result.isNotEmpty, true);
      for (final chunk in result) {
        expect(chunk.startsWith('<speak>'), true);
        expect(chunk.endsWith('</speak>'), true);
      }
    });

    test('processes text chunks input', () {
      final processor = _TestTextProcessor(
        textChunks: ['Hello', 'World'],
        voice: 'voice',
        options: options,
      );
      final result = processor.processedTextChunks();
      expect(result.length, 2);
      expect(result.first, '<speak>Hello</speak>');
    });

    test('enforces voice or voiceId rule', () {
      expect(
        () => _TestTextProcessor(text: 'x', options: options),
        throwsException,
      );
      expect(
        () => _TestTextProcessor(
          text: 'x',
          voice: 'v',
          voiceId: 'id',
          options: options,
        ),
        throwsException,
      );
    });

    test('enforces text or textChunks rule', () {
      expect(
        () => _TestTextProcessor(voiceId: 'id', options: options),
        throwsException,
      );
      expect(
        () => _TestTextProcessor(
          text: 'x',
          textChunks: const ['y'],
          voiceId: 'id',
          options: options,
        ),
        throwsException,
      );
    });
  });
}
