import 'package:flutter/material.dart';
import '../../models/mock_rule.dart';
import '../theme.dart';

class MethodBadge extends StatelessWidget {
  const MethodBadge({super.key, required this.method});

  final HttpMethod method;

  @override
  Widget build(BuildContext context) {
    final color = DummyApiTheme.methodColor(method.label);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(DummyApiTheme.radiusSm),
        border: Border.all(color: color.withAlpha(77), width: 1),
      ),
      child: Text(
        method.label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
