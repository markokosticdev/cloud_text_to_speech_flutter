import 'package:cloud_text_to_speech/src/amazon/audio/audio_output_format.dart';

class AudioOutputStreamFormatAmazon {
  AudioOutputStreamFormatAmazon._();

  static const String pcm = AudioOutputFormatAmazon.pcm;
  static const String mp3 = AudioOutputFormatAmazon.mp3;
  static const String oggVorbis = AudioOutputFormatAmazon.oggVorbis;
  static const String oggOpus = AudioOutputFormatAmazon.oggOpus;
  static const String mulaw = AudioOutputFormatAmazon.mulaw;
  static const String alaw = AudioOutputFormatAmazon.alaw;
}
