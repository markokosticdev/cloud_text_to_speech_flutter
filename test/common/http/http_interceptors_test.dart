import 'package:cloud_text_to_speech/src/common/http/http_interceptors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  group('HttpInterceptors', () {
    test('composes and applies interceptors in order', () {
      final request = http.Request('GET', Uri.parse('https://example.com'));

      final interceptor = HttpInterceptors.compose([
        (req) => req.headers['x-one'] = '1',
        (req) => req.headers['x-two'] = '${req.headers['x-one']!}2',
      ]);

      interceptor(request);

      expect(request.headers['x-one'], '1');
      expect(request.headers['x-two'], '12');
    });
  });
}
