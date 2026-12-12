import 'package:cloud_text_to_speech/src/common/http/base_client.dart';
import 'package:cloud_text_to_speech/src/common/http/http_rate_limiter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class _SequenceClient extends http.BaseClient {
  _SequenceClient(this.statusCodes);

  final List<int> statusCodes;
  int calls = 0;
  final List<http.BaseRequest> seenRequests = <http.BaseRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    seenRequests.add(request);
    final index = calls < statusCodes.length ? calls : statusCodes.length - 1;
    final statusCode = statusCodes[index];
    calls++;
    return http.StreamedResponse(Stream<List<int>>.value(<int>[]), statusCode);
  }
}

class _ProbeClient extends BaseClient {
  _ProbeClient({
    required http.Client client,
    HttpRateLimiter? rateLimiter,
    List<void Function(http.BaseRequest request)>? interceptors,
    int retries = 3,
  }) : super(
          client: client,
          rateLimiter: rateLimiter,
          interceptors: interceptors,
          retryDelay: Duration.zero,
          retries: retries,
        );

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return sendWithReliability(request);
  }
}

void main() {
  group('BaseClient reliability integration', () {
    test('applies interceptors before sending', () async {
      final inner = _SequenceClient(<int>[200]);
      final probe = _ProbeClient(
        client: inner,
        interceptors: <void Function(http.BaseRequest)>[
          (request) => request.headers['x-test'] = 'ok',
        ],
      );

      final request = http.Request('GET', Uri.parse('https://example.com'));
      await probe.send(request);

      expect(inner.calls, 1);
      expect(inner.seenRequests.single.headers['x-test'], 'ok');
    });

    test('retries on retryable status codes', () async {
      final inner = _SequenceClient(<int>[500, 503, 200]);
      final probe = _ProbeClient(client: inner, retries: 4);

      final response = await probe.send(
        http.Request('GET', Uri.parse('https://example.com')),
      );

      expect(response.statusCode, 200);
      expect(inner.calls, 3);
    });

    test('does not retry non-retryable status code', () async {
      final inner = _SequenceClient(<int>[400, 200]);
      final probe = _ProbeClient(client: inner, retries: 4);

      final response = await probe.send(
        http.Request('GET', Uri.parse('https://example.com')),
      );

      expect(response.statusCode, 400);
      expect(inner.calls, 1);
    });

    test('rate limiter delays successive requests', () async {
      final inner = _SequenceClient(<int>[200, 200]);
      final limiter =
          HttpRateLimiter(minInterval: const Duration(milliseconds: 25));
      final probe = _ProbeClient(client: inner, rateLimiter: limiter);

      await probe.send(http.Request('GET', Uri.parse('https://example.com/1')));
      final watch = Stopwatch()..start();
      await probe.send(http.Request('GET', Uri.parse('https://example.com/2')));
      watch.stop();

      expect(inner.calls, 2);
      expect(watch.elapsedMilliseconds >= 20, true);
    });
  });
}
