import 'dart:convert';
import 'dart:io';

import 'package:cloud_text_to_speech/cloud_text_to_speech.dart';

class LiveTtsCredentials {
  LiveTtsCredentials({
    this.googleApiKey,
    this.microsoftSubscriptionKey,
    this.microsoftRegion,
    this.amazonKeyId,
    this.amazonAccessKey,
    this.amazonRegion,
    required this.sampleText,
  });

  factory LiveTtsCredentials.load() {
    final file = File(_localCredentialsPath);
    if (!file.existsSync()) {
      return LiveTtsCredentials(
        sampleText: _defaultSampleText,
      );
    }

    final dynamic decoded = jsonDecode(file.readAsStringSync());
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Expected a JSON object in test/live_tts_credentials.local.json.',
      );
    }

    return LiveTtsCredentials(
      googleApiKey: _readString(decoded, 'googleApiKey'),
      microsoftSubscriptionKey:
          _readString(decoded, 'microsoftSubscriptionKey'),
      microsoftRegion: _readString(decoded, 'microsoftRegion'),
      amazonKeyId: _readString(decoded, 'amazonKeyId'),
      amazonAccessKey: _readString(decoded, 'amazonAccessKey'),
      amazonRegion: _readString(decoded, 'amazonRegion'),
      sampleText:
          _readString(decoded, 'sampleText') ?? _defaultSampleText,
    );
  }

  static const String _localCredentialsPath =
      'test/live_tts_credentials.local.json';
  static const String _defaultSampleText =
      'This is a live integration test for cloud_text_to_speech.';

  final String? googleApiKey;
  final String? microsoftSubscriptionKey;
  final String? microsoftRegion;
  final String? amazonKeyId;
  final String? amazonAccessKey;
  final String? amazonRegion;
  final String sampleText;

  bool get hasGoogle =>
      _hasValue(googleApiKey);

  bool get hasMicrosoft =>
      _hasValue(microsoftSubscriptionKey) && _hasValue(microsoftRegion);

  bool get hasAmazon =>
      _hasValue(amazonKeyId) &&
      _hasValue(amazonAccessKey) &&
      _hasValue(amazonRegion);

  bool get hasAnyProvider => configuredProviders.isNotEmpty;

  List<String> get configuredProviders => [
        if (hasGoogle) TtsProviders.google,
        if (hasMicrosoft) TtsProviders.microsoft,
        if (hasAmazon) TtsProviders.amazon,
      ];

  String get initialProvider =>
      configuredProviders.length > 1
          ? TtsProviders.combine
          : configuredProviders.first;

  String? skipReasonForProvider(String provider) {
    if (!hasAnyProvider) {
      return 'Missing $_localCredentialsPath. Copy the example file and add credentials.';
    }

    return switch (provider) {
      TtsProviders.google =>
        hasGoogle ? null : 'Google credentials are missing in $_localCredentialsPath.',
      TtsProviders.microsoft =>
        hasMicrosoft ? null : 'Microsoft credentials are missing in $_localCredentialsPath.',
      TtsProviders.amazon =>
        hasAmazon ? null : 'Amazon credentials are missing in $_localCredentialsPath.',
      TtsProviders.combine => configuredProviders.length > 1
          ? null
          : 'At least two configured providers are required for combine mode.',
      _ => 'Unknown provider: $provider',
    };
  }

  InitParamsGoogle? get googleParams =>
      hasGoogle ? InitParamsGoogle(apiKey: googleApiKey!) : null;

  InitParamsMicrosoft? get microsoftParams => hasMicrosoft
      ? InitParamsMicrosoft(
          subscriptionKey: microsoftSubscriptionKey!,
          region: microsoftRegion!,
        )
      : null;

  InitParamsAmazon? get amazonParams => hasAmazon
      ? InitParamsAmazon(
          keyId: amazonKeyId!,
          accessKey: amazonAccessKey!,
          region: amazonRegion!,
        )
      : null;

  static String? _readString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) {
      return null;
    }
    if (value is! String) {
      throw FormatException('Expected "$key" to be a string.');
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static bool _hasValue(String? value) => value != null && value.isNotEmpty;
}
