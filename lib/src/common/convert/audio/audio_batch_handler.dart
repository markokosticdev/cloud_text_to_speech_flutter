import 'package:cloud_text_to_speech/src/common/convert/process_options.dart';
import 'package:cloud_text_to_speech/src/common/errors/tts_error.dart';
import 'package:cloud_text_to_speech/src/common/utils/log.dart';

class _Completed {
  int value = 0;
}

class AudioBatchHandler {
  AudioBatchHandler._();

  static Future<List<T?>> handleAsync<T>(
    List<String> batches,
    Future<T> Function(String batch) processBatch,
    int processLimit,
    ProcessingOptions options,
  ) async {
    final results = List<T?>.filled(batches.length, null);
    final errors = <TtsError>[];
    final completed = _Completed();
    final limit = processLimit < 1 ? 1 : processLimit;
    var nextIndex = 0;

    Future<void> worker() async {
      while (true) {
        final index = nextIndex;
        if (index >= batches.length) return;
        nextIndex++;
        await _runOne<T>(
          index: index,
          batch: batches[index],
          total: batches.length,
          processBatch: processBatch,
          options: options,
          results: results,
          errors: errors,
          completed: completed,
        );
      }
    }

    final workerCount = batches.length < limit ? batches.length : limit;
    if (workerCount == 0) return results;
    await Future.wait(List<Future<void>>.generate(workerCount, (_) => worker()));
    _reportCollectedErrors(errors, options);
    return results;
  }

  static Future<List<T?>> handleSync<T>(
    List<String> batches,
    Future<T> Function(String batch) processBatch,
    ProcessingOptions options,
  ) async {
    final results = List<T?>.filled(batches.length, null);
    final errors = <TtsError>[];
    final completed = _Completed();

    for (var index = 0; index < batches.length; index++) {
      await _runOne<T>(
        index: index,
        batch: batches[index],
        total: batches.length,
        processBatch: processBatch,
        options: options,
        results: results,
        errors: errors,
        completed: completed,
      );
    }

    _reportCollectedErrors(errors, options);
    return results;
  }

  static Future<void> _runOne<T>({
    required int index,
    required String batch,
    required int total,
    required Future<T> Function(String batch) processBatch,
    required ProcessingOptions options,
    required List<T?> results,
    required List<TtsError> errors,
    required _Completed completed,
  }) async {
    final started = DateTime.now();
    try {
      final result = await processBatch(batch);
      results[index] = result;
      final processingTime = options.enableTiming
          ? DateTime.now().difference(started).inMilliseconds
          : 0;
      options.onItemComplete?.call(ProcessingResult(
        success: true,
        data: result,
        index: index,
        processingTime: processingTime,
      ));
      completed.value++;
      options.onProgress?.call(completed.value, total, batch);
    } on Object catch (error, stackTrace) {
      final processingTime = options.enableTiming
          ? DateTime.now().difference(started).inMilliseconds
          : 0;
      final ttsError = _asTtsError(error, index, options);
      options.onItemComplete?.call(ProcessingResult(
        success: false,
        error: ttsError,
        index: index,
        processingTime: processingTime,
      ));
      if (options.collectErrors) {
        errors.add(ttsError);
      }
      completed.value++;
      options.onProgress?.call(completed.value, total, batch);
      if (options.throwOnFirstError) {
        Error.throwWithStackTrace(ttsError, stackTrace);
      }
    }
  }

  static TtsError _asTtsError(
    Object error,
    int index,
    ProcessingOptions options,
  ) {
    if (options.enableEnhancedErrors && error is TtsError) {
      return error;
    }
    return TtsError(
      'Error processing batch at index $index: $error',
      TtsErrorCode.unknownError,
    );
  }

  static void _reportCollectedErrors(
    List<TtsError> errors,
    ProcessingOptions options,
  ) {
    if (errors.isEmpty || options.throwOnFirstError) return;
    Log.d(
      'Processing completed with ${errors.length} errors: '
      '${errors.map((error) => error.message).join('; ')}',
      'AUDIO_BATCH',
    );
  }
}

List<T> requireChunkResults<T>(List<T?> results, String provider) {
  if (results.isEmpty || results.any((item) => item == null)) {
    throw TtsError(
      'One or more audio chunks failed to synthesize.',
      TtsErrorCode.unknownError,
      provider: provider,
    );
  }
  return results.cast<T>();
}
