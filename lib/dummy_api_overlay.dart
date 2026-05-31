/// A Flutter package that provides a developer overlay to mock REST API
/// responses during development — without touching your real networking code.
///
/// ## Quick start
///
/// 1. Wrap your app:
/// ```dart
/// void main() {
///   runApp(DummyApiOverlay(child: MyApp()));
/// }
/// ```
///
/// 2. Use [DummyHttpClient] instead of `http.Client`:
/// ```dart
/// final client = DummyHttpClient();
/// final res = await client.get(Uri.parse('https://api.example.com/users'));
/// ```
///
/// 3. Or add [DummyDioInterceptor] to your Dio instance:
/// ```dart
/// dio.interceptors.add(DummyDioInterceptor());
/// ```
///
/// 4. Tap the floating API button in your app to manage mock rules.
library dummy_api_overlay;

export 'src/clients/dummy_dio_interceptor.dart';
export 'src/clients/dummy_http_client.dart';
export 'src/models/mock_rule.dart';
export 'src/store/mock_rule_store.dart';
export 'src/ui/dummy_api_overlay.dart';
