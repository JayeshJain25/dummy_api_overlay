import 'dart:convert';

import 'package:dio/dio.dart';

import '../store/mock_rule_store.dart';

/// A [Interceptor] for Dio that intercepts requests matching any enabled
/// [MockRule] and resolves with the configured dummy response.
///
/// Usage:
/// ```dart
/// final dio = Dio();
/// dio.interceptors.add(DummyDioInterceptor());
/// ```
class DummyDioInterceptor extends Interceptor {
  final MockRuleStore _store = MockRuleStore.instance;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final url = options.uri.toString();
    final method = options.method;

    final rule = _store.findMatch(url, method);

    if (rule != null) {
      dynamic decoded;
      try {
        decoded = jsonDecode(rule.responseBody);
      } catch (_) {
        decoded = rule.responseBody;
      }

      handler.resolve(
        Response(
          requestOptions: options,
          statusCode: rule.statusCode,
          data: decoded,
          headers: Headers.fromMap({
            'content-type': ['application/json; charset=utf-8'],
          }),
        ),
        true,
      );
      return;
    }

    handler.next(options);
  }
}
