// ignore_for_file: implementation_imports

import 'package:aws_client/src/shared/shared.dart' as aws;
import 'package:cloud_text_to_speech/src/amazon/audio/audio_responses.dart';
import 'package:cloud_text_to_speech/src/amazon/voices/voices_responses.dart';

VoicesResponseAmazon mapVoicesExceptionAmazon(Object error) {
  if (error is aws.GenericAwsException) {
    final code = int.tryParse(error.code);
    if (code == 400) {
      return VoicesFailedBadRequestAmazon(reasonPhrase: error.message);
    }
    if (code == 401 || code == 403 || _looksUnauthorized(error)) {
      return VoicesFailedUnauthorizedAmazon();
    }
    if (code == 429 || _looksRateLimited(error)) {
      return VoicesFailedTooManyRequestsAmazon();
    }
    if (code == 500 || code == 502) {
      return VoicesFailedBadGateWayAmazon();
    }
  }

  return VoicesFailedUnknownErrorAmazon(
    code: _statusCodeFrom(error) ?? 500,
    reason: error.toString(),
  );
}

AudioResponseAmazon mapAudioExceptionAmazon(Object error) {
  if (error is aws.GenericAwsException) {
    final code = int.tryParse(error.code);
    final type = (error.type ?? '').toLowerCase();
    if (type.contains('marksnotsupported') ||
        type.contains('ssmlmarksnotsupportedfortexttype') ||
        code == 415) {
      return AudioFailedUnsupportedAmazon();
    }
    if (code == 400) {
      return AudioFailedBadRequestAmazon(reasonPhrase: error.message);
    }
    if (code == 401 || code == 403 || _looksUnauthorized(error)) {
      return AudioFailedUnauthorizedAmazon();
    }
    if (code == 429 || _looksRateLimited(error)) {
      return AudioFailedTooManyRequestAmazon();
    }
    if (code == 500 || code == 502) {
      return AudioFailedBadGatewayAmazon();
    }
  }
  if (error is FormatException || error is ArgumentError) {
    return AudioFailedUnsupportedAmazon();
  }

  return AudioFailedUnknownErrorAmazon(
    code: _statusCodeFrom(error) ?? 500,
    reason: error.toString(),
  );
}

bool _looksUnauthorized(Object error) {
  final message = error.toString().toLowerCase();
  return message.contains('accessdenied') ||
      message.contains('access denied') ||
      message.contains('invalidclienttokenid') ||
      message.contains('missing authentication token') ||
      message.contains('signaturedoesnotmatch') ||
      message.contains('unrecognizedclient') ||
      message.contains('expiredtoken') ||
      message.contains('403');
}

bool _looksRateLimited(Object error) {
  final message = error.toString().toLowerCase();
  return message.contains('throttl') || message.contains('429');
}

int? _statusCodeFrom(Object error) {
  final match = RegExp(r'\b([1-5]\d\d)\b').firstMatch(error.toString());
  return match == null ? null : int.tryParse(match.group(1)!);
}
