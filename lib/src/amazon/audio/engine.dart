/// Polly synthesis engines sent as the `Engine` field.
class AmazonEngine {
  AmazonEngine._();

  static const String standard = 'standard';
  static const String neural = 'neural';
  static const String longForm = 'long-form';
  static const String generative = 'generative';
}

const List<String> _preferredNonStandardEngines = <String>[
  AmazonEngine.neural,
  AmazonEngine.longForm,
  AmazonEngine.generative,
];

/// Chooses the Polly engine for one request.
///
/// An explicit [requested] engine is used when set. It must be one of
/// [supported] when that list is not empty. When the caller omits it, the
/// request leaves `Engine` unset if the voice supports standard or lists no
/// engines. A non-standard engine is sent only when standard is unsupported,
/// preferring neural, then long-form, then generative.
String? resolveAmazonEngine({
  required List<String> supported,
  String? requested,
  required String voiceCode,
}) {
  final listed = supported
      .map((engine) => engine.trim().toLowerCase())
      .where((engine) => engine.isNotEmpty)
      .toList(growable: false);
  final selected = requested?.trim().toLowerCase();
  if (selected != null && selected.isNotEmpty) {
    if (listed.isNotEmpty && !listed.contains(selected)) {
      throw ArgumentError.value(
        selected,
        'engine',
        'Voice $voiceCode lists ${listed.join(', ')}.',
      );
    }
    return selected;
  }
  if (listed.isEmpty || listed.contains(AmazonEngine.standard)) return null;
  for (final engine in _preferredNonStandardEngines) {
    if (listed.contains(engine)) return engine;
  }
  return listed.first;
}
