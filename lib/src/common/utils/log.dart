class Log {
  static bool _enabled = false;
  static final String _package = "[cloud_text_to_speech]";

  static void enable() => _enabled = true;

  static void disable() => _enabled = false;

  static bool get isEnabled => _enabled;

  static void d(String message, [String? tag]) {
    // This logger is the print sink for optional debug output.
    // ignore: avoid_print
    if (isEnabled) print("$_package -> ${tag ?? ""} : $message");
  }
}
