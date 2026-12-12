class RetryHandler {
  RetryHandler._();

  static const List<int> _retryableStatusCodes = <int>[
    408,
    429,
    500,
    502,
    503,
    504,
  ];

  static bool shouldRetryStatusCode(int statusCode) {
    return _retryableStatusCodes.contains(statusCode);
  }

  static Duration exponentialBackoff(int attempt, {Duration? baseDelay}) {
    final delay = baseDelay ?? const Duration(milliseconds: 200);
    final factor = 1 << (attempt < 0 ? 0 : attempt);
    return Duration(milliseconds: delay.inMilliseconds * factor);
  }
}
