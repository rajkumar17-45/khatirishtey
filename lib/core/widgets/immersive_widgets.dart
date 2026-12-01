import 'dart:math' as math;
import 'package:flutter/material.dart';

class AuraBackground extends StatefulWidget {
  const AuraBackground({super.key, required this.child, this.intensity = 1});
  final Widget child;
  final double intensity;

  @override
  State<AuraBackground> createState() => _AuraBackgroundState();
}

class _AuraBackgroundState extends State<AuraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final value = _controller.value;
        return Container(
          // decoration: BoxDecoration(
          //   gradient: LinearGradient(
          //     begin: Alignment.topLeft,
          //     end: Alignment.bottomRight,
          //     colors: [
          //       colors.surface,
          //       colors.primaryContainer.withValues(
          //         alpha: .12 * widget.intensity,
          //       ),
          //       colors.surface,
          //     ],
          //     stops: const [0, .52, 1],
          //   ),
          // ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Positioned(
              //   top: -90 + (28 * math.sin(value * math.pi)),
              //   right: -70 + (18 * math.cos(value * math.pi)),
              //   child: _AuraOrb(
              //     size: 230 * widget.intensity,
              //     color: colors.primary.withValues(alpha: .09),
              //   ),
              // ),
              // Positioned(
              //   bottom: -100,
              //   left: -55,
              //   child: _AuraOrb(
              //     size: 260 * widget.intensity,
              //     color: colors.secondary.withValues(alpha: .10),
              //   ),
              // ),
              child!,
            ],
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _AuraOrb extends StatelessWidget {
  const _AuraOrb({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class SmoothPress extends StatefulWidget {
  const SmoothPress({
    super.key,
    required this.child,
    this.onTap,
    this.scale = .972,
  });
  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<SmoothPress> createState() => _SmoothPressState();
}

class _SmoothPressState extends State<SmoothPress> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap == null
          ? null
          : (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class SoftReveal extends StatelessWidget {
  const SoftReveal({
    super.key,
    required this.child,
    this.delay = 0,
    this.begin = 24,
  });
  final Widget child;
  final int delay;
  final double begin;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 620 + delay),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * begin),
          child: child,
        ),
      ),
    );
  }
}
