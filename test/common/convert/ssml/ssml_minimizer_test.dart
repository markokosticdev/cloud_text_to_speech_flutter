import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_minimizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SsmlMinimizer', () {
    test('minimizes spaces between words', () {
      const ssml = '<speak>Hello     World</speak>';
      expect(SsmlMinimizer.minimize(ssml), '<speak>Hello World</speak>');
    });

    test('removes spaces around tags', () {
      const ssml = '<speak> <p>   Hello World   </p> </speak>';
      expect(SsmlMinimizer.minimize(ssml), '<speak><p>Hello World</p></speak>');
    });

    test('normalizes self-closing tags', () {
      const ssml = '<speak><break time="1s" />   Hello World  </speak>';
      expect(
        SsmlMinimizer.minimize(ssml),
        '<speak><break time="1s"/>Hello World</speak>',
      );
    });
  });
}
