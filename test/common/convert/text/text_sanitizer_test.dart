import 'package:cloud_text_to_speech/src/common/convert/input/text/text_sanitizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TextSanitizer', () {
    test('removes html tags', () {
      const text = 'Hello <b>world</b>!';
      expect(TextSanitizer.sanitize(text), 'Hello world!');
    });

    test('decodes basic html entities', () {
      const text = 'Hello &amp; goodbye &lt;world&gt;';
      expect(TextSanitizer.sanitize(text), 'Hello & goodbye <world>');
    });

    test('normalizes whitespace and trims', () {
      const text = '   Hello\t\nworld\r\n';
      expect(TextSanitizer.sanitize(text), 'Hello world');
    });
  });
}
