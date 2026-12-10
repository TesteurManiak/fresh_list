import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:fresh_list/gen/assets.gen.dart';
import 'package:fresh_list/src/core/mixins/hook.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

/// Wraps [child] in an end-to-start [Dismissible] with haptic threshold
/// feedback and an expressive pill-shaped red swipe background.
class SwipeToDelete extends StatefulWidget {
  const new({
    required this.dismissKey,
    required this.onDismissed,
    required this.child,
    this.enabled = true,
    this.dismissThreshold = 0.4,
    this.backgroundColor,
    super.key,
  });

  final Key dismissKey;
  final VoidCallback onDismissed;
  final Widget child;
  final bool enabled;
  final double dismissThreshold;
  final Color? backgroundColor;

  @override
  State<SwipeToDelete> createState() => _SwipeToDeleteState();
}

class _SwipeToDeleteState extends State<SwipeToDelete> with HookMixin {
  late final _dragProgress = useValue<double>(0);
  late final _isThresholdReached = useValue(false);

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    return Dismissible(
      key: widget.dismissKey,
      direction: .endToStart,
      dismissThresholds: {.endToStart: widget.dismissThreshold},
      onUpdate: (details) {
        _dragProgress.value = details.progress;

        final thresholdReached = details.progress >= widget.dismissThreshold;
        if (thresholdReached != _isThresholdReached.value) {
          _isThresholdReached.value = thresholdReached;
          if (thresholdReached) {
            HapticFeedback.lightImpact();
          }
        }
      },
      onDismissed: (_) => widget.onDismissed(),
      background: _SwipeToDeleteBackground(
        isThresholdReached: _isThresholdReached,
        dragProgress: _dragProgress,
        backgroundColor: widget.backgroundColor,
      ),
      child: widget.child,
    );
  }
}

class _SwipeToDeleteBackground extends StatelessWidget {
  const new({
    required this.isThresholdReached,
    required this.dragProgress,
    this.backgroundColor,
  });

  final ValueListenable<bool> isThresholdReached;
  final ValueListenable<double> dragProgress;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final cs = ColorScheme.of(context);

    return ColoredBox(
      color: backgroundColor ?? Colors.transparent,
      child: Align(
        alignment: .centerRight,
        child: ValueListenableBuilder<double>(
          valueListenable: dragProgress,
          builder: (_, progress, child) {
            return FractionallySizedBox(
              widthFactor: progress.clamp(0.0, 1.0),
              heightFactor: 1,
              alignment: .centerRight,
              child: child,
            );
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: cs.error,
                shape: const StadiumBorder(),
              ),
              child: Center(
                child: _DeleteIcon(isThresholdReached: isThresholdReached),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeleteIcon extends StatefulWidget {
  const new({required this.isThresholdReached});

  final ValueListenable<bool> isThresholdReached;

  @override
  State<_DeleteIcon> createState() => _DeleteIconState();
}

class _DeleteIconState extends State<_DeleteIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  Color? _lastColor;
  LottieDelegates? _delegates;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    widget.isThresholdReached.addListener(_onThresholdChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onError = ColorScheme.of(context).onError;
    if (_lastColor != onError) {
      _lastColor = onError;
      _delegates = LottieDelegates(
        values: [
          ValueDelegate.color(['**'], value: onError),
        ],
      );
    }
  }

  @override
  void didUpdateWidget(covariant _DeleteIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isThresholdReached != widget.isThresholdReached) {
      oldWidget.isThresholdReached.removeListener(_onThresholdChanged);
      widget.isThresholdReached.addListener(_onThresholdChanged);
    }
  }

  void _onThresholdChanged() {
    if (widget.isThresholdReached.value) {
      controller.forward();
    }
  }

  @override
  void dispose() {
    widget.isThresholdReached.removeListener(_onThresholdChanged);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppAssets.lottieTrash.lottie(
      height: 28,
      controller: controller,
      delegates: _delegates,
    );
  }
}
