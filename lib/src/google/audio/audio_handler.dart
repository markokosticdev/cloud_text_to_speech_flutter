import 'dart:convert';

import 'package:cloud_text_to_speech/src/common/convert/audio/audio_batch_handler.dart';
import 'package:cloud_text_to_speech/src/common/convert/audio/audio_joiner.dart';
import 'package:cloud_text_to_speech/src/common/convert/process_options.dart';
import 'package:cloud_text_to_speech/src/common/http/http_rate_limiter.dart';
import 'package:cloud_text_to_speech/src/google/audio/audio_client.dart';
import 'package:cloud_text_to_speech/src/google/audio/audio_request_param.dart';
import 'package:cloud_text_to_speech/src/google/audio/audio_response_mapper.dart';
import 'package:cloud_text_to_speech/src/google/audio/audio_responses.dart';
import 'package:cloud_text_to_speech/src/google/auth/authentication_types.dart';
import 'package:cloud_text_to_speech/src/google/common/constants.dart';
import 'package:cloud_text_to_speech/src/google/ssml/ssml.dart';
import 'package:cloud_text_to_speech/src/google/text/text.dart';
import 'package:http/http.dart' as http;

class AudioHandlerGoogle {
  Future<AudioSuccessGoogle> getAudio(
    AudioRequestParamsGoogle params,
    AuthenticationHeaderGoogle authHeader, {
    http.Client? httpClient,
  }) async {
    final ownsClient = httpClient == null;
    final rawClient = httpClient ?? http.Client();
    final audioClient = AudioClientGoogle(
      client: rawClient,
      authHeader: authHeader,
      useConfigRateLimiter: ownsClient,
      retries: params.processOptions.retryOptions?.maxRetries ?? 3,
      retryDelay: Duration(
        milliseconds: params.processOptions.retryOptions?.initialDelay ?? 200,
      ),
      algorithmGate: _gate(params.processOptions),
    );
    final mapper = AudioResponseMapperGoogle();

    try {
      final chunks = params.isSsml
          ? SsmlGoogle(
              ssml: params.ssml,
              ssmlChunks: params.ssmlChunks,
              rate: params.rate,
              pitch: params.pitch,
              options: params.ssmlOptions,
            ).processedSsmlChunks()
          : TextGoogle(
              text: params.text,
              textChunks: params.textChunks,
              rate: params.rate,
              pitch: params.pitch,
              options: params.textOptions,
            ).processedTextChunks();
      for (final chunk in chunks) {
        if (utf8.encode(chunk).length > googleTextSplitLimit) {
          throw ArgumentError(
            'Google Cloud Text-to-Speech accepts at most 5000 bytes per request.',
          );
        }
      }

      final results = await _synthesize(params, chunks, audioClient, mapper);
      final successes =
          requireChunkResults<AudioSuccessGoogle>(results, 'google');
      return AudioSuccessGoogle(
        audio: AudioJoiner.join(
          successes.map((item) => item.audio).toList(growable: false),
        ),
      );
    } finally {
      if (ownsClient) rawClient.close();
    }
  }

  RateLimitGate? _gate(ConvertProcessOptions options) {
    final config = options.getRateLimitConfig('google');
    if (config == null) return null;
    return RateLimitGate(
      config: config,
      algorithm: options.rateLimitOptions.algorithm,
    );
  }

  Future<List<AudioSuccessGoogle?>> _synthesize(
    AudioRequestParamsGoogle params,
    List<String> chunks,
    AudioClientGoogle audioClient,
    AudioResponseMapperGoogle mapper,
  ) {
    Future<AudioSuccessGoogle> process(String batch) =>
        _post(params, batch, audioClient, mapper);
    final processing = params.processOptions.toProcessingOptions();
    if (params.processOptions.processAsync) {
      return AudioBatchHandler.handleAsync<AudioSuccessGoogle>(
        chunks,
        process,
        params.processOptions.processLimit,
        processing,
      );
    }
    return AudioBatchHandler.handleSync<AudioSuccessGoogle>(
      chunks,
      process,
      processing,
    );
  }

  Future<AudioSuccessGoogle> _post(
    AudioRequestParamsGoogle params,
    String payload,
    AudioClientGoogle audioClient,
    AudioResponseMapperGoogle mapper,
  ) async {
    final body = <String, dynamic>{
      'input': params.isSsml ? {'ssml': payload} : {'text': payload},
      'voice': {
        'name': params.voice.code,
        'languageCode': params.voice.locale.code,
      },
      'audioConfig': {'audioEncoding': params.audioFormat},
    };
    final response = await audioClient.post(
      Uri.parse(EndpointsGoogle.tts),
      body: jsonEncode(body),
    );
    final audioResponse = mapper.map(response);
    if (audioResponse is AudioSuccessGoogle) return audioResponse;
    throw audioResponse;
  }
}
