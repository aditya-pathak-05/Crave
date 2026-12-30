import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Smooth entrance wrapper used for staggered editorial reveals.
///
/// Automatically respects reduced-motion system preferences.
class EntranceReveal extends StatefulWidget {
  const EntranceReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 340),
    this.offsetY = 14.0,
    this.beginScale = 1.0,
    this.curve = Curves.easeOutCubic,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;
  final double beginScale;
  final Curve curve;

  @override
  State<EntranceReveal> createState() => _EntranceRevealState();
}

class _EntranceRevealState extends State<EntranceReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _translation;
  late final Animation<double> _scale;
  Timer? _timer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);

    final curved = CurvedAnimation(parent: _controller, curve: widget.curve);

    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _translation = Tween<double>(
      begin: widget.offsetY,
      end: 0.0,
    ).animate(curved);
    _scale = Tween<double>(begin: widget.beginScale, end: 1.0).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.value = 1.0;
      return;
    }

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        Widget current = child!;
        if (widget.beginScale != 1.0) {
          current = Transform.scale(scale: _scale.value, child: current);
        }
        if (widget.offsetY != 0.0) {
          current = Transform.translate(
            offset: Offset(0, _translation.value),
            child: current,
          );
        }
        return Opacity(opacity: _opacity.value, child: current);
      },
      child: widget.child,
    );
  }
}
