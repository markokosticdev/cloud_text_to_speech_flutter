import 'package:cloud_text_to_speech/src/amazon/audio/audio_output_stream_format.dart';
import 'package:cloud_text_to_speech/src/google/audio/audio_output_stream_format.dart';
import 'package:cloud_text_to_speech/src/microsoft/audio/audio_output_stream_format.dart';
import 'package:cloud_text_to_speech/src/universal/audio/audio_output_format_mapper.dart';
import 'package:cloud_text_to_speech/src/universal/audio/audio_output_stream_format.dart';

class AudioOutputStreamFormatMapperUniversal {
  const AudioOutputStreamFormatMapperUniversal({
    this.google,
    this.microsoft,
    this.amazon,
  });

  final AudioFormatMapper? google;
  final AudioFormatMapper? microsoft;
  final AudioFormatMapper? amazon;

  String toGoogle(String universalFormat) {
    final custom = google;
    if (custom != null) return custom(universalFormat);
    return AudioOutputStreamFormatMapper.toGoogle(universalFormat);
  }

  String toMicrosoft(String universalFormat) {
    final custom = microsoft;
    if (custom != null) return custom(universalFormat);
    return AudioOutputStreamFormatMapper.toMicrosoft(universalFormat);
  }

  String toAmazon(String universalFormat) {
    final custom = amazon;
    if (custom != null) return custom(universalFormat);
    return AudioOutputStreamFormatMapper.toAmazon(universalFormat);
  }
}

class AudioOutputStreamFormatMapper {
  static String toGoogle(String universalFormat) {
    switch (universalFormat) {
      case AudioOutputStreamFormatUniversal.pcm16Bit8KhzMono:
      case AudioOutputStreamFormatUniversal.pcm16Bit16KhzMono:
      case AudioOutputStreamFormatUniversal.pcm16Bit24KhzMono:
        return AudioOutputStreamFormatGoogle.linear16;
      case AudioOutputStreamFormatUniversal.mp3_32k:
      case AudioOutputStreamFormatUniversal.mp3_64k:
      case AudioOutputStreamFormatUniversal.mp3_128k:
        return AudioOutputStreamFormatGoogle.mp3;
      case AudioOutputStreamFormatUniversal.mulaw:
        return AudioOutputStreamFormatGoogle.mulaw;
      default:
        throw UnsupportedError(
          'StreamFormat $universalFormat is not supported',
        );
    }
  }

  static String toMicrosoft(String universalFormat) {
    switch (universalFormat) {
      case AudioOutputStreamFormatUniversal.pcm16Bit8KhzMono:
        return AudioOutputStreamFormatMicrosoft.raw8Khz8BitMonoMulaw;
      case AudioOutputStreamFormatUniversal.pcm16Bit16KhzMono:
        return AudioOutputStreamFormatMicrosoft.raw16Khz16BitMonoPcm;
      case AudioOutputStreamFormatUniversal.pcm16Bit24KhzMono:
        return AudioOutputStreamFormatMicrosoft.raw24Khz16BitMonoPcm;
      case AudioOutputStreamFormatUniversal.mp3_32k:
        return AudioOutputStreamFormatMicrosoft.audio16Khz32kBitrateMonoMp3;
      case AudioOutputStreamFormatUniversal.mp3_64k:
        return AudioOutputStreamFormatMicrosoft.audio16Khz64kBitrateMonoMp3;
      case AudioOutputStreamFormatUniversal.mp3_128k:
        return AudioOutputStreamFormatMicrosoft.audio16Khz128kBitrateMonoMp3;
      case AudioOutputStreamFormatUniversal.mulaw:
        return AudioOutputStreamFormatMicrosoft.raw8Khz8BitMonoMulaw;
      default:
        throw UnsupportedError(
          'StreamFormat $universalFormat is not supported',
        );
    }
  }

  static String toAmazon(String universalFormat) {
    switch (universalFormat) {
      case AudioOutputStreamFormatUniversal.pcm16Bit8KhzMono:
      case AudioOutputStreamFormatUniversal.pcm16Bit16KhzMono:
      case AudioOutputStreamFormatUniversal.pcm16Bit24KhzMono:
        return AudioOutputStreamFormatAmazon.pcm;
      case AudioOutputStreamFormatUniversal.mp3_32k:
      case AudioOutputStreamFormatUniversal.mp3_64k:
      case AudioOutputStreamFormatUniversal.mp3_128k:
        return AudioOutputStreamFormatAmazon.mp3;
      case AudioOutputStreamFormatUniversal.mulaw:
        return AudioOutputStreamFormatAmazon.mulaw;
      default:
        throw UnsupportedError(
          'StreamFormat $universalFormat is not supported',
        );
    }
  }
}
