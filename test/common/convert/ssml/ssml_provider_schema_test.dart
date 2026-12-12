import 'package:cloud_text_to_speech/src/amazon/ssml/ssml.dart';
import 'package:cloud_text_to_speech/src/common/locale/locale_model.dart';
import 'package:cloud_text_to_speech/src/microsoft/ssml/ssml.dart';
import 'package:cloud_text_to_speech/src/microsoft/voices/voice_model.dart';
import 'package:cloud_text_to_speech/src/google/ssml/ssml.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Provider SSML Schemas', () {
    test('Google sanitizer removes unsupported tags and attributes', () {
      final ssml = SsmlGoogle(text: '', rate: '1.0', pitch: '0');
      const input =
          '<speak><audio src="a.mp3" invalid="x">fallback</audio><unsupported>Hello</unsupported></speak>';
      final sanitized = ssml.sanitizeSsml(input);

      expect(sanitized.contains('<audio src="a.mp3">fallback</audio>'), true);
      expect(sanitized.contains('unsupported'), false);
      expect(sanitized.contains('invalid='), false);
      expect(sanitized.contains('Hello'), true);
    });

    test('Microsoft sanitizer keeps mstts elements and strips unsupported attr',
        () {
      final voice = VoiceMicrosoft(
        engines: const ['neural'],
        code: 'en-US-AriaNeural',
        name: 'Aria',
        nativeName: 'Aria',
        gender: 'Female',
        locale: VoiceLocale.code(code: 'en-US'),
      );
      final ssml =
          SsmlMicrosoft(text: '', rate: '1.0', pitch: '0', voice: voice);
      const input =
          '<speak><mstts:express-as style="cheerful" invalid="x">Hello</mstts:express-as></speak>';
      final sanitized = ssml.sanitizeSsml(input);

      expect(
        sanitized.contains('<mstts:express-as style="cheerful">Hello</mstts:express-as>'),
        true,
      );
      expect(sanitized.contains('invalid='), false);
    });

    test('Amazon sanitizer keeps amazon tags and removes unsupported elements',
        () {
      final ssml = SsmlAmazon(text: '', rate: '1.0', pitch: '0');
      const input =
          '<speak><amazon:domain name="news">Hello</amazon:domain><unsupported>world</unsupported></speak>';
      final sanitized = ssml.sanitizeSsml(input);

      expect(
        sanitized.contains('<amazon:domain name="news">Hello</amazon:domain>'),
        true,
      );
      expect(sanitized.contains('unsupported'), false);
      expect(sanitized.contains('world'), true);
    });

    test('Google sanitizer handles deeply nested allowed/disallowed elements',
        () {
      final ssml = SsmlGoogle(text: '', rate: '1.0', pitch: '0');
      const input = '''
<speak>
  <audio src="file.mp3" volume="loud" soundLevel="1.2">
    Fallback text
    <invalid>
      Invalid content
      <p>Nested valid content</p>
      <invalid>Deeper invalid content</invalid>
    </invalid>
  </audio>
  <emphasis level="strong" customAttr="value">
    Important
    <invalid>
      More invalid content
      <emphasis level="strong">Nested allowed element</emphasis>
    </invalid>
  </emphasis>
</speak>
''';

      final sanitized = ssml.sanitizeSsml(input);
      expect(sanitized.contains('volume='), false);
      expect(sanitized.contains('customAttr='), false);
      expect(sanitized.contains('<p>Nested valid content</p>'), true);
      expect(sanitized.contains('<emphasis level="strong">Nested allowed element</emphasis>'), true);
      expect(sanitized.contains('Deeper invalid content'), true);
    });

    test('Google sanitizer handles malformed XML gracefully', () {
      final ssml = SsmlGoogle(text: '', rate: '1.0', pitch: '0');
      const input = '<speak>Hello <unclosed world</speak>';

      expect(() => ssml.sanitizeSsml(input), returnsNormally);
      final sanitized = ssml.sanitizeSsml(input);
      expect(sanitized, isA<String>());
    });

    test('Google sanitizer removes unknown namespaced tags but keeps content',
        () {
      final ssml = SsmlGoogle(text: '', rate: '1.0', pitch: '0');
      const input =
          '<speak xmlns:custom="http://example.com"><custom:tag>Hello</custom:tag></speak>';
      final sanitized = ssml.sanitizeSsml(input);

      expect(sanitized.contains('Hello'), true);
      expect(sanitized.contains('custom:tag'), false);
    });
  });
}
