import 'package:cloud_text_to_speech/src/common/http/base_response.dart';
import 'package:cloud_text_to_speech/src/universal/voices/voice_model.dart';

class VoicesResponseUniversal extends BaseResponse {
  VoicesResponseUniversal({required super.code, required super.reason});
}

class VoicesSuccessUniversal extends VoicesResponseUniversal {
  final List<VoiceUniversal> voices;

  VoicesSuccessUniversal({
    required this.voices,
    required super.code,
    required super.reason,
  });
}
