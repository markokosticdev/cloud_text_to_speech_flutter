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
