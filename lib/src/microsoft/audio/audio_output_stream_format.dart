import 'package:cloud_text_to_speech/src/microsoft/audio/audio_output_format.dart';

class AudioOutputStreamFormatMicrosoft {
  AudioOutputStreamFormatMicrosoft._();

  static const String raw16Khz16BitMonoPcm =
      AudioOutputFormatMicrosoft.raw16Khz16BitMonoPcm;
  static const String raw24Khz16BitMonoPcm =
      AudioOutputFormatMicrosoft.raw24Khz16BitMonoPcm;
  static const String raw8Khz8BitMonoMulaw =
      AudioOutputFormatMicrosoft.raw8Khz8BitMonoMulaw;
  static const String audio16Khz32kBitrateMonoMp3 =
      AudioOutputFormatMicrosoft.audio16Khz32kBitrateMonoMp3;
  static const String audio16Khz64kBitrateMonoMp3 =
      AudioOutputFormatMicrosoft.audio16Khz64kBitrateMonoMp3;
  static const String audio16Khz128kBitrateMonoMp3 =
      AudioOutputFormatMicrosoft.audio16Khz128kBitrateMonoMp3;
}
