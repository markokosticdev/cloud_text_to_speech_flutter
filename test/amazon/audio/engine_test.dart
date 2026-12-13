import 'package:cloud_text_to_speech/src/amazon/audio/engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('omits Engine when the voice supports standard', () {
    expect(
      resolveAmazonEngine(
        supported: const <String>['standard', 'neural'],
        voiceCode: 'Joanna',
      ),
      isNull,
    );
  });

  test('prefers neural when standard is unsupported', () {
    expect(
      resolveAmazonEngine(
        supported: const <String>['long-form', 'neural'],
        voiceCode: 'Joanna',
      ),
      'neural',
    );
  });

  test('uses a requested engine the voice lists', () {
    expect(
      resolveAmazonEngine(
        supported: const <String>['standard', 'NEURAL', 'long-form', 'generative'],
        requested: 'Generative',
        voiceCode: 'Joanna',
      ),
      'generative',
    );
  });

  test('rejects an engine the voice does not list', () {
    expect(
      () => resolveAmazonEngine(
        supported: const <String>['neural'],
        requested: 'standard',
        voiceCode: 'Joanna',
      ),
      throwsArgumentError,
    );
  });

  test('omits the engine when the voice lists none', () {
    expect(
      resolveAmazonEngine(
        supported: const <String>[],
        voiceCode: 'Joanna',
      ),
      isNull,
    );
  });
}
