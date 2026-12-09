import 'package:fresh_list/gen/assets.gen.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

/// Expressive pill-shaped red swipe background with an animated trash icon,
/// used behind [Dismissible] tiles.
class SwipeToDeleteBackground extends StatelessWidget {
  const new({
    required this.isThresholdReached,
    required this.dragProgress,
    this.backgroundColor,
    super.key,
  });

  final bool isThresholdReached;
  final double dragProgress;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final cs = ColorScheme.of(context);

    return Container(
      alignment: .centerRight,
      color: backgroundColor ?? Colors.transparent,
      child: FractionallySizedBox(
        widthFactor: dragProgress.clamp(0.0, 1.0),
        heightFactor: 1,
        alignment: .centerRight,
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
    );
  }
}

class _DeleteIcon extends StatefulWidget {
  const new({required this.isThresholdReached});

  final bool isThresholdReached;

  @override
  State<_DeleteIcon> createState() => _DeleteIconState();
}

class _DeleteIconState extends State<_DeleteIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void didUpdateWidget(covariant _DeleteIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isThresholdReached) controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = ColorScheme.of(context);

    return AppAssets.lottieTrash.lottie(
      height: 28,
      controller: controller,
      delegates: LottieDelegates(
        values: [
          ValueDelegate.color(['**'], value: cs.onError),
        ],
      ),
    );
  }
}
