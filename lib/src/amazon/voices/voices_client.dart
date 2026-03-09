import 'package:cloud_text_to_speech/src/amazon/common/config.dart';
import 'package:aws_client/polly_2016_06_10.dart' as polly;

class VoicesClientAmazon {
  Future<List<polly.Voice>> describeVoices() async {
    final client = polly.Polly(
      region: ConfigAmazon.region,
      credentials: ConfigAmazon.credentials,
    );

    try {
      final voices = <polly.Voice>[];
      String? nextToken;

      do {
        final response = await client.describeVoices(nextToken: nextToken);
        voices.addAll(response.voices ?? const []);
        nextToken = response.nextToken;
      } while (nextToken != null && nextToken.isNotEmpty);

      return voices;
    } finally {
      client.close();
    }
  }
}
