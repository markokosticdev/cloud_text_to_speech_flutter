import 'dart:async';

class HttpRateLimiter {
  HttpRateLimiter({
    required this.minInterval,
  });

  final Duration minInterval;
  DateTime? _lastRequestAt;
  Future<void> _queue = Future<void>.value();

  Future<void> acquire() {
    _queue = _queue.then((_) async {
      if (_lastRequestAt != null) {
        final elapsed = DateTime.now().difference(_lastRequestAt!);
        final wait = minInterval - elapsed;
        if (!wait.isNegative) {
          await Future<void>.delayed(wait);
        }
      }
      _lastRequestAt = DateTime.now();
    });
    return _queue;
  }
}

enum RateLimitAlgorithm { tokenBucket, slidingWindow }

class RateLimitConfig {
  const RateLimitConfig({
    required this.provider,
    required this.maxRequests,
    required this.windowMs,
    this.burstLimit,
  });

  final String provider;
  final int maxRequests;
  final int windowMs;
  final int? burstLimit;
}

class RateLimitStatus {
  const RateLimitStatus({
    required this.remaining,
    required this.resetTime,
    required this.exceeded,
  });

  final int remaining;
  final int resetTime;
  final bool exceeded;
}

class ProviderRateLimits {
  ProviderRateLimits._();

  /// Standard Cloud TTS quota is 1,000 requests per minute.
  /// Chirp 3 is 200 per minute, so raise or lower this when a project uses it.
  static const RateLimitConfig google = RateLimitConfig(
    provider: 'google',
    maxRequests: 1000,
    windowMs: 60000,
    burstLimit: 10,
  );

  /// Default for a paid Speech resource is 30 transactions per second.
  /// A free F0 resource is 20 transactions per 60 seconds.
  static const RateLimitConfig microsoft = RateLimitConfig(
    provider: 'microsoft',
    maxRequests: 30,
    windowMs: 1000,
    burstLimit: 5,
  );

  /// Neural, long-form, and generative SynthesizeSpeech quotas are 8 per
  /// second. Standard voices allow 80 per second with a burst of 100.
  static const RateLimitConfig amazon = RateLimitConfig(
    provider: 'amazon',
    maxRequests: 8,
    windowMs: 1000,
    burstLimit: 10,
  );
}

abstract class AlgorithmRateLimiter {
  Future<void> acquire();
}

class TokenBucketRateLimiter implements AlgorithmRateLimiter {
  TokenBucketRateLimiter(this.config)
      : tokens = (config.burstLimit ?? config.maxRequests).toDouble(),
        lastRefill = DateTime.now().millisecondsSinceEpoch;

  final RateLimitConfig config;
  double tokens;
  int lastRefill;

  RateLimitStatus checkRateLimit() {
    _refill();
    final remaining = tokens.floor();
    final resetTime = lastRefill + config.windowMs;
    final exceeded = tokens < 1;
    if (!exceeded) tokens -= 1;
    return RateLimitStatus(
      remaining: remaining,
      resetTime: resetTime,
      exceeded: exceeded,
    );
  }

  RateLimitStatus getStatus() {
    _refill();
    return RateLimitStatus(
      remaining: tokens.floor(),
      resetTime: lastRefill + config.windowMs,
      exceeded: tokens < 1,
    );
  }

  @override
  Future<void> acquire() async {
    while (true) {
      final status = checkRateLimit();
      if (!status.exceeded) return;
      final missing = 1 - tokens;
      final ratePerMs = config.maxRequests / config.windowMs;
      final waitMs = ratePerMs == 0 ? config.windowMs : (missing / ratePerMs).ceil();
      await Future<void>.delayed(Duration(milliseconds: waitMs < 1 ? 1 : waitMs));
    }
  }

  void _refill() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final timePassed = now - lastRefill;
    final tokensToAdd = (timePassed / config.windowMs) * config.maxRequests;
    final capacity = (config.burstLimit ?? config.maxRequests).toDouble();
    tokens = (tokens + tokensToAdd).clamp(0, capacity).toDouble();
    lastRefill = now;
  }
}

class SlidingWindowRateLimiter implements AlgorithmRateLimiter {
  SlidingWindowRateLimiter(this.config);

  final RateLimitConfig config;
  final List<int> _requests = <int>[];

  RateLimitStatus checkRateLimit() {
    final now = DateTime.now().millisecondsSinceEpoch;
    _trim(now);
    final remaining = config.maxRequests - _requests.length;
    final exceeded = _requests.length >= config.maxRequests;
    if (!exceeded) _requests.add(now);
    return RateLimitStatus(
      remaining: remaining < 0 ? 0 : remaining,
      resetTime: _resetTime(now),
      exceeded: exceeded,
    );
  }

  RateLimitStatus getStatus() {
    final now = DateTime.now().millisecondsSinceEpoch;
    _trim(now);
    final remaining = config.maxRequests - _requests.length;
    return RateLimitStatus(
      remaining: remaining < 0 ? 0 : remaining,
      resetTime: _resetTime(now),
      exceeded: _requests.length >= config.maxRequests,
    );
  }

  @override
  Future<void> acquire() async {
    while (true) {
      final status = checkRateLimit();
      if (!status.exceeded) return;
      final now = DateTime.now().millisecondsSinceEpoch;
      final waitMs = status.resetTime - now;
      await Future<void>.delayed(
        Duration(milliseconds: waitMs < 1 ? 1 : waitMs),
      );
    }
  }

  void _trim(int now) {
    final windowStart = now - config.windowMs;
    _requests.removeWhere((timestamp) => timestamp <= windowStart);
  }

  int _resetTime(int now) {
    if (_requests.isEmpty) return now;
    return _requests.first + config.windowMs;
  }
}

class RateLimitGate {
  RateLimitGate({
    required RateLimitConfig config,
    required RateLimitAlgorithm algorithm,
  }) : _limiter = switch (algorithm) {
          RateLimitAlgorithm.tokenBucket => TokenBucketRateLimiter(config),
          RateLimitAlgorithm.slidingWindow => SlidingWindowRateLimiter(config),
        };

  final AlgorithmRateLimiter _limiter;

  Future<void> acquire() => _limiter.acquire();
}
