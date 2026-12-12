import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const allowedElements = <String, List<String>>{
    'speak': ['version', 'xmlns'],
    'p': [],
    's': [],
    'break': ['time', 'strength'],
    'emphasis': ['level'],
    'sub': ['alias'],
  };

  group('SsmlValidator', () {
    test('accepts basic valid ssml', () {
      const ssml = '<speak>Hello world</speak>';
      final result = SsmlValidator.validate(ssml, allowedElements);
      expect(result.isValid, true);
      expect(result.errors, isEmpty);
    });

    test('rejects invalid xml', () {
      const ssml = '<speak>Hello <unclosed>world</speak>';
      final result = SsmlValidator.validate(ssml, allowedElements);
      expect(result.isValid, false);
      expect(result.errors.any((e) => e.code == 'INVALID_XML'), true);
    });

    test('rejects unsupported elements', () {
      const ssml = '<speak><unsupported>Hello</unsupported></speak>';
      final result = SsmlValidator.validate(ssml, allowedElements);
      expect(result.isValid, false);
      expect(result.errors.any((e) => e.code == 'UNSUPPORTED_ELEMENT'), true);
    });

    test('rejects unsupported attributes when enabled', () {
      const ssml =
          '<speak><emphasis level="strong" unsupported="value">Hello</emphasis></speak>';
      final result = SsmlValidator.validate(
        ssml,
        allowedElements,
        validateAttributes: true,
      );
      expect(result.isValid, false);
      expect(result.errors.any((e) => e.code == 'UNSUPPORTED_ATTRIBUTE'), true);
    });

    test('rejects invalid attribute values when enabled', () {
      const ssml = '<speak><break time="invalid">Hello</break></speak>';
      final result = SsmlValidator.validate(
        ssml,
        allowedElements,
        validateAttributes: true,
        validateAttributeValues: true,
      );
      expect(result.isValid, false);
      expect(result.errors.any((e) => e.code == 'INVALID_ATTRIBUTE_VALUE'), true);
    });

    test('respects maxDepth option', () {
      const ssml = '<speak><p><s><sub alias="x">Hello</sub></s></p></speak>';
      final result = SsmlValidator.validate(
        ssml,
        allowedElements,
        maxDepth: 2,
      );
      expect(result.isValid, false);
      expect(result.errors.any((e) => e.code == 'NESTING_TOO_DEEP'), true);
    });

    test('can allow unknown elements as warnings', () {
      const ssml = '<speak><unsupported>Hello</unsupported></speak>';
      final result = SsmlValidator.validate(
        ssml,
        allowedElements,
        allowUnknownElements: true,
      );
      expect(result.isValid, true);
      expect(result.errors, isEmpty);
      expect(result.warnings.any((e) => e.code == 'UNSUPPORTED_ELEMENT'), true);
    });

    test('isWellFormedXml works', () {
      expect(SsmlValidator.isWellFormedXml('<speak>Hello</speak>'), true);
      expect(SsmlValidator.isWellFormedXml('<speak>Hello'), false);
    });
  });
}
