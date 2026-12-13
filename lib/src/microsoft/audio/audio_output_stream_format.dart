import 'package:cloud_text_to_speech/src/microsoft/audio/audio_output_format.dart';

class AudioOutputStreamFormatMicrosoft {
  AudioOutputStreamFormatMicrosoft._();

  static const String raw16Khz16BitMonoPcm =
      AudioOutputFormatMicrosoft.raw16Khz16BitMonoPcm;
  @Deprecated(
    'The current Speech REST audio output list does not include RIFF formats.',
  )
  static const String riff16Khz16BitMonopcm = 'riff-16khz-16bit-mono-pcm';
  static const String raw24Khz16BitMonoPcm =
      AudioOutputFormatMicrosoft.raw24Khz16BitMonoPcm;
  @Deprecated(
    'The current Speech REST audio output list does not include RIFF formats.',
  )
  static const String riff24Khz16BitMonoPcm = 'riff-24khz-16bit-mono-pcm';
  static const String raw48Khz16BitMonoPcm =
      AudioOutputFormatMicrosoft.raw48Khz16BitMonoPcm;
  @Deprecated(
    'The current Speech REST audio output list does not include RIFF formats.',
  )
  static const String riff48Khz16BitMonoPcm = 'riff-48khz-16bit-mono-pcm';
  static const String raw8Khz8BitMonoMulaw =
      AudioOutputFormatMicrosoft.raw8Khz8BitMonoMulaw;
  @Deprecated(
    'The current Speech REST audio output list does not include RIFF formats.',
  )
  static const String riff8Khz8BitMonoMulaw = 'riff-8khz-8bit-mono-mulaw';
  static const String raw8Khz8BitMonoAlaw =
      AudioOutputFormatMicrosoft.raw8Khz8BitMonoAlaw;
  @Deprecated(
    'The current Speech REST audio output list does not include RIFF formats.',
  )
  static const String riff8Khz8BitMonoAlaw = 'riff-8khz-8bit-mono-alaw';
  static const String raw8Khz16BitMonoPcm =
      AudioOutputFormatMicrosoft.raw8Khz16BitMonoPcm;
  static const String raw22050Hz16BitMonoPcm =
      AudioOutputFormatMicrosoft.raw22050Hz16BitMonoPcm;
  static const String raw44100Hz16BitMonoPcm =
      AudioOutputFormatMicrosoft.raw44100Hz16BitMonoPcm;
  static const String amrWb16000Hz = AudioOutputFormatMicrosoft.amrWb16000Hz;
  static const String audio16Khz16Bit32KbpsMonoOpus =
      AudioOutputFormatMicrosoft.audio16Khz16Bit32KbpsMonoOpus;
  static const String audio24Khz16Bit24KbpsMonoOpus =
      AudioOutputFormatMicrosoft.audio24Khz16Bit24KbpsMonoOpus;
  static const String audio24Khz16Bit48KbpsMonoOpus =
      AudioOutputFormatMicrosoft.audio24Khz16Bit48KbpsMonoOpus;
  static const String g72216Khz64Kbps =
      AudioOutputFormatMicrosoft.g72216Khz64Kbps;
  static const String webm24Khz16Bit24KbpsMonoOpus =
      AudioOutputFormatMicrosoft.webm24Khz16Bit24KbpsMonoOpus;
  static const String audio16Khz32kBitrateMonoMp3 =
      AudioOutputFormatMicrosoft.audio16Khz32kBitrateMonoMp3;
  static const String audio16Khz64kBitrateMonoMp3 =
      AudioOutputFormatMicrosoft.audio16Khz64kBitrateMonoMp3;
  static const String audio16Khz128kBitrateMonoMp3 =
      AudioOutputFormatMicrosoft.audio16Khz128kBitrateMonoMp3;
  static const String audio24Khz48kBitrateMonoMp3 =
      AudioOutputFormatMicrosoft.audio24Khz48kBitrateMonoMp3;
  static const String audio24Khz96kBitrateMonoMp3 =
      AudioOutputFormatMicrosoft.audio24Khz96kBitrateMonoMp3;
  static const String audio24Khz160kBitrateMonoMp3 =
      AudioOutputFormatMicrosoft.audio24Khz160kBitrateMonoMp3;
  static const String audio48Khz96kBitrateMonoMp3 =
      AudioOutputFormatMicrosoft.audio48Khz96kBitrateMonoMp3;
  static const String audio48Khz192kBitrateMonoMp3 =
      AudioOutputFormatMicrosoft.audio48Khz192kBitrateMonoMp3;
  static const String raw16Khz16BitMonoTrueSilk =
      AudioOutputFormatMicrosoft.raw16Khz16BitMonoTrueSilk;
  static const String raw24Khz16BitMonoTrueSilk =
      AudioOutputFormatMicrosoft.raw24Khz16BitMonoTrueSilk;
  static const String webm16Khz16BitMonoOpus =
      AudioOutputFormatMicrosoft.webm16Khz16BitMonoOpus;
  static const String webm24Khz16BitMonoOpus =
      AudioOutputFormatMicrosoft.webm24Khz16BitMonoOpus;
  static const String ogg16Khz16BitMonoOpus =
      AudioOutputFormatMicrosoft.ogg16Khz16BitMonoOpus;
  static const String ogg24Khz16BitMonoOpus =
      AudioOutputFormatMicrosoft.ogg24Khz16BitMonoOpus;
  static const String ogg48Khz16BitMonoOpus =
      AudioOutputFormatMicrosoft.ogg48Khz16BitMonoOpus;
}
