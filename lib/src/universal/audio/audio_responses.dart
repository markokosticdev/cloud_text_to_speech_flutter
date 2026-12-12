import 'dart:typed_data';

import 'package:cloud_text_to_speech/src/common/http/base_response.dart';

abstract class AudioResponseUniversal extends BaseResponse {
  AudioResponseUniversal({required super.code, required super.reason});
}

class AudioSuccessUniversal extends AudioResponseUniversal {
  AudioSuccessUniversal({
    required this.audio,
    required super.code,
    required super.reason,
  });
  final Uint8List audio;
}
