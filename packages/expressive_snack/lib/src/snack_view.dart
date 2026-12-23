import 'dart:async';
import 'dart:math' as math;

import 'package:expressive_shapes/expressive_shapes.dart';
import 'package:expressive_snack/src/snack.dart';
import 'package:expressive_snack/src/snack_overlay.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart'
    hide CornerRounding, MaterialShapeBorder, MaterialShapes, RoundedPolygon;

/// One pill: entry and exit springs, its place in the card stack, drag and
/// tap to dismiss, and the duplicate message shake.
class SnackView extends StatefulWidget {
  const new({super.key, required this.snack, required this.depth});

  final Snack snack;

  /// Steps behind the front pill: raised and shrunk this many notches.
  final int depth;

  @override
  State<SnackView> createState() => SnackViewState();
}

class SnackViewState extends State<SnackView> with TickerProviderStateMixin {
  // Distance the pill travels from its offscreen resting point, in px.
  static const double _travel = 160;
  // Past this offset, or any real downward fling, a released drag closes
  // the pill. Kept forgiving on purpose: a short quick swipe is enough.
  static const double _dismissOffset = 24;
  static const double _dismissVelocity = 300;
  // How far each depth step peeks above the pill in front, and how much
  // smaller it renders. The usual card stack recipe.
  static const double _peek = 12;
  static const double _shrink = 0.05;
  // How much of the theme's shadow color each depth step lays over a pill.
  // The pills share one surface color, so without this the stacked ones
  // melt into each other.
  static const double _shade = 0.15;
  // Sideways impulse for the duplicate message shake, in px/s. Swings the
  // pill about 15px on the first swing.
  static const double _shakeVelocity = 600;

  // Card-stack depth; springs toward [widget.depth] as pills enter or leave.
  late final AnimationController _depth = AnimationController.unbounded(
    vsync: this,
    value: widget.depth.toDouble(),
  );

  // Entry and exit progress: 1 offscreen, 0 at rest.
  late final AnimationController _entry = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );

  // Finger-driven vertical offset; springs back to 0 on a released drag
  // that didn't pass the dismiss threshold.
  late final AnimationController _drag = AnimationController.unbounded(
    vsync: this,
  )..value = 0;

  // Horizontal shake offset; rests at 0 and only moves when [shake] kicks
  // it with an impulse.
  late final AnimationController _shake = AnimationController.unbounded(
    vsync: this,
  )..value = 0;

  bool _removing = false;
  Timer? _timer;

  /// Whether the exit animation is already running.
  bool get isDismissing => _removing;

  @override
  void initState() {
    super.initState();
    _entry.animateWith(
      SpringSimulation(
        Springs.expressiveFastSpatial,
        1,
        0,
        0,
        snapToEnd: true,
      ),
    );
    _timer = Timer(widget.snack.duration, dismiss);
  }

  @override
  void didUpdateWidget(SnackView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.depth != oldWidget.depth) {
      final double velocity = _depth.velocity;
      _depth.animateWith(
        SpringSimulation(
          Springs.expressiveFastSpatial,
          _depth.value,
          widget.depth.toDouble(),
          velocity,
          snapToEnd: true,
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _depth.dispose();
    _entry.dispose();
    _drag.dispose();
    _shake.dispose();
    super.dispose();
  }

  void dismiss() {
    if (_removing) return;
    _removing = true;
    _timer?.cancel();
    _drag.stop();
    final double velocity = _entry.velocity;
    unawaited(
      _entry
          .animateWith(
            SpringSimulation(
              Springs.standardFastSpatial,
              _entry.value,
              1,
              velocity,
              snapToEnd: true,
            ),
          )
          .whenComplete(() => SnackOverlay.remove(widget.snack)),
    );
    SnackOverlay.refresh();
  }

  /// The duplicate message cue: a sideways velocity impulse into a spring
  /// resting at 0, so the pill wobbles and settles on real physics instead
  /// of a keyframed shake. Also restarts the countdown, since the message
  /// just proved it is still relevant.
  void shake() {
    if (_removing) return;
    _timer?.cancel();
    _timer = Timer(widget.snack.duration, dismiss);
    _shake.animateWith(
      SpringSimulation(
        Springs.expressiveFastSpatial,
        0,
        0,
        _shakeVelocity,
      ),
    );
  }

  void _onAction() {
    if (_removing) return;
    widget.snack.action?.call();
    dismiss();
  }

  void _onDragStart(DragStartDetails details) {
    // Holding the pill pauses the auto-dismiss countdown.
    _timer?.cancel();
    _drag.stop();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _drag.value = (_drag.value + details.delta.dy).clamp(0.0, _travel * 2);
  }

  void _onDragEnd(DragEndDetails details) {
    final double velocity = details.velocity.pixelsPerSecond.dy;
    if (_drag.value > _dismissOffset || velocity > _dismissVelocity) {
      dismiss();
      return;
    }
    _settleBack(velocity);
  }

  void _settleBack(double velocity) {
    if (_removing) return;
    _drag.animateWith(
      SpringSimulation(
        Springs.standardFastSpatial,
        _drag.value,
        0,
        velocity,
      ),
    );
    _timer = Timer(widget.snack.duration, dismiss);
  }

  @override
  Widget build(BuildContext context) {
    final Color shadow = Theme.of(context).colorScheme.shadow;

    // [_depth] chases the dealt depth (moving back or forward in the stack).
    // [_entry] drives entry and exit. Fast springs match the spec's mapping of
    // the fast speed class to small components (sheets keep default).
    return AnimatedBuilder(
      animation: Listenable.merge([_depth, _entry, _drag, _shake]),
      builder: (context, child) {
        final double depth = _depth.value;
        final double t = _entry.value;
        return Transform.translate(
          offset: Offset(
            _shake.value,
            t * _travel + _drag.value - depth * _peek,
          ),
          child: Transform.scale(
            scale: (1 - depth * _shrink).clamp(0.0, 1.0),
            alignment: Alignment.bottomCenter,
            // The fade hides a leaving pill crossing the ones behind it.
            // Clamped so it does not wiggle with the spring's overshoot.
            child: Opacity(
              opacity: _removing ? 1 - t.clamp(0.0, 1.0) : 1,
              // The shade rides the depth spring: a pill darkens as it
              // recedes and clears as it comes forward.
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  color: shadow.withValues(
                    alpha: (depth * _shade).clamp(0.0, 0.5),
                  ),
                ),
                child: child,
              ),
            ),
          ),
        );
      },
      child: GestureDetector(
        onVerticalDragStart: _onDragStart,
        onVerticalDragUpdate: _onDragUpdate,
        onVerticalDragEnd: _onDragEnd,
        onVerticalDragCancel: () => _settleBack(0),
        child: _Pill(
          snack: widget.snack,
          onTap: dismiss,
          onAction: _onAction,
        ),
      ),
    );
  }
}

