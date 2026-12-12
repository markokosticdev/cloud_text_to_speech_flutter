import 'package:cloud_text_to_speech/src/common/convert/audio/audio_batch_handler.dart';
import 'package:cloud_text_to_speech/src/common/convert/audio/audio_joiner.dart';
import 'package:cloud_text_to_speech/src/common/convert/process_options.dart';
import 'package:cloud_text_to_speech/src/common/http/http_rate_limiter.dart';
import 'package:cloud_text_to_speech/src/microsoft/audio/audio_client.dart';
import 'package:cloud_text_to_speech/src/microsoft/audio/audio_request_param.dart';
import 'package:cloud_text_to_speech/src/microsoft/audio/audio_response_mapper.dart';
import 'package:cloud_text_to_speech/src/microsoft/audio/audio_responses.dart';
import 'package:cloud_text_to_speech/src/microsoft/audio/audio_type_header.dart';
import 'package:cloud_text_to_speech/src/microsoft/auth/authentication_types.dart';
import 'package:cloud_text_to_speech/src/microsoft/common/constants.dart';
import 'package:cloud_text_to_speech/src/microsoft/ssml/ssml.dart';
import 'package:cloud_text_to_speech/src/microsoft/text/text.dart';
import 'package:http/http.dart' as http;

class AudioHandlerMicrosoft {
  Future<AudioSuccessMicrosoft> getAudio(
    AudioRequestParamsMicrosoft params,
    AuthenticationHeaderMicrosoft authHeader, {
    http.Client? httpClient,
  }) async {
    final ownsClient = httpClient == null;
    final rawClient = httpClient ?? http.Client();
    final audioClient = AudioClientMicrosoft(
      client: rawClient,
      authHeader: authHeader,
      audioTypeHeader:
          AudioTypeHeaderMicrosoft(audioFormat: params.audioFormat),
      useConfigRateLimiter: ownsClient,
      retries: params.processOptions.retryOptions?.maxRetries ?? 3,
      retryDelay: Duration(
        milliseconds: params.processOptions.retryOptions?.initialDelay ?? 200,
      ),
      algorithmGate: _gate(params.processOptions),
    );
    final mapper = AudioResponseMapperMicrosoft();

    try {
      final chunks = params.isSsml
          ? SsmlMicrosoft(
              ssml: params.ssml,
              ssmlChunks: params.ssmlChunks,
              rate: params.rate,
              pitch: params.pitch,
              voice: params.voice,
              options: params.ssmlOptions,
              secondaryLocale: params.secondaryLocale,
            ).processedSsmlChunks()
          : TextMicrosoft(
              text: params.text,
              textChunks: params.textChunks,
              rate: params.rate,
              pitch: params.pitch,
              voice: params.voice,
              options: params.textOptions,
              secondaryLocale: params.secondaryLocale,
            ).processedTextChunks();

      final results = await _synthesize(params, chunks, audioClient, mapper);
      final successes =
          requireChunkResults<AudioSuccessMicrosoft>(results, 'microsoft');
      return AudioSuccessMicrosoft(
        audio: AudioJoiner.join(
          successes.map((item) => item.audio).toList(growable: false),
        ),
      );
    } finally {
      if (ownsClient) rawClient.close();
    }
  }

  RateLimitGate? _gate(ConvertProcessOptions options) {
    final config = options.getRateLimitConfig('microsoft');
    if (config == null) return null;
    return RateLimitGate(
      config: config,
      algorithm: options.rateLimitOptions.algorithm,
    );
  }

  Future<List<AudioSuccessMicrosoft?>> _synthesize(
    AudioRequestParamsMicrosoft params,
    List<String> chunks,
    AudioClientMicrosoft audioClient,
    AudioResponseMapperMicrosoft mapper,
  ) {
    Future<AudioSuccessMicrosoft> process(String batch) =>
        _post(batch, audioClient, mapper);
    final processing = params.processOptions.toProcessingOptions();
    if (params.processOptions.processAsync) {
      return AudioBatchHandler.handleAsync<AudioSuccessMicrosoft>(
        chunks,
        process,
        params.processOptions.processLimit,
        processing,
      );
    }
    return AudioBatchHandler.handleSync<AudioSuccessMicrosoft>(
      chunks,
      process,
      processing,
    );
  }

  Future<AudioSuccessMicrosoft> _post(
    String payload,
    AudioClientMicrosoft audioClient,
    AudioResponseMapperMicrosoft mapper,
  ) async {
    final response = await audioClient.post(
      Uri.parse(EndpointsMicrosoft.tts),
      body: payload,
    );
    final audioResponse = mapper.map(response);
    if (audioResponse is AudioSuccessMicrosoft) return audioResponse;
    throw audioResponse;
  }
}
