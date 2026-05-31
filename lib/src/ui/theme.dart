import 'package:flutter/material.dart';

class DummyApiTheme {
  DummyApiTheme._();

  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFFEEEDFF);
  static const Color surface = Color(0xFFF8F8FC);
  static const Color card = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B6B80);
  static const Color divider = Color(0xFFEAEAF0);
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color chipBg = Color(0xFFF1F0FF);

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;

  static Color methodColor(String method) {
    switch (method.toUpperCase()) {
      case 'GET':
        return const Color(0xFF22C55E);
      case 'POST':
        return const Color(0xFF3B82F6);
      case 'PUT':
        return const Color(0xFFF59E0B);
      case 'PATCH':
        return const Color(0xFF8B5CF6);
      case 'DELETE':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6B6B80);
    }
  }

  static Color statusColor(int code) {
    if (code >= 200 && code < 300) return success;
    if (code >= 300 && code < 400) return warning;
    return error;
  }
}
