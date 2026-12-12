import 'package:cloud_text_to_speech/src/microsoft/voices/voice_model.dart';

/// Wraps [content] in `<lang>` when [secondaryLocale] is set.
///
/// When [voice] lists secondary locales, [secondaryLocale] must be one of them.
String wrapMicrosoftSecondaryLocale({
  required String content,
  required String? secondaryLocale,
  required VoiceMicrosoft voice,
}) {
  if (secondaryLocale == null || secondaryLocale.isEmpty) return content;
  final allowed = voice.secondaryLocales;
  if (allowed != null && !allowed.contains(secondaryLocale)) {
    throw ArgumentError.value(
      secondaryLocale,
      'secondaryLocale',
      'Voice ${voice.code} lists ${allowed.join(', ')}.',
    );
  }
  return '<lang xml:lang="$secondaryLocale">$content</lang>';
}
