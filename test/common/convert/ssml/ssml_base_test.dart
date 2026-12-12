import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_base.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestSsmlProcessor extends SsmlBase<String, SsmlOptions> {
  _TestSsmlProcessor({
    String? ssml,
    List<String>? ssmlChunks,
    String? voiceId,
    String? voice,
    bool validateEnabled = true,
    required SsmlOptions options,
  }) : super(
          ssml: ssml,
          ssmlChunks: ssmlChunks,
          rate: '1.0',
          pitch: '0',
          voiceId: voiceId,
          voice: voice,
          options: options,
          validateEnabled: validateEnabled,
        );

  @override
  Map<String, List<String>> get allowedElements => const {
        'speak': ['version', 'xmlns'],
        'break': ['time', 'strength'],
      };

  @override
  String ssmlRootTemplate(String ssml) => '<speak>$ssml</speak>';
}

void main() {
  final options = SsmlOptions(
    defaults: const SsmlOptionsDefaults(splitLimit: 1000),
  );

  group('SsmlBase', () {
    test('processes single ssml input', () {
      final processor = _TestSsmlProcessor(
        ssml: '<speak>Hello <break time="1s"/> world</speak>',
        voiceId: 'voice-id',
        options: options,
      );
      final result = processor.processedSsmlChunks();
      expect(result.isNotEmpty, true);
      expect(result.first.contains('<speak>'), true);
    });

    test('processes ssml chunks input', () {
      final processor = _TestSsmlProcessor(
        ssmlChunks: ['Hello', 'World'],
        voice: 'voice',
        validateEnabled: false,
        options: options,
      );
      final result = processor.processedSsmlChunks();
      expect(result.length, 2);
      expect(result.first, '<speak><speak>Hello</speak></speak>');
    });

    test('enforces voice or voiceId rule', () {
      expect(
        () => _TestSsmlProcessor(ssml: 'x', options: options),
        throwsException,
      );
      expect(
        () => _TestSsmlProcessor(
          ssml: 'x',
          voice: 'v',
          voiceId: 'id',
          options: options,
        ),
        throwsException,
      );
    });

    test('enforces ssml or ssmlChunks rule', () {
      expect(
        () => _TestSsmlProcessor(voiceId: 'id', options: options),
        throwsException,
      );
      expect(
        () => _TestSsmlProcessor(
          ssml: 'x',
          ssmlChunks: const ['y'],
          voiceId: 'id',
          options: options,
        ),
        throwsException,
      );
    });
  });
}
