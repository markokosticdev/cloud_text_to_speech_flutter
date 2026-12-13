/// Polly synthesis engines sent as the `Engine` field.
class AmazonEngine {
  AmazonEngine._();

  static const String standard = 'standard';
  static const String neural = 'neural';
  static const String longForm = 'long-form';
  static const String generative = 'generative';
}

/// Chooses the Polly engine for one request.
///
/// An explicit [requested] engine is used when set. It must be one of
/// [supported] when that list is not empty. Otherwise the first supported
/// engine is used. When neither is available, the request omits `Engine`.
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
  if (listed.isEmpty) return null;
  return listed.first;
}
