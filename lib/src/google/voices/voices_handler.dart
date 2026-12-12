import 'package:cloud_text_to_speech/src/common/cache/cache_manager.dart';
import 'package:cloud_text_to_speech/src/google/auth/authentication_types.dart';
import 'package:cloud_text_to_speech/src/google/common/constants.dart';
import 'package:cloud_text_to_speech/src/google/voices/voices_client.dart';
import 'package:cloud_text_to_speech/src/google/voices/voices_response_mapper.dart';
import 'package:cloud_text_to_speech/src/google/voices/voices_responses.dart';
import 'package:http/http.dart' as http;

class VoicesHandlerGoogle {
  static const String cacheKey = 'google:voices:default';
  static const int cacheTtlMs = 1800000;

  Future<VoicesSuccessGoogle> getVoices(
    AuthenticationHeaderGoogle authHeader, {
    http.Client? httpClient,
  }) async {
    final cache = CacheInstances.voiceCache;
    final cached = cache.get(cacheKey);
    if (cached is VoicesSuccessGoogle) return cached;

    final ownsClient = httpClient == null;
    final rawClient = httpClient ?? http.Client();
    final voiceClient = VoicesClientGoogle(
      client: rawClient,
      header: authHeader,
      useConfigRateLimiter: ownsClient,
    );

    try {
      final mapper = VoicesResponseMapperGoogle();
      final response = await voiceClient.get(Uri.parse(EndpointsGoogle.voices));
      final voicesResponse = mapper.map(response);
      if (voicesResponse is VoicesSuccessGoogle) {
        cache.set(cacheKey, voicesResponse, cacheTtlMs);
        return voicesResponse;
      }
      throw voicesResponse;
    } finally {
      if (ownsClient) rawClient.close();
    }
  }

  static void clearCache() {
    CacheInstances.voiceCache.invalidatePattern(r'^google:voices:');
  }

  static ({int entries, double hitRate}) getCacheStats() {
    final cache = CacheInstances.voiceCache;
    final stats = cache.getStats();
    final entries =
        cache.keys().where((key) => key.startsWith('google:voices:')).length;
    return (entries: entries, hitRate: stats.hitRate);
  }
}
