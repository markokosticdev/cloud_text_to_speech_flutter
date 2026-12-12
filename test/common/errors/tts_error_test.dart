import 'package:cloud_text_to_speech/src/common/errors/tts_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TtsError', () {
    test('sets retryable defaults for transient error codes', () {
      final err = TtsError('network', TtsErrorCode.networkError);
      expect(err.retryable, true);
    });

    test('sets retryable false for validation errors', () {
      final err = TtsError('validation', TtsErrorCode.validationError);
      expect(err.retryable, false);
    });

    test('builds user friendly message', () {
      final err = TtsError(
        'raw',
        TtsErrorCode.invalidVoice,
        provider: 'google',
      );
      expect(err.getUserMessage().contains('Invalid voice specified'), true);
      expect(err.getUserMessage().contains('(google)'), true);
    });
  });

  group('Typed TTS errors', () {
    test('TtsAuthenticationError is non-retryable', () {
      final err = TtsAuthenticationError('auth failed', provider: 'microsoft');
      expect(err.code, TtsErrorCode.unauthorized);
      expect(err.retryable, false);
    });

    test('TtsRateLimitError carries retryAfter in context', () {
      final err = TtsRateLimitError('rate limited', retryAfter: 42);
      expect(err.code, TtsErrorCode.rateLimitExceeded);
      expect(err.context.retryAfter, 42);
    });

    test('TtsValidationError carries validation details', () {
      final err = TtsValidationError(
        'invalid params',
        validationErrors: const ['voice is required'],
      );
      expect(err.code, TtsErrorCode.validationError);
      expect(err.context.validationErrors?.isNotEmpty, true);
    });
  });
}
