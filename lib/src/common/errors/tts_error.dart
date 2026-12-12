enum TtsErrorCode {
  initializationError,
  configurationError,
  validationError,
  unauthorized,
  invalidCredentials,
  badRequest,
  unsupportedFormat,
  invalidVoice,
  invalidSsml,
  rateLimitExceeded,
  quotaExceeded,
  networkError,
  timeout,
  badGateway,
  serviceUnavailable,
  internalError,
  unknownError,
}

class TtsErrorContext {
  TtsErrorContext({
    this.provider,
    this.endpoint,
    this.requestId,
    this.timestamp,
    this.retryCount,
    this.retryAfter,
    this.httpStatus,
    this.validationErrors,
  });

  final String? provider;
  final String? endpoint;
  final String? requestId;
  final int? timestamp;
  final int? retryCount;
  final int? retryAfter;
  final int? httpStatus;
  final List<String>? validationErrors;
}

class TtsError implements Exception {
  TtsError(
    this.message,
    this.code, {
    this.provider,
    bool? retryable,
    TtsErrorContext? context,
  })  : retryable = retryable ?? _defaultRetryable(code),
        timestamp = DateTime.now().millisecondsSinceEpoch,
        context = context ??
            TtsErrorContext(
              provider: provider,
              timestamp: DateTime.now().millisecondsSinceEpoch,
            );

  final String message;
  final TtsErrorCode code;
  final String? provider;
  final bool retryable;
  final int timestamp;
  final TtsErrorContext context;

  static bool _defaultRetryable(TtsErrorCode code) {
    const retryableCodes = <TtsErrorCode>{
      TtsErrorCode.rateLimitExceeded,
      TtsErrorCode.networkError,
      TtsErrorCode.timeout,
      TtsErrorCode.badGateway,
      TtsErrorCode.serviceUnavailable,
      TtsErrorCode.internalError,
    };
    return retryableCodes.contains(code);
  }

  String getUserMessage() {
    final providerText = provider == null ? '' : ' ($provider)';
    switch (code) {
      case TtsErrorCode.unauthorized:
        return 'Authentication failed$providerText. Please check your credentials.';
      case TtsErrorCode.rateLimitExceeded:
        return 'Rate limit exceeded$providerText. Please try again later.';
      case TtsErrorCode.invalidVoice:
        return 'Invalid voice specified$providerText. Please select a supported voice.';
      case TtsErrorCode.invalidSsml:
        return 'Invalid SSML content$providerText. Please check your SSML syntax.';
      case TtsErrorCode.networkError:
        return 'Network error$providerText. Please check your internet connection.';
      case TtsErrorCode.serviceUnavailable:
        return 'Service temporarily unavailable$providerText. Please try again later.';
      default:
        return message;
    }
  }

  @override
  String toString() => 'TtsError($code): $message';
}

class TtsAuthenticationError extends TtsError {
  TtsAuthenticationError(String message, {String? provider})
      : super(
          message,
          TtsErrorCode.unauthorized,
          provider: provider,
          retryable: false,
        );
}

class TtsRateLimitError extends TtsError {
  TtsRateLimitError(String message, {String? provider, int? retryAfter})
      : super(
          message,
          TtsErrorCode.rateLimitExceeded,
          provider: provider,
          retryable: true,
          context: TtsErrorContext(provider: provider, retryAfter: retryAfter),
        );
}

class TtsValidationError extends TtsError {
  TtsValidationError(
    String message, {
    List<String> validationErrors = const [],
    String? provider,
  }) : super(
          message,
          TtsErrorCode.validationError,
          provider: provider,
          retryable: false,
          context: TtsErrorContext(
            provider: provider,
            validationErrors: validationErrors,
          ),
        );
}
