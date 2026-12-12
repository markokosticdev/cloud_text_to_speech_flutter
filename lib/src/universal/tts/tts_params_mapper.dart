import 'package:cloud_text_to_speech/src/amazon/tts/tts_params.dart';
import 'package:cloud_text_to_speech/src/amazon/voices/voice_model.dart';
import 'package:cloud_text_to_speech/src/common/convert/process_options.dart';
import 'package:cloud_text_to_speech/src/google/tts/tts_params.dart';
import 'package:cloud_text_to_speech/src/google/voices/voice_model.dart';
import 'package:cloud_text_to_speech/src/microsoft/tts/tts_params.dart';
import 'package:cloud_text_to_speech/src/microsoft/voices/voice_model.dart';
import 'package:cloud_text_to_speech/src/universal/tts/tts_params.dart';

class TtsParamsMapper {
  static TtsParamsGoogle toGoogle(TtsParamsUniversal universalParams) {
    return TtsParamsGoogle(
      voice: VoiceGoogle(
        engines: universalParams.voice.engines,
        code: universalParams.voice.code,
        name: universalParams.voice.name,
        nativeName: universalParams.voice.nativeName,
        gender: universalParams.voice.gender,
        locale: universalParams.voice.locale,
      ),
      text: universalParams.text,
      textChunks: universalParams.textChunks,
      ssml: universalParams.ssml,
      ssmlChunks: universalParams.ssmlChunks,
      audioFormat: universalParams.audioFormatMapper
          .toGoogle(universalParams.audioFormat),
      audioStreamFormat: _mapStream(
        universalParams.audioStreamFormat,
        universalParams.audioStreamFormatMapper.toGoogle,
      ),
      rate: universalParams.rate,
      pitch: universalParams.pitch,
      processOptions: _copyProcess(universalParams.processOptions),
      textOptions: universalParams.textOptions,
      ssmlOptions: universalParams.ssmlOptions,
    );
  }

  static TtsParamsMicrosoft toMicrosoft(TtsParamsUniversal universalParams) {
    return TtsParamsMicrosoft(
      voice: VoiceMicrosoft(
        engines: universalParams.voice.engines,
        code: universalParams.voice.code,
        name: universalParams.voice.name,
        nativeName: universalParams.voice.nativeName,
        gender: universalParams.voice.gender,
        locale: universalParams.voice.locale,
      ),
      text: universalParams.text,
      textChunks: universalParams.textChunks,
      ssml: universalParams.ssml,
      ssmlChunks: universalParams.ssmlChunks,
      audioFormat: universalParams.audioFormatMapper
          .toMicrosoft(universalParams.audioFormat),
      audioStreamFormat: _mapStream(
        universalParams.audioStreamFormat,
        universalParams.audioStreamFormatMapper.toMicrosoft,
      ),
      rate: universalParams.rate,
      pitch: universalParams.pitch,
      processOptions: _copyProcess(universalParams.processOptions),
      textOptions: universalParams.textOptions,
      ssmlOptions: universalParams.ssmlOptions,
    );
  }

  static TtsParamsAmazon toAmazon(TtsParamsUniversal universalParams) {
    return TtsParamsAmazon(
      voice: VoiceAmazon(
        engines: universalParams.voice.engines,
        code: universalParams.voice.code,
        name: universalParams.voice.name,
        nativeName: universalParams.voice.nativeName,
        gender: universalParams.voice.gender,
        locale: universalParams.voice.locale,
      ),
      text: universalParams.text,
      textChunks: universalParams.textChunks,
      ssml: universalParams.ssml,
      ssmlChunks: universalParams.ssmlChunks,
      audioFormat: universalParams.audioFormatMapper
          .toAmazon(universalParams.audioFormat),
      audioStreamFormat: _mapStream(
        universalParams.audioStreamFormat,
        universalParams.audioStreamFormatMapper.toAmazon,
      ),
      rate: universalParams.rate,
      pitch: universalParams.pitch,
      processOptions: _copyProcess(universalParams.processOptions),
      textOptions: universalParams.textOptions,
      ssmlOptions: universalParams.ssmlOptions,
    );
  }

  static String? _mapStream(
    String? format,
    String Function(String format) mapper,
  ) {
    if (format == null) return null;
    return mapper(format);
  }

  static ConvertProcessOptions _copyProcess(ConvertProcessOptions options) {
    return ConvertProcessOptions(
      processAsync: options.processAsync,
      processLimit: options.processLimit,
      retryOptions: options.retryOptions,
      errorOptions: options.errorOptions,
      rateLimitOptions: options.rateLimitOptions,
      monitoringOptions: options.monitoringOptions,
    );
  }
}
