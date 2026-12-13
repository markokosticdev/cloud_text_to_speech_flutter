class AudioOutputFormatAmazon {
  AudioOutputFormatAmazon._();

  static const String pcm = "pcm";
  static const String mp3 = "mp3";
  static const String oggVorbis = "ogg_vorbis";
  static const String oggOpus = "ogg_opus";
  static const String mulaw = "mulaw";
  static const String alaw = "alaw";

  /// Sample rate Polly requires for formats that accept only one value.
  static String? sampleRateFor(String outputFormat) {
    switch (outputFormat) {
      case mulaw:
      case alaw:
        return '8000';
      case oggOpus:
        return '48000';
      default:
        return null;
    }
  }
}
