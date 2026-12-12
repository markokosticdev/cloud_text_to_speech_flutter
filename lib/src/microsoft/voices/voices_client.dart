import 'package:cloud_text_to_speech/src/common/http/base_client.dart';
import 'package:cloud_text_to_speech/src/common/http/http_rate_limiter.dart';
import 'package:cloud_text_to_speech/src/microsoft/auth/authentication_types.dart';
import 'package:cloud_text_to_speech/src/microsoft/common/config.dart';
import 'package:http/http.dart' as http;

class VoicesClientMicrosoft extends BaseClient {
  VoicesClientMicrosoft(
      {required http.Client client,
      required AuthenticationHeaderMicrosoft header})
      : super(
          client: client,
          header: header,
          rateLimiter: ConfigMicrosoft.enableRateLimiter
              ? HttpRateLimiter(
                  minInterval: Duration(
                      milliseconds: ConfigMicrosoft.minRequestIntervalMs),
                )
              : null,
        );

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers[header!.type] = header!.headerValue;

    return sendWithReliability(request);
  }
}
