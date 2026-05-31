import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../store/mock_rule_store.dart';
import 'screens/mock_rules_screen.dart';
import 'theme.dart';

/// Wraps your app's widget tree and injects a draggable overlay button
/// that opens the mock rules manager screen.
///
/// ## Usage — inside MaterialApp.builder (recommended)
/// ```dart
/// MaterialApp(
///   builder: (context, child) => DummyApiOverlay(child: child!),
///   home: HomeScreen(),
/// )
/// ```
///
/// ## Usage — wrapping MaterialApp (alternative)
/// Pass your own [navigatorKey] so the overlay can push routes:
/// ```dart
/// final _navKey = GlobalKey<NavigatorState>();
///
/// DummyApiOverlay(
///   navigatorKey: _navKey,
///   child: MaterialApp(navigatorKey: _navKey, home: HomeScreen()),
/// )
/// ```
class DummyApiOverlay extends StatefulWidget {
  const DummyApiOverlay({
    super.key,
    required this.child,
    this.enabled = kDebugMode,
    this.buttonInitialOffset,
    this.navigatorKey,
  });

  final Widget child;
  final bool enabled;
  final Offset? buttonInitialOffset;
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  State<DummyApiOverlay> createState() => _DummyApiOverlayState();
}

class _DummyApiOverlayState extends State<DummyApiOverlay>
    with SingleTickerProviderStateMixin {
  Offset? _offset;
  bool _dragging = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    MockRuleStore.instance.init();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _openScreen(BuildContext buttonContext) {
    final nav = widget.navigatorKey?.currentState ??
        Navigator.maybeOf(buttonContext, rootNavigator: true);
    nav?.push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const MockRulesScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (layoutContext, constraints) {
          _offset ??= widget.buttonInitialOffset ??
              Offset(constraints.maxWidth - 72, constraints.maxHeight - 140);

          final dx = _offset!.dx.clamp(0.0, constraints.maxWidth - 56);
          final dy = _offset!.dy.clamp(0.0, constraints.maxHeight - 56);

          return Stack(
            children: [
              widget.child,
              Positioned(
                left: dx,
                top: dy,
                child: Builder(
                  builder: (buttonContext) {
                    return GestureDetector(
                      onPanStart: (_) => setState(() => _dragging = true),
                      onPanUpdate: (details) {
                        setState(() {
                          _offset = Offset(
                            (_offset!.dx + details.delta.dx)
                                .clamp(0.0, constraints.maxWidth - 56),
                            (_offset!.dy + details.delta.dy)
                                .clamp(0.0, constraints.maxHeight - 56),
                          );
                        });
                      },
                      onPanEnd: (_) => setState(() => _dragging = false),
                      onTap: () => _openScreen(buttonContext),
                      child: _OverlayButton(
                        dragging: _dragging,
                        pulseAnimation: _pulseAnimation,
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OverlayButton extends StatelessWidget {
  const _OverlayButton({
    required this.dragging,
    required this.pulseAnimation,
  });

  final bool dragging;
  final Animation<double> pulseAnimation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: MockRuleStore.instance,
      builder: (context, _) {
        final store = MockRuleStore.instance;
        final activeCount = store.rules.where((r) => r.enabled).length;
        final isOn = store.overlayEnabled && activeCount > 0;

        return ScaleTransition(
          scale: isOn ? pulseAnimation : const AlwaysStoppedAnimation(1.0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isOn ? DummyApiTheme.primary : Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isOn ? DummyApiTheme.primary : Colors.black)
                      .withAlpha(dragging ? 76 : 38),
                  blurRadius: dragging ? 20 : 12,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: isOn ? Colors.transparent : DummyApiTheme.divider,
                width: 1.5,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.api_rounded,
                  color: isOn ? Colors.white : DummyApiTheme.primary,
                  size: 24,
                ),
                if (activeCount > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: isOn ? Colors.white : DummyApiTheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          activeCount > 9 ? '9+' : '$activeCount',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: isOn ? DummyApiTheme.primary : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
