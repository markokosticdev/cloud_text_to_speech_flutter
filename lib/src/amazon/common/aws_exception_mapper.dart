import 'package:aws_client/polly_2016_06_10.dart' as polly;
import 'package:cloud_text_to_speech/src/amazon/audio/audio_responses.dart';
import 'package:cloud_text_to_speech/src/amazon/voices/voices_responses.dart';

VoicesResponseAmazon mapVoicesExceptionAmazon(Object error) {
  if (error is polly.InvalidNextTokenException) {
    return VoicesFailedBadRequestAmazon(reasonPhrase: error.message);
  }
  if (error is polly.ServiceFailureException) {
    return VoicesFailedBadGateWayAmazon();
  }
  if (_looksUnauthorized(error)) {
    return VoicesFailedUnauthorizedAmazon();
  }
  if (_looksRateLimited(error)) {
    return VoicesFailedTooManyRequestsAmazon();
  }

  return VoicesFailedUnknownErrorAmazon(
    code: _statusCodeFrom(error) ?? 500,
    reason: error.toString(),
  );
}

AudioResponseAmazon mapAudioExceptionAmazon(Object error) {
  if (error is polly.InvalidLexiconException ||
      error is polly.InvalidSampleRateException ||
      error is polly.InvalidSsmlException ||
      error is polly.LanguageNotSupportedException ||
      error is polly.LexiconNotFoundException ||
      error is polly.TextLengthExceededException ||
      error is polly.EngineNotSupportedException) {
    return AudioFailedBadRequestAmazon(reasonPhrase: _messageFrom(error));
  }
  if (error is polly.MarksNotSupportedForFormatException ||
      error is polly.SsmlMarksNotSupportedForTextTypeException) {
    return AudioFailedUnsupportedAmazon();
  }
  if (error is polly.ServiceFailureException) {
    return AudioFailedBadGatewayAmazon();
  }
  if (_looksUnauthorized(error)) {
    return AudioFailedUnauthorizedAmazon();
  }
  if (_looksRateLimited(error)) {
    return AudioFailedTooManyRequestAmazon();
  }
  if (error is FormatException || error is ArgumentError) {
    return AudioFailedUnsupportedAmazon();
  }

  return AudioFailedUnknownErrorAmazon(
    code: _statusCodeFrom(error) ?? 500,
    reason: error.toString(),
  );
}

String? _messageFrom(Object error) {
  return switch (error) {
    polly.InvalidLexiconException(message: final message) => message,
    polly.InvalidSampleRateException(message: final message) => message,
    polly.InvalidSsmlException(message: final message) => message,
    polly.LanguageNotSupportedException(message: final message) => message,
    polly.LexiconNotFoundException(message: final message) => message,
    polly.TextLengthExceededException(message: final message) => message,
    polly.EngineNotSupportedException(message: final message) => message,
    _ => null,
  };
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
