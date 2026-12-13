import 'package:cloud_text_to_speech/src/common/locale/locale_model.dart';
import 'package:cloud_text_to_speech/src/microsoft/ssml/ssml.dart';
import 'package:cloud_text_to_speech/src/microsoft/text/text.dart';
import 'package:cloud_text_to_speech/src/microsoft/voices/voice_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final voice = VoiceMicrosoft(
    engines: const ['neural'],
    code: 'en-US-BrianMultilingualNeural',
    name: 'Brian',
    nativeName: 'Brian',
    gender: 'Male',
    locale: VoiceLocale.code(code: 'en-US'),
    secondaryLocales: const ['de-DE', 'fr-FR'],
  );

  test('fromJson reads SecondaryLocaleList', () {
    final parsed = VoiceMicrosoft.fromJson(<String, dynamic>{
      'VoiceType': 'Neural',
      'ShortName': 'en-US-BrianMultilingualNeural',
      'DisplayName': 'Brian',
      'LocalName': 'Brian',
      'Gender': 'Male',
      'Locale': 'en-US',
      'SecondaryLocaleList': ['de-DE', 'fr-FR'],
    });
    expect(parsed.secondaryLocales, ['de-DE', 'fr-FR']);
  });

  test('text and SSML wrap a listed secondary locale in lang', () {
    final text = TextMicrosoft(
      text: 'Hallo.',
      rate: 'medium',
      pitch: 'default',
      voice: voice,
      secondaryLocale: 'de-DE',
    ).processedTextChunks().single;
    final ssml = SsmlMicrosoft(
      ssml: 'Hallo.',
      rate: 'medium',
      pitch: 'default',
      voice: voice,
      secondaryLocale: 'de-DE',
    ).processedSsmlChunks().single;

    expect(text, contains('<lang xml:lang="de-DE">Hallo.</lang>'));
    expect(text, contains('rate="medium"'));
    expect(text, isNot(contains('pitch=')));
    expect(ssml, contains('<lang xml:lang="de-DE">'));
  });

  test('a secondary locale outside the voice list is rejected', () {
    expect(
      () => TextMicrosoft(
        text: 'Hallo.',
        rate: 'default',
        pitch: 'default',
        voice: voice,
        secondaryLocale: 'ja-JP',
      ).processedTextChunks(),
      throwsArgumentError,
    );
  });
}
