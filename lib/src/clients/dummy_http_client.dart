import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../store/mock_rule_store.dart';

/// A drop-in replacement for [http.Client] that intercepts requests
/// matching any enabled [MockRule] and returns the configured dummy response.
///
/// Usage:
/// ```dart
/// final client = DummyHttpClient();
/// // use client exactly like http.Client
/// final response = await client.get(Uri.parse('https://api.example.com/users'));
/// ```
class DummyHttpClient extends http.BaseClient {
  DummyHttpClient({http.Client? inner}) : _inner = inner ?? http.Client();

  final http.Client _inner;
  final MockRuleStore _store = MockRuleStore.instance;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final url = request.url.toString();
    final method = request.method;

    final rule = _store.findMatch(url, method);

    if (rule != null) {
      final bodyBytes = utf8.encode(rule.responseBody);
      return http.StreamedResponse(
        Stream.value(bodyBytes),
        rule.statusCode,
        headers: {'content-type': 'application/json; charset=utf-8'},
        request: request,
      );
    }

    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
    super.close();
  }
}
