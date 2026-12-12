class InitParamsMicrosoft {
  final String subscriptionKey;
  final String region;
  final bool enableRateLimiter;
  final int minRequestIntervalMs;

  InitParamsMicrosoft({
    required this.subscriptionKey,
    required this.region,
    this.enableRateLimiter = true,
    this.minRequestIntervalMs = 100,
  });
}
