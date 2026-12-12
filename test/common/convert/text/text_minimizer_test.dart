import 'package:cloud_text_to_speech/src/common/convert/input/text/text_minimizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TextMinimizer', () {
    test('removes extra spaces and trims', () {
      const text = 'Hello    World   ';
      expect(TextMinimizer.minimize(text), 'Hello World');
    });

    test('replaces tabs and newlines with one space', () {
      const text = 'Hello\tWorld\nThis\tis\nmultiline';
      expect(TextMinimizer.minimize(text), 'Hello World This is multiline');
    });

    test('handles whitespace-only strings', () {
      const text = '   \t\n   \t\n';
      expect(TextMinimizer.minimize(text), '');
    });
  });
}
