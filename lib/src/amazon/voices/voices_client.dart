import 'package:cloud_text_to_speech/src/amazon/auth/request_signer.dart';
import 'package:cloud_text_to_speech/src/amazon/common/config.dart';
import 'package:cloud_text_to_speech/src/common/http/base_client.dart';
import 'package:cloud_text_to_speech/src/common/http/http_rate_limiter.dart';
import 'package:http/http.dart' as http;

class VoicesClientAmazon extends BaseClient {
  VoicesClientAmazon({required super.client})
      : super(
          rateLimiter: ConfigAmazon.enableRateLimiter
              ? HttpRateLimiter(
                  minInterval:
                      Duration(milliseconds: ConfigAmazon.minRequestIntervalMs),
                )
              : null,
        );

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    signAmazonRequest(request);
    return sendWithReliability(request);
  }
}
