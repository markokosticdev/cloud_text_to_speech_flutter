import 'dart:convert';

import 'package:aws_common/aws_common.dart';
import 'package:aws_signature_v4/aws_signature_v4.dart';
import 'package:cloud_text_to_speech/src/amazon/common/config.dart';
import 'package:http/http.dart' as http;

/// Signs one Polly request with SigV4 and writes the headers onto [request].
///
/// A new signer is used for each call so credentials are not stored on an
/// interceptor that would sign the request again on a later send.
void signAmazonRequest(http.BaseRequest request) {
  final signer = AWSSigV4Signer(
    credentialsProvider: AWSCredentialsProvider(
      AWSCredentials(ConfigAmazon.keyId, ConfigAmazon.accessKey),
    ),
  );
  final payload = request is http.Request
      ? utf8.encode(request.body)
      : const <int>[];
  final signed = signer.signSync(
    AWSHttpRequest(
      method: AWSHttpMethod.fromString(request.method),
      uri: request.url,
      headers: Map<String, String>.from(request.headers),
      body: payload,
    ),
    credentialScope: AWSCredentialScope(
      region: ConfigAmazon.region,
      service: AWSService.polly,
    ),
  );
  request.headers.addAll(signed.headers);
}
