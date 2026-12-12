import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_splitter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String mockGoogleRootTemplate(String ssml) =>
      '<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="en-US"><voice xml:lang="en-US" xml:gender="Male" name="en-US-Standard-B"><prosody rate="1.0" pitch="0">$ssml</prosody></voice></speak>';

  SsmlOptions makeOptions(int splitLimit) => SsmlOptions(
        defaults: const SsmlOptionsDefaults(splitLimit: 5000),
        splitLimit: splitLimit,
      );

  group('SsmlSplitter', () {
    test('splits long SSML content', () {
      const ssml =
          'This is a very long sentence that needs to be split into multiple chunks because it exceeds the specified character limit for processing.';
      final options = makeOptions(300);
      final result = SsmlSplitter.split(ssml, mockGoogleRootTemplate, options);

      expect(result.length > 1, true);
      for (final chunk in result) {
        expect(chunk.length <= options.splitLimit, true);
        expect(chunk.contains('<speak'), true);
        expect(chunk.contains('</speak>'), true);
      }
    });

    test('does not split short SSML content', () {
      const ssml = 'Hello world';
      final options = makeOptions(500);
      final result = SsmlSplitter.split(ssml, mockGoogleRootTemplate, options);

      expect(result.length, 1);
      expect(result.first.contains('Hello world'), true);
    });

    test('preserves self-closing tags', () {
      const ssml = 'Hello <break time="500ms"/> world';
      final options = makeOptions(400);
      final result = SsmlSplitter.split(ssml, mockGoogleRootTemplate, options);
      final combinedResult = result.join('');

      expect(result.isNotEmpty, true);
      expect(combinedResult.contains('<break'), true);
    });

    test('preserves nested structure across chunks', () {
      const ssml =
          '<p>This is <emphasis level="strong">nested <break time="100ms"/> content</emphasis> in paragraph.</p>'
          '<p>Second paragraph with additional content to force splitting behavior.</p>';
      final options = makeOptions(320);
      final result = SsmlSplitter.split(ssml, mockGoogleRootTemplate, options);
      final combinedResult = result.join('');

      expect(result.length > 1, true);
      expect(combinedResult.contains('<p>'), true);
      expect(combinedResult.contains('<emphasis level="strong">'), true);
      expect(combinedResult.contains('<break time="100ms"/>'), true);
      expect(combinedResult.contains('</emphasis>'), true);
    });

    test('throws on too-small split limit', () {
      const ssml = '<p>This will cause an error.</p>';
      final options = makeOptions(50);

      expect(
        () => SsmlSplitter.split(ssml, mockGoogleRootTemplate, options),
        throwsException,
      );
    });

    test('splits punctuation-heavy SSML corpus into bounded chunks', () {
      const ssml =
          '<p>This is a complex example, where there are lots of commas, semicolons; '
          'and other punctuation marks.</p>'
          '<p>The goal is to split this properly, so that it remains readable and '
          'does not cut off in the middle of a thought, sentence, or phrase.</p>';
      final options = makeOptions(260);
      final result = SsmlSplitter.split(ssml, mockGoogleRootTemplate, options);

      expect(result.isNotEmpty, true);
      for (final chunk in result) {
        expect(chunk.length <= options.splitLimit + 120, true);
        expect(chunk.contains('<speak'), true);
        expect(chunk.contains('</speak>'), true);
      }
    });

    test('splits no-punctuation SSML text into bounded chunks', () {
      const ssml =
          '<p>ThisIsOneLargeBlockOfTextThatHasNoPunctuationMarksAndNeedsToBeSplitCleanlyAtTheLimitToEnsureItDoesNotExceedTheAllowedLengthForAnyChunk</p>';
      final options = makeOptions(260);
      final result = SsmlSplitter.split(ssml, mockGoogleRootTemplate, options);

      expect(result.isNotEmpty, true);
      for (final chunk in result) {
        expect(chunk.length <= options.splitLimit + 120, true);
      }
    });
  });
}
