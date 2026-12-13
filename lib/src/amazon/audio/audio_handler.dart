import 'dart:convert';

import 'package:cloud_text_to_speech/src/amazon/audio/audio_client.dart';
import 'package:cloud_text_to_speech/src/amazon/audio/audio_output_format.dart';
import 'package:cloud_text_to_speech/src/amazon/audio/engine.dart';
import 'package:cloud_text_to_speech/src/amazon/audio/audio_request_param.dart';
import 'package:cloud_text_to_speech/src/amazon/audio/audio_response_mapper.dart';
import 'package:cloud_text_to_speech/src/amazon/audio/audio_responses.dart';
import 'package:cloud_text_to_speech/src/amazon/common/constants.dart';
import 'package:cloud_text_to_speech/src/amazon/ssml/ssml.dart';
import 'package:cloud_text_to_speech/src/amazon/text/text.dart';
import 'package:cloud_text_to_speech/src/common/convert/audio/audio_batch_handler.dart';
import 'package:cloud_text_to_speech/src/common/convert/audio/audio_joiner.dart';
import 'package:cloud_text_to_speech/src/common/convert/process_options.dart';
import 'package:cloud_text_to_speech/src/common/http/http_rate_limiter.dart';
import 'package:http/http.dart' as http;

class AudioHandlerAmazon {
  Future<AudioSuccessAmazon> getAudio(
    AudioRequestParamsAmazon params, {
    http.Client? httpClient,
  }) async {
    final ownsClient = httpClient == null;
    final rawClient = httpClient ?? http.Client();
    final audioClient = AudioClientAmazon(
      client: rawClient,
      useConfigRateLimiter: ownsClient,
      retries: params.processOptions.retryOptions?.maxRetries ?? 3,
      retryDelay: Duration(
        milliseconds: params.processOptions.retryOptions?.initialDelay ?? 200,
      ),
      algorithmGate: _gate(params.processOptions),
    );
    final mapper = AudioResponseMapperAmazon();

    try {
      final engine = resolveAmazonEngine(
        supported: params.voice.engines,
        requested: params.engine,
        voiceCode: params.voice.code,
      );
      final chunks = params.isSsml
          ? SsmlAmazon(
              ssml: params.ssml,
              ssmlChunks: params.ssmlChunks,
              rate: params.rate,
              pitch: params.pitch,
              options: params.ssmlOptions,
            ).processedSsmlChunks()
          : TextAmazon(
              text: params.text,
              textChunks: params.textChunks,
              rate: params.rate,
              pitch: params.pitch,
              voice: params.voice,
              options: params.textOptions,
            ).processedTextChunks();
      for (final chunk in chunks) {
        _requireAmazonTextLimit(chunk, ssml: params.isSsml);
      }

      final results =
          await _synthesize(params, chunks, engine, audioClient, mapper);
      final successes =
          requireChunkResults<AudioSuccessAmazon>(results, 'amazon');
      return AudioSuccessAmazon(
        audio: AudioJoiner.join(
          successes.map((item) => item.audio).toList(growable: false),
        ),
      );
    } finally {
      if (ownsClient) rawClient.close();
    }
  }

  RateLimitGate? _gate(ConvertProcessOptions options) {
    final config = options.getRateLimitConfig('amazon');
    if (config == null) return null;
    return RateLimitGate(
      config: config,
      algorithm: options.rateLimitOptions.algorithm,
    );
  }

  Future<List<AudioSuccessAmazon?>> _synthesize(
    AudioRequestParamsAmazon params,
    List<String> chunks,
    String? engine,
    AudioClientAmazon audioClient,
    AudioResponseMapperAmazon mapper,
  ) {
    Future<AudioSuccessAmazon> process(String batch) =>
        _post(params, batch, engine, audioClient, mapper);
    final processing = params.processOptions.toProcessingOptions();
    if (params.processOptions.processAsync) {
      return AudioBatchHandler.handleAsync<AudioSuccessAmazon>(
        chunks,
        process,
        params.processOptions.processLimit,
        processing,
      );
    }
    return AudioBatchHandler.handleSync<AudioSuccessAmazon>(
      chunks,
      process,
      processing,
    );
  }

  Future<AudioSuccessAmazon> _post(
    AudioRequestParamsAmazon params,
    String payload,
    String? engine,
    AudioClientAmazon audioClient,
    AudioResponseMapperAmazon mapper,
  ) async {
    final sampleRate =
        AudioOutputFormatAmazon.sampleRateFor(params.audioFormat);
    final body = <String, dynamic>{
      'OutputFormat': params.audioFormat,
      'Text': payload,
      'TextType': params.isSsml ? 'ssml' : 'text',
      'VoiceId': params.voice.code,
      'Engine': ?engine,
      'SampleRate': ?sampleRate,
    };
    final response = await audioClient.post(
      Uri.parse(EndpointsAmazon.tts),
      body: jsonEncode(body),
    );
    final audioResponse = mapper.map(response);
    if (audioResponse is AudioSuccessAmazon) return audioResponse;
    throw audioResponse;
  }
}

const int _amazonTotalCharacterLimit = 6000;
const int _amazonBilledCharacterLimit = 3000;

void _requireAmazonTextLimit(String payload, {required bool ssml}) {
  if (payload.length > _amazonTotalCharacterLimit) {
    throw ArgumentError(
      'Amazon Polly accepts at most 6000 characters, with at most 3000 billed characters.',
    );
  }
  final billed = ssml
      ? payload.replaceAll(RegExp(r'<[^>]*>'), '').length
      : payload.length;
  if (billed > _amazonBilledCharacterLimit) {
    throw ArgumentError(
      'Amazon Polly accepts at most 3000 billed characters.',
    );
  }
}
