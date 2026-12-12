class InitParamsGoogle {
  final String apiKey;
  final bool enableRateLimiter;
  final int minRequestIntervalMs;

  InitParamsGoogle({
    required this.apiKey,
    this.enableRateLimiter = true,
    this.minRequestIntervalMs = 100,
  });
}
