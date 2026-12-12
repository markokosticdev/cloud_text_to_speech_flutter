import 'dart:typed_data';

class AudioJoiner {
  AudioJoiner._();

  static Uint8List join(List<Uint8List> audios) {
    final totalLength = audios.fold<int>(0, (sum, array) => sum + array.length);
    final result = Uint8List(totalLength);
    var offset = 0;
    for (final array in audios) {
      result.setRange(offset, offset + array.length, array);
      offset += array.length;
    }
    return result;
  }
}
