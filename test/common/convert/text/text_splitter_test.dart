import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_minimizer.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_options.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/text/text_splitter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String mockRootTemplate(String text) => '''
<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis">
  <voice xml:lang="en-US" xml:gender="Male" name="dummy-voice">
    <prosody rate="1.0" pitch="0">$text</prosody>
  </voice>
</speak>
''';

  String rootTemplateMinimized(String text) =>
      SsmlMinimizer.minimize(mockRootTemplate(text));

  TextOptions makeOptions(int splitLimit) => TextOptions(
        defaults: const TextOptionsDefaults(splitLimit: 5000),
        splitLimit: splitLimit,
      );

  group('TextSplitter', () {
    test('splits at period before split limit', () {
      const text =
          'This is a test. Here is another sentence. This is yet another sentence.';
      final options = makeOptions(250);
      final result = TextSplitter.split(text, mockRootTemplate, options);

      final expected = [
        'This is a test. Here is another sentence.',
        'This is yet another sentence.',
      ];

      expect(result.length, expected.length);
      for (var i = 0; i < result.length; i++) {
        expect(result[i].length <= options.splitLimit, true);
        expect(result[i], rootTemplateMinimized(expected[i]));
      }
    });

    test('splits at comma if no period found', () {
      const text =
          'This is a test, and it has a comma, no period, yet another clause, and one more clause to force splitting.';
      final options = makeOptions(250);
      final result = TextSplitter.split(text, mockRootTemplate, options);

      final expected = [
        'This is a test, and it has a comma, no period, yet another clause,',
        'and one more clause to force splitting.',
      ];

      expect(result.length, expected.length);
      for (var i = 0; i < result.length; i++) {
        expect(result[i].length <= options.splitLimit, true);
        expect(result[i], rootTemplateMinimized(expected[i]));
      }
    });

    test('splits at split limit if no delimiter found', () {
      const text =
          'ThisIsALongContinuousTextWithoutAnyPeriodsOrCommasSoItShouldSplitAtTheLimit';
      final options = makeOptions(250);
      final result = TextSplitter.split(text, mockRootTemplate, options);

      expect(result.length, 2);
      expect(result[0].length <= options.splitLimit, true);
      expect(result[1].length <= options.splitLimit, true);
    });

    test('throws when split limit too small after template overhead', () {
      expect(
        () => TextSplitter.split(
          'hello world',
          mockRootTemplate,
          makeOptions(60),
        ),
        throwsException,
      );
    });

    test('handles text with multiple periods and commas', () {
      const text =
          'This is a test. Another test, with more commas. Finally, the last sentence.';
      final options = makeOptions(250);
      final result = TextSplitter.split(text, mockRootTemplate, options);

      expect(result.length >= 2, true);
      for (final chunk in result) {
        expect(chunk.length <= options.splitLimit, true);
      }
      expect(result.join('').contains('Finally, the last sentence.'), true);
    });

    test('handles complex punctuation in long text', () {
      const text =
          'This is a complex example, where there are lots of commas, semicolons; '
          'and other punctuation marks. The goal is to split this properly, '
          'so that it remains readable and does not cut off in the middle of a thought, sentence, or phrase.';
      final options = makeOptions(270);
      final result = TextSplitter.split(text, mockRootTemplate, options);

      expect(result.length >= 2, true);
      for (final chunk in result) {
        expect(chunk.length <= options.splitLimit, true);
      }
      final combined = result.join('');
      expect(combined.contains('semicolons;'), true);
      expect(combined.contains('sentence,'), true);
      expect(combined.contains('phrase.'), true);
    });

    test('handles very large block with no punctuation', () {
      const text =
          'ThisIsOneLargeBlockOfTextThatHasNoPunctuationMarksAndNeedsToBeSplitCleanlyAtTheLimitToEnsureItDoesNotExceedTheAllowedLengthForAnyChunk';
      final options = makeOptions(250);
      final result = TextSplitter.split(text, mockRootTemplate, options);

      expect(result.length >= 2, true);
      for (final chunk in result) {
        expect(chunk.length <= options.splitLimit, true);
      }
    });
  });
}
