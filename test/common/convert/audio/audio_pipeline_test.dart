import 'dart:typed_data';

import 'package:cloud_text_to_speech/src/common/convert/audio/audio_joiner.dart';
import 'package:cloud_text_to_speech/src/common/convert/process_options.dart';
import 'package:cloud_text_to_speech/src/common/convert/audio/audio_batch_handler.dart';
import 'package:cloud_text_to_speech/src/common/errors/tts_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AudioJoiner concatenates chunks in order', () {
    final joined = AudioJoiner.join(<Uint8List>[
      Uint8List.fromList(<int>[1, 2]),
      Uint8List.fromList(<int>[3]),
      Uint8List.fromList(<int>[4, 5]),
    ]);
    expect(joined, Uint8List.fromList(<int>[1, 2, 3, 4, 5]));
  });

  test('sync batch keeps result order and reports progress', () async {
    final seen = <int>[];
    final results = await AudioBatchHandler.handleSync<int>(
      <String>['a', 'b', 'c'],
      (batch) async => batch.codeUnitAt(0),
      ProcessingOptions(onProgress: (completed, total, [current]) {
        seen.add(completed);
        expect(total, 3);
      }),
    );
    expect(results, <int>[97, 98, 99]);
    expect(seen, <int>[1, 2, 3]);
  });

  test('async batch limits concurrency and stores by index', () async {
    var inFlight = 0;
    var maxInFlight = 0;
    final results = await AudioBatchHandler.handleAsync<int>(
      <String>['0', '1', '2', '3'],
      (batch) async {
        inFlight++;
        if (inFlight > maxInFlight) maxInFlight = inFlight;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        inFlight--;
        return int.parse(batch);
      },
      2,
      const ProcessingOptions(),
    );
    expect(results, <int>[0, 1, 2, 3]);
    expect(maxInFlight, lessThanOrEqualTo(2));
  });

  test('throwOnFirstError surfaces a TtsError', () async {
    expect(
      () => AudioBatchHandler.handleSync<int>(
        <String>['ok', 'bad'],
        (batch) async {
          if (batch == 'bad') throw StateError('nope');
          return 1;
        },
        const ProcessingOptions(
          throwOnFirstError: true,
          enableEnhancedErrors: true,
        ),
      ),
      throwsA(isA<TtsError>()),
    );
  });

  test('a failed chunk is not returned as partial audio', () async {
    final results = await AudioBatchHandler.handleSync<int>(
      <String>['ok', 'bad'],
      (batch) async {
        if (batch == 'bad') throw StateError('nope');
        return 7;
      },
      const ProcessingOptions(throwOnFirstError: false),
    );
    expect(results, <int?>[7, null]);
    expect(
      () => requireChunkResults<int>(results, 'google'),
      throwsA(isA<TtsError>()),
    );
  });
}
