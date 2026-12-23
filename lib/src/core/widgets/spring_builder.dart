import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

class SpringBuilder extends StatefulWidget {
  const new({
    required this.spring,
    required this.value,
    required this.builder,
    this.from,
    this.child,
    super.key,
  });

  final SpringDescription spring;
  final double value;
  final double? from;
  final ValueWidgetBuilder<double> builder;
  final Widget? child;

  @override
  State<SpringBuilder> createState() => _SpringBuilderState();
}

class _SpringBuilderState extends State<SpringBuilder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  var _disableAnimations = false;
  var _needsInitialAnimation = false;

  @override
  void initState() {
    super.initState();
    final initialValue = widget.from ?? widget.value;
    _controller = AnimationController.unbounded(
      vsync: this,
      value: initialValue,
    );
    _needsInitialAnimation =
        widget.from != null && initialValue != widget.value;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_disableAnimations) {
      _needsInitialAnimation = false;
      if (_controller.isAnimating || _controller.value != widget.value) {
        _controller.value = widget.value;
      }
    } else if (_needsInitialAnimation) {
      _needsInitialAnimation = false;
      _animateTo(widget.value);
    }
  }

  @override
  void didUpdateWidget(SpringBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      if (_disableAnimations) {
        _controller.value = widget.value;
      } else {
        _animateTo(widget.value);
      }
    } else if (!_disableAnimations &&
        !_sameSpring(widget.spring, oldWidget.spring) &&
        _controller.isAnimating) {
      _animateTo(widget.value);
    }
  }

  void _animateTo(double target) {
    if (!_controller.isAnimating && _controller.value == target) return;
    final velocity = _controller.velocity;
    _controller.animateWith(
      SpringSimulation(
        widget.spring,
        _controller.value,
        target,
        velocity,
        snapToEnd: true,
      ),
    );
  }

  static bool _sameSpring(SpringDescription a, SpringDescription b) =>
      identical(a, b) ||
      (a.mass == b.mass &&
          a.stiffness == b.stiffness &&
          a.damping == b.damping);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) =>
          widget.builder(context, _controller.value, child),
      child: widget.child,
    );
  }
}
