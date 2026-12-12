class SsmlMinimizer {
  SsmlMinimizer._();

  static String minimize(String ssml) {
    if (ssml.isEmpty) {
      return '';
    }

    return ssml
        .trim()
        .replaceAll(RegExp(r'[\t\n\r]'), ' ')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .replaceAllMapped(RegExp(r'(\w)\s+<'), (match) => '${match.group(1)} <')
        .replaceAll(RegExp(r'>\s+<'), '><')
        .replaceAll(RegExp(r'\s*/>'), '/>')
        .replaceAll(RegExp(r'>\s+'), '>')
        .replaceAllMapped(RegExp(r'\s+<'), (match) => '<');
  }
}
