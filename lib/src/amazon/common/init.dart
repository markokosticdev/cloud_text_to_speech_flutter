class InitParamsAmazon {
  final String keyId;
  final String accessKey;
  final String region;
  final bool enableRateLimiter;
  final int minRequestIntervalMs;

  InitParamsAmazon({
    required this.keyId,
    required this.accessKey,
    required this.region,
    this.enableRateLimiter = true,
    this.minRequestIntervalMs = 100,
  });
}
