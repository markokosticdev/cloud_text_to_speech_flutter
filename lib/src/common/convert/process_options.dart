import 'package:cloud_text_to_speech/src/common/http/http_rate_limiter.dart';

const bool processAsyncDefault = true;
const int processLimitDefault = 4;

class ProcessRetryOptions {
  const ProcessRetryOptions({
    this.maxRetries = 3,
    this.initialDelay = 200,
    this.maxDelay = 2000,
    this.backoffMultiplier = 2,
    this.enableJitter = true,
  });

  final int maxRetries;
  final int initialDelay;
  final int maxDelay;
  final int backoffMultiplier;
  final bool enableJitter;
}

class ProcessErrorOptions {
  const ProcessErrorOptions({
    this.enableEnhancedErrors = true,
    this.throwOnFirstError = false,
    this.collectErrors = true,
  });

  final bool enableEnhancedErrors;
  final bool throwOnFirstError;
  final bool collectErrors;
}

class ProcessRateLimitOptions {
  const ProcessRateLimitOptions({
    this.enabled = false,
    this.algorithm = RateLimitAlgorithm.tokenBucket,
    this.customConfig,
  });

  final bool enabled;
  final RateLimitAlgorithm algorithm;
  final RateLimitConfig? customConfig;
}

class ProcessMonitoringOptions {
  const ProcessMonitoringOptions({
    this.enableProgressTracking = false,
    this.onProgress,
    this.onItemComplete,
    this.enableTiming = false,
    this.enableMemoryTracking = false,
  });

  final bool enableProgressTracking;
  final void Function(int completed, int total, [String? currentItem])?
      onProgress;
  final void Function(ProcessingResult result)? onItemComplete;
  final bool enableTiming;
  final bool enableMemoryTracking;
}

class ProcessingResult {
  ProcessingResult({
    required this.success,
    required this.index,
    required this.processingTime,
    this.data,
    this.error,
    this.retryAttempts = 0,
  });

  final bool success;
  final Object? data;
  final Object? error;
  final int index;
  final int processingTime;
  final int retryAttempts;
}

class ProcessingOptions {
  const ProcessingOptions({
    this.enableEnhancedErrors = false,
    this.throwOnFirstError = false,
    this.collectErrors = false,
    this.enableTiming = false,
    this.onProgress,
    this.onItemComplete,
  });

  final bool enableEnhancedErrors;
  final bool throwOnFirstError;
  final bool collectErrors;
  final bool enableTiming;
  final void Function(int completed, int total, [String? currentItem])?
      onProgress;
  final void Function(ProcessingResult result)? onItemComplete;
}

class ConvertProcessOptions {
  ConvertProcessOptions({
    bool? processAsync,
    int? processLimit,
    this.retryOptions,
    ProcessErrorOptions? errorOptions,
    ProcessRateLimitOptions? rateLimitOptions,
    ProcessMonitoringOptions? monitoringOptions,
  })  : processAsync = processAsync ?? processAsyncDefault,
        processLimit = processLimit ?? processLimitDefault,
        errorOptions = errorOptions ?? const ProcessErrorOptions(),
        rateLimitOptions = rateLimitOptions ?? const ProcessRateLimitOptions(),
        monitoringOptions =
            monitoringOptions ?? const ProcessMonitoringOptions();

  final bool processAsync;
  final int processLimit;
  final ProcessRetryOptions? retryOptions;
  final ProcessErrorOptions errorOptions;
  final ProcessRateLimitOptions rateLimitOptions;
  final ProcessMonitoringOptions monitoringOptions;

  bool isRetryEnabled() {
    final retry = retryOptions;
    return retry != null && retry.maxRetries != 0;
  }

  bool isEnhancedErrorsEnabled() {
    return errorOptions.enableEnhancedErrors;
  }

  bool isMonitoringEnabled() {
    return monitoringOptions.enableProgressTracking ||
        monitoringOptions.enableTiming ||
        monitoringOptions.enableMemoryTracking;
  }

  RateLimitConfig? getRateLimitConfig(String provider) {
    if (!rateLimitOptions.enabled) return null;
    final custom = rateLimitOptions.customConfig;
    if (custom != null) return custom;
    switch (provider.toLowerCase()) {
      case 'google':
        return ProviderRateLimits.google;
      case 'microsoft':
        return ProviderRateLimits.microsoft;
      case 'amazon':
        return ProviderRateLimits.amazon;
      default:
        return null;
    }
  }

  ProcessingOptions toProcessingOptions() {
    return ProcessingOptions(
      enableEnhancedErrors: isEnhancedErrorsEnabled(),
      throwOnFirstError: errorOptions.throwOnFirstError,
      collectErrors: errorOptions.collectErrors,
      enableTiming: monitoringOptions.enableTiming,
      onProgress: monitoringOptions.onProgress,
      onItemComplete: monitoringOptions.onItemComplete,
    );
  }
}
