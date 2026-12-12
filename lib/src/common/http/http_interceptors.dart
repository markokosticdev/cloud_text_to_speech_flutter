import 'package:http/http.dart' as http;

typedef RequestInterceptor = void Function(http.BaseRequest request);

class HttpInterceptors {
  HttpInterceptors._();

  static RequestInterceptor compose(List<RequestInterceptor> interceptors) {
    return (http.BaseRequest request) {
      for (final interceptor in interceptors) {
        interceptor(request);
      }
    };
  }
}
