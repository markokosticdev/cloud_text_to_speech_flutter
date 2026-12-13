import 'package:cloud_text_to_speech/src/amazon/audio/audio_output_format.dart';
import 'package:cloud_text_to_speech/src/google/audio/audio_output_format.dart';
import 'package:cloud_text_to_speech/src/microsoft/audio/audio_output_format.dart';

import 'audio_output_format.dart';

typedef AudioFormatMapper = String Function(String universalFormat);

class AudioOutputFormatMapperUniversal {
  const AudioOutputFormatMapperUniversal({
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
    return AudioOutputFormatMapper.toGoogle(universalFormat);
  }

  String toMicrosoft(String universalFormat) {
    final custom = microsoft;
    if (custom != null) return custom(universalFormat);
    return AudioOutputFormatMapper.toMicrosoft(universalFormat);
  }

  String toAmazon(String universalFormat) {
    final custom = amazon;
    if (custom != null) return custom(universalFormat);
    return AudioOutputFormatMapper.toAmazon(universalFormat);
  }
}

class AudioOutputFormatMapper {
  static String toGoogle(String universalFormat) {
    switch (universalFormat) {
      case AudioOutputFormatUniversal.pcm16Bit8KhzMono:
      case AudioOutputFormatUniversal.pcm16Bit16KhzMono:
      case AudioOutputFormatUniversal.pcm16Bit24KhzMono:
        return AudioOutputFormatGoogle.linear16;
      case AudioOutputFormatUniversal.mp3_32k:
      case AudioOutputFormatUniversal.mp3_64k:
      case AudioOutputFormatUniversal.mp3_128k:
        return AudioOutputFormatGoogle.mp3;
      case AudioOutputFormatUniversal.mulaw:
        return AudioOutputFormatGoogle.mulaw;
      default:
        throw UnsupportedError('Format $universalFormat is not supported');
    }
  }

  static String toMicrosoft(String universalFormat) {
    switch (universalFormat) {
      case AudioOutputFormatUniversal.pcm16Bit8KhzMono:
        return AudioOutputFormatMicrosoft.raw8Khz8BitMonoMulaw;
      case AudioOutputFormatUniversal.pcm16Bit16KhzMono:
        return AudioOutputFormatMicrosoft.raw16Khz16BitMonoPcm;
      case AudioOutputFormatUniversal.pcm16Bit24KhzMono:
        return AudioOutputFormatMicrosoft.raw24Khz16BitMonoPcm;
      case AudioOutputFormatUniversal.mp3_32k:
        return AudioOutputFormatMicrosoft.audio16Khz32kBitrateMonoMp3;
      case AudioOutputFormatUniversal.mp3_64k:
        return AudioOutputFormatMicrosoft.audio16Khz64kBitrateMonoMp3;
      case AudioOutputFormatUniversal.mp3_128k:
        return AudioOutputFormatMicrosoft.audio16Khz128kBitrateMonoMp3;
      case AudioOutputFormatUniversal.mulaw:
        return AudioOutputFormatMicrosoft.raw8Khz8BitMonoMulaw;
      default:
        throw UnsupportedError('Format $universalFormat is not supported');
    }
  }

  static String toAmazon(String universalFormat) {
    switch (universalFormat) {
      case AudioOutputFormatUniversal.pcm16Bit8KhzMono:
      case AudioOutputFormatUniversal.pcm16Bit16KhzMono:
      case AudioOutputFormatUniversal.pcm16Bit24KhzMono:
        return AudioOutputFormatAmazon.pcm;
      case AudioOutputFormatUniversal.mp3_32k:
      case AudioOutputFormatUniversal.mp3_64k:
      case AudioOutputFormatUniversal.mp3_128k:
        return AudioOutputFormatAmazon.mp3;
      case AudioOutputFormatUniversal.mulaw:
        return AudioOutputFormatAmazon.mulaw;
      default:
        throw UnsupportedError('Format $universalFormat is not supported');
    }
  }
}
