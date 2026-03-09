import 'package:cloud_text_to_speech/src/amazon/common/aws_exception_mapper.dart';
import 'package:cloud_text_to_speech/src/amazon/voices/voices_client.dart';
import 'package:cloud_text_to_speech/src/amazon/voices/voice_model.dart';
import 'package:cloud_text_to_speech/src/amazon/voices/voices_responses.dart';
import 'package:cloud_text_to_speech/src/common/utils/helpers.dart';

class VoicesHandlerAmazon {
  Future<VoicesSuccessAmazon> getVoices() async {
    final voiceClient = VoicesClientAmazon();
    try {
      var voices = (await voiceClient.describeVoices())
          .map(VoiceAmazon.fromPollyVoice)
          .toList(growable: false);

      voices = Helpers.removeVoiceDuplicates(voices);
      voices = Helpers.sortVoices(voices);

      return VoicesSuccessAmazon(voices: voices);
    } catch (error) {
      throw mapVoicesExceptionAmazon(error);
    }
  }
}
