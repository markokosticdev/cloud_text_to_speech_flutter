import 'dart:convert';

import 'package:http/http.dart' as http;

class ScriptedClient extends http.BaseClient {
  ScriptedClient(this._handler);

  final Future<http.StreamedResponse> Function(
    http.BaseRequest request,
    int call,
  ) _handler;

  final List<String> bodies = <String>[];
  final List<Map<String, String>> headers = <Map<String, String>>[];
  int calls = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    calls++;
    headers.add(Map<String, String>.from(request.headers));
    final bytes = await request.finalize().toBytes();
    bodies.add(utf8.decode(bytes));
    return _handler(request, calls);
  }
}

http.StreamedResponse bytesResponse(List<int> bytes, {int statusCode = 200}) {
  return http.StreamedResponse(
    Stream<List<int>>.value(bytes),
    statusCode,
  );
}

http.StreamedResponse googleAudio(List<int> bytes) {
  final payload = jsonEncode(<String, String>{
    'audioContent': base64Encode(bytes),
  });
  return http.StreamedResponse(
    Stream<List<int>>.value(utf8.encode(payload)),
    200,
    headers: <String, String>{'content-type': 'application/json'},
  );
}

String repeatedSentence(int count) => 'Alpha sentence. ' * count;
