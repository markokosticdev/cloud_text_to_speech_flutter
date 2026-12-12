///Holds all configurations
class ConfigMicrosoft {
  static late final String _subscriptionKey;
  static late final String _region;
  static bool _enableRateLimiter = true;
  static int _minRequestIntervalMs = 100;

  ConfigMicrosoft._();

  static void init({
    required String subscriptionKey,
    required String region,
    bool enableRateLimiter = true,
    int minRequestIntervalMs = 100,
  }) {
    _subscriptionKey = subscriptionKey;
    _region = region;
    _enableRateLimiter = enableRateLimiter;
    _minRequestIntervalMs = minRequestIntervalMs;
  }

  static String get subscriptionKey {
    if (ConfigMicrosoft._subscriptionKey.isEmpty) {
      throw Exception("Microsoft Subscription Key is not initialized");
    }
    return ConfigMicrosoft._subscriptionKey;
  }

  static String get region {
    if (ConfigMicrosoft._region.isEmpty) {
      throw Exception("Microsoft Region is not initialized");
    }
    return ConfigMicrosoft._region;
  }

  static bool get enableRateLimiter => _enableRateLimiter;

  static int get minRequestIntervalMs => _minRequestIntervalMs;
}
