// ignore_for_file: implementation_imports

import 'package:aws_client/src/shared/shared.dart' as aws;
import 'package:cloud_text_to_speech/src/amazon/common/config.dart';

class VoicesClientAmazon {
  Future<List<Map<String, dynamic>>> describeVoices() async {
    final protocol = aws.RestJsonProtocol(
      service: const aws.ServiceMetadata(endpointPrefix: 'polly'),
      region: ConfigAmazon.region,
      credentials: ConfigAmazon.credentials,
    );

    try {
      final voices = <Map<String, dynamic>>[];
      String? nextToken;

      do {
        final response = await protocol.send(
          method: 'GET',
          requestUri: '/v1/voices',
          queryParams: nextToken == null
              ? null
              : <String, List<String>>{
                  'NextToken': <String>[nextToken],
                },
          exceptionFnMap: const <String, aws.AwsExceptionFn>{},
        );

        final responseVoices = response['Voices'] as List<dynamic>? ?? const [];
        voices.addAll(
          responseVoices.map(
            (voice) => Map<String, dynamic>.from(voice as Map),
          ),
        );
        nextToken = response['NextToken'] as String?;
      } while (nextToken != null && nextToken.isNotEmpty);

      return voices;
    } finally {
      protocol.close();
    }
  }
}
