class TextMinimizer {
  TextMinimizer._();

  static String minimize(String text) {
    final tabsAndNewLinesNormalized = text.replaceAll(RegExp(r'[\t\n]+'), ' ');
    final spacesNormalized =
        tabsAndNewLinesNormalized.replaceAll(RegExp(r'\s{2,}'), ' ');
    return spacesNormalized.trim();
  }
}
