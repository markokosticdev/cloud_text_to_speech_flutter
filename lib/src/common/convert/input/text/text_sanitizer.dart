class TextSanitizer {
  TextSanitizer._();

  static String sanitize(String text) {
    if (text.trim().isEmpty) {
      return '';
    }

    var cleaned = text;
    cleaned = _removeHtmlTags(cleaned);
    cleaned = _decodeHtmlEntities(cleaned);
    cleaned = _normalizeWhitespace(cleaned);
    return cleaned.trim();
  }

  static String _removeHtmlTags(String text) {
    var cleaned = text.replaceAll(RegExp(r'</?[^>]+>'), '');
    cleaned = cleaned.replaceAll(RegExp(r'<[^>]*$'), '');
    return cleaned;
  }

  static String _normalizeWhitespace(String text) {
    return text.replaceAll(RegExp(r'\s+'), ' ');
  }

  static String _decodeHtmlEntities(String text) {
    const entityMap = <String, String>{
      '&amp;': '&',
      '&lt;': '<',
      '&gt;': '>',
      '&quot;': '"',
      '&#39;': "'",
      '&apos;': "'",
      '&nbsp;': ' ',
    };

    return text.replaceAllMapped(RegExp(r'&[#\w]+;'), (match) {
      final entity = match.group(0)!;
      return entityMap[entity] ?? entity;
    });
  }
}
