import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/mock_rule.dart';

const _kRulesKey = 'dummy_api_overlay_rules';
const _kEnabledKey = 'dummy_api_overlay_enabled';

class MockRuleStore extends ChangeNotifier {
  MockRuleStore._();

  static final MockRuleStore instance = MockRuleStore._();

  final List<MockRule> _rules = [];
  bool _overlayEnabled = true;
  bool _initialized = false;

  List<MockRule> get rules => List.unmodifiable(_rules);
  bool get overlayEnabled => _overlayEnabled;
  bool get initialized => _initialized;

  Future<void> init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();

    _overlayEnabled = prefs.getBool(_kEnabledKey) ?? true;

    final rawList = prefs.getStringList(_kRulesKey) ?? [];
    _rules.clear();
    for (final raw in rawList) {
      try {
        _rules.add(MockRule.fromJson(jsonDecode(raw) as Map<String, dynamic>));
      } catch (_) {
        // skip corrupted entries
      }
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> addRule(MockRule rule) async {
    _rules.add(rule);
    await _persist();
    notifyListeners();
  }

  Future<void> updateRule(MockRule updated) async {
    final idx = _rules.indexWhere((r) => r.id == updated.id);
    if (idx == -1) return;
    _rules[idx] = updated;
    await _persist();
    notifyListeners();
  }

  Future<void> deleteRule(String id) async {
    _rules.removeWhere((r) => r.id == id);
    await _persist();
    notifyListeners();
  }

  Future<void> toggleRule(String id) async {
    final idx = _rules.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    _rules[idx] = _rules[idx].copyWith(enabled: !_rules[idx].enabled);
    await _persist();
    notifyListeners();
  }

  Future<void> setOverlayEnabled(bool value) async {
    _overlayEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEnabledKey, value);
    notifyListeners();
  }

  /// Returns the first matching enabled rule for [url] + [method], or null.
  MockRule? findMatch(String url, String method) {
    if (!_overlayEnabled) return null;
    for (final rule in _rules) {
      if (rule.enabled && rule.matches(url, method)) return rule;
    }
    return null;
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _rules.map((r) => jsonEncode(r.toJson())).toList();
    await prefs.setStringList(_kRulesKey, encoded);
  }

  String exportJson() {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(_rules.map((r) => r.toJson()).toList());
  }

  Future<int> importJson(String raw) async {
    final list = jsonDecode(raw) as List<dynamic>;
    int count = 0;
    for (final item in list) {
      try {
        final rule = MockRule.fromJson(item as Map<String, dynamic>);
        final exists = _rules.any((r) => r.id == rule.id);
        if (!exists) {
          _rules.add(rule);
          count++;
        }
      } catch (_) {
        // skip bad entries
      }
    }
    if (count > 0) {
      await _persist();
      notifyListeners();
    }
    return count;
  }

  static String generateId() => const Uuid().v4();
}
