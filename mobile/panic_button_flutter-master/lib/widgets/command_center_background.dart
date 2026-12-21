import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme.dart';

class CommandCenterBackground extends StatefulWidget {
  final Widget child;
  final bool isAnimated;

  const CommandCenterBackground({
    super.key,
    required this.child,
    this.isAnimated = true,
  });

  @override
  State<CommandCenterBackground> createState() =>
      _CommandCenterBackgroundState();
}

class _CommandCenterBackgroundState extends State<CommandCenterBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    if (widget.isAnimated) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant CommandCenterBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isAnimated != widget.isAnimated) {
      if (widget.isAnimated) {
        _controller.repeat();
      } else {
        _controller
          ..stop()
          ..value = 0;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppTheme.slate950),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Positioned(
            top: -100 + (20 * _controller.value),
            left: -50 + (10 * _controller.value),
            child: Opacity(
              opacity: 0.2,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  color: AppTheme.blue600,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.blue600.withOpacity(0.5),
                      blurRadius: 100,
                      spreadRadius: 50,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -50,
          right: -50,
          child: Opacity(
            opacity: 0.1,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: Colors.purple,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.4),
                    blurRadius: 100,
                    spreadRadius: 40,
                  ),
                ],
              ),
            ),
          ),
        ),
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: const SizedBox.expand(),
        ),
        SafeArea(child: widget.child),
      ],
    );
  }
}
