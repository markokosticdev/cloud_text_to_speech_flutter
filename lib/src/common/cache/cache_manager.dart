import 'dart:async';
import 'dart:convert';

class CacheEntry<T> {
  CacheEntry({
    required this.data,
    required this.timestamp,
    required this.ttl,
    required this.lastAccess,
  });

  final T data;
  final int timestamp;
  final int ttl;
  int hits = 0;
  int lastAccess;
}

class CacheOptions {
  const CacheOptions({
    this.defaultTtl = 300000,
    this.maxSize = 1000,
    this.cleanupInterval = 60000,
  });

  final int defaultTtl;
  final int maxSize;
  final int cleanupInterval;
}

class CacheStats {
  const CacheStats({
    required this.size,
    required this.hits,
    required this.misses,
    required this.evictions,
    required this.hitRate,
    required this.totalMemoryUsage,
  });

  final int size;
  final int hits;
  final int misses;
  final int evictions;
  final double hitRate;
  final int totalMemoryUsage;
}

class CacheManager<T> {
  CacheManager({CacheOptions options = const CacheOptions()})
      : _defaultTtl = options.defaultTtl,
        _maxSize = options.maxSize,
        _cleanupInterval = options.cleanupInterval {
    _startCleanupTimer();
  }

  final Map<String, CacheEntry<T>> _cache = <String, CacheEntry<T>>{};
  final int _defaultTtl;
  final int _maxSize;
  final int _cleanupInterval;
  Timer? _cleanupTimer;
  int _hits = 0;
  int _misses = 0;
  int _evictions = 0;

  void set(String key, T value, [int? ttl]) {
    final actualTtl = ttl ?? _defaultTtl;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_cache.length >= _maxSize && !_cache.containsKey(key)) {
      _evictLru();
    }
    _cache[key] = CacheEntry<T>(
      data: value,
      timestamp: now,
      ttl: actualTtl,
      lastAccess: now,
    );
  }

  T? get(String key) {
    final entry = _cache[key];
    if (entry == null) {
      _misses++;
      return null;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - entry.timestamp > entry.ttl) {
      _cache.remove(key);
      _misses++;
      return null;
    }
    entry.hits++;
    entry.lastAccess = now;
    _hits++;
    return entry.data;
  }

  bool has(String key) {
    final entry = _cache[key];
    if (entry == null) return false;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - entry.timestamp > entry.ttl) {
      _cache.remove(key);
      return false;
    }
    return true;
  }

  bool delete(String key) => _cache.remove(key) != null;

  void clear() {
    _cache.clear();
    _hits = 0;
    _misses = 0;
    _evictions = 0;
  }

  CacheStats getStats() {
    final total = _hits + _misses;
    final hitRate = total == 0 ? 0.0 : _hits / total;
    return CacheStats(
      size: _cache.length,
      hits: _hits,
      misses: _misses,
      evictions: _evictions,
      hitRate: (hitRate * 10000).round() / 100,
      totalMemoryUsage: _estimateMemoryUsage(),
    );
  }

  Future<K> getOrSet<K extends T>(
    String key,
    Future<K> Function() factory, [
    int? ttl,
  ]) async {
    final cached = get(key);
    if (cached is K) return cached;
    final value = await factory();
    set(key, value, ttl);
    return value;
  }

  int invalidatePattern(String pattern) {
    final regex = RegExp(pattern);
    final keys = _cache.keys.where(regex.hasMatch).toList(growable: false);
    for (final key in keys) {
      _cache.remove(key);
    }
    return keys.length;
  }

  List<String> keys() => _cache.keys.toList(growable: false);

  void stopCleanup() {
    _cleanupTimer?.cancel();
    _cleanupTimer = null;
  }

  void destroy() {
    stopCleanup();
    clear();
  }

  void _startCleanupTimer() {
    if (_cleanupInterval <= 0) return;
    _cleanupTimer = Timer.periodic(
      Duration(milliseconds: _cleanupInterval),
      (_) => _cleanup(),
    );
  }

  void _cleanup() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final expired = <String>[];
    _cache.forEach((key, entry) {
      if (now - entry.timestamp > entry.ttl) expired.add(key);
    });
    for (final key in expired) {
      _cache.remove(key);
    }
  }

  void _evictLru() {
    String? lruKey;
    var lruTime = 1 << 62;
    _cache.forEach((key, entry) {
      if (entry.lastAccess < lruTime) {
        lruTime = entry.lastAccess;
        lruKey = key;
      }
    });
    final key = lruKey;
    if (key != null) {
      _cache.remove(key);
      _evictions++;
    }
  }

  int _estimateMemoryUsage() {
    var size = 0;
    _cache.forEach((key, entry) {
      size += key.length * 2;
      size += 64;
      try {
        size += jsonEncode(entry.data).length * 2;
      } catch (_) {
        size += 128;
      }
    });
    return size;
  }
}

class CacheInstances {
  CacheInstances._();

  static CacheManager<Object?>? _voiceCache;
  static CacheManager<Object?>? _ssmlCache;
  static CacheManager<Object?>? _configCache;

  static CacheManager<Object?> get voiceCache {
    return _voiceCache ??= CacheManager<Object?>(
      options: const CacheOptions(
        defaultTtl: 1800000,
        maxSize: 100,
        cleanupInterval: 300000,
      ),
    );
  }

  static CacheManager<Object?> get ssmlCache {
    return _ssmlCache ??= CacheManager<Object?>(
      options: const CacheOptions(
        defaultTtl: 600000,
        maxSize: 500,
        cleanupInterval: 120000,
      ),
    );
  }

  static CacheManager<Object?> get configCache {
    return _configCache ??= CacheManager<Object?>(
      options: const CacheOptions(
        defaultTtl: 3600000,
        maxSize: 50,
        cleanupInterval: 600000,
      ),
    );
  }

  static void clearAll() {
    _voiceCache?.clear();
    _ssmlCache?.clear();
    _configCache?.clear();
  }

  static Map<String, CacheStats> getAllStats() {
    const empty = CacheStats(
      size: 0,
      hits: 0,
      misses: 0,
      evictions: 0,
      hitRate: 0,
      totalMemoryUsage: 0,
    );
    return <String, CacheStats>{
      'voices': _voiceCache?.getStats() ?? empty,
      'ssml': _ssmlCache?.getStats() ?? empty,
      'config': _configCache?.getStats() ?? empty,
    };
  }

  static void destroyAll() {
    _voiceCache?.destroy();
    _ssmlCache?.destroy();
    _configCache?.destroy();
    _voiceCache = null;
    _ssmlCache = null;
    _configCache = null;
  }
}
