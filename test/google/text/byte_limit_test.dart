import 'dart:convert';

import 'package:cloud_text_to_speech/src/google/text/text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Google text chunks stay within 5000 UTF-8 bytes', () {
    final chunks = TextGoogle(
      text: 'あ' * 2000,
      rate: 'default',
      pitch: 'default',
    ).processedTextChunks();

    expect(chunks.length, greaterThan(1));
    for (final chunk in chunks) {
      expect(utf8.encode(chunk).length, lessThanOrEqualTo(5000));
    }
  });
}
