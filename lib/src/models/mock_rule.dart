import 'dart:convert';

enum HttpMethod { get, post, put, patch, delete, any }

extension HttpMethodX on HttpMethod {
  String get label => name.toUpperCase();

  static HttpMethod fromString(String value) {
    return HttpMethod.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => HttpMethod.any,
    );
  }
}

class MockRule {
  final String id;
  final String urlPattern;
  final HttpMethod method;
  final int statusCode;
  final String responseBody;
  final bool enabled;
  final DateTime createdAt;

  const MockRule({
    required this.id,
    required this.urlPattern,
    required this.method,
    required this.statusCode,
    required this.responseBody,
    required this.enabled,
    required this.createdAt,
  });

  MockRule copyWith({
    String? id,
    String? urlPattern,
    HttpMethod? method,
    int? statusCode,
    String? responseBody,
    bool? enabled,
    DateTime? createdAt,
  }) {
    return MockRule(
      id: id ?? this.id,
      urlPattern: urlPattern ?? this.urlPattern,
      method: method ?? this.method,
      statusCode: statusCode ?? this.statusCode,
      responseBody: responseBody ?? this.responseBody,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'urlPattern': urlPattern,
        'method': method.name,
        'statusCode': statusCode,
        'responseBody': responseBody,
        'enabled': enabled,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MockRule.fromJson(Map<String, dynamic> json) => MockRule(
        id: json['id'] as String,
        urlPattern: json['urlPattern'] as String,
        method: HttpMethodX.fromString(json['method'] as String),
        statusCode: json['statusCode'] as int,
        responseBody: json['responseBody'] as String,
        enabled: json['enabled'] as bool,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  /// Returns true if [url] and [requestMethod] match this rule.
  /// Uses regex matching with fallback to exact/prefix match.
  bool matches(String url, String requestMethod) {
    if (method != HttpMethod.any) {
      if (method.name.toLowerCase() != requestMethod.toLowerCase()) {
        return false;
      }
    }
    return _urlMatches(url);
  }

  bool _urlMatches(String url) {
    // 1. Try regex
    try {
      final pattern = urlPattern.trim();
      if (pattern.isEmpty) return false;

      // If pattern looks like a plain URL (no regex meta chars), do contains/exact/prefix
      final hasRegexChars = RegExp(r'[.*+?^${}()|[\]\\]').hasMatch(pattern);
      if (!hasRegexChars) {
        return url == pattern || url.startsWith(pattern) || url.contains(pattern);
      }

      final regex = RegExp(pattern, caseSensitive: false);
      return regex.hasMatch(url);
    } catch (_) {
      // Fallback: exact match
      return url == urlPattern.trim();
    }
  }

  static String prettyJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      const encoder = JsonEncoder.withIndent('  ');
      return encoder.convert(decoded);
    } catch (_) {
      return raw;
    }
  }
}
