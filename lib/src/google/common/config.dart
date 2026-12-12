///Holds all configurations
class ConfigGoogle {
  static late final String _apiKey;
  static late final String? _projectId;
  static bool _enableRateLimiter = true;
  static int _minRequestIntervalMs = 100;

  ConfigGoogle._();

  static void init({
    required String apiKey,
    String? projectId,
    bool enableRateLimiter = true,
    int minRequestIntervalMs = 100,
  }) {
    _apiKey = apiKey;
    _projectId = projectId;
    _enableRateLimiter = enableRateLimiter;
    _minRequestIntervalMs = minRequestIntervalMs;
  }

  static String get apiKey {
    if (ConfigGoogle._apiKey.isEmpty) {
      throw Exception("Google API Key is not initialized");
    }
    return ConfigGoogle._apiKey;
  }

  static String? get projectId {
    return ConfigGoogle._projectId;
  }

  static bool get enableRateLimiter => _enableRateLimiter;

  static int get minRequestIntervalMs => _minRequestIntervalMs;
}