/// The pill itself: an inverse surface stadium with an optional arch
/// shaped icon chip, the message text, and an optional action button.
class _Pill extends StatelessWidget {
  const new({
    required this.snack,
    required this.onTap,
    required this.onAction,
  });

  final Snack snack;
  final VoidCallback onTap;
  final VoidCallback onAction;

  /// [MaterialShapes.arch] turned so its dome points to the text start
  /// side, matching the stadium curve of the pill's end. One per text
  /// direction: the chip sits on the left in LTR and on the right in RTL.
  static final RoundedPolygon _archLtr = _arch(-math.pi / 2);
  static final RoundedPolygon _archRtl = _arch(math.pi / 2);

  static RoundedPolygon _arch(double rotation) {
    return MaterialShapes.arch
        .transformed(
          (Matrix4.identity()..rotateZ(rotation)).asPointTransformer(),
        )
        .normalized();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = ColorScheme.of(context);
    final TextTheme tt = TextTheme.of(context);
    final IconData? icon = snack.icon;
    final bool hasAction =
        snack.actionLabel.isNotEmpty && snack.action != null;
    final bool ltr = Directionality.of(context) == TextDirection.ltr;

    return Material(
      color: cs.inverseSurface,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      elevation: 6,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          // All combinations land on the spec's 48dp single line container
          // height: 8dp around the 32dp chip or action button, or 14dp around
          // the 20dp body medium line when neither is present.
          padding: EdgeInsetsDirectional.fromSTEB(
            icon != null ? 8 : 20,
            (icon != null || hasAction) ? 8 : 14,
            hasAction ? 8 : 20,
            (icon != null || hasAction) ? 8 : 14,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Container(
                  width: 32,
                  height: 32,
                  decoration: ShapeDecoration(
                    color: cs.inversePrimary,
                    shape: MaterialShapeBorder(
                      shape: ltr ? _archLtr : _archRtl,
                    ),
                  ),
                  child: Icon(icon, size: 18, color: cs.inverseSurface),
                ),
                const SizedBox(width: 12),
              ],
              Flexible(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    snack.message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodyMedium?.copyWith(
                      color: cs.onInverseSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              if (hasAction) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: onAction,
                  style: TextButton.styleFrom(
                    foregroundColor: cs.inversePrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(snack.actionLabel),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
