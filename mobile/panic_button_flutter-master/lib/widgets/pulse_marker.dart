import 'package:flutter/material.dart';

class PulseMarker extends StatefulWidget {
  final Color color;

  const PulseMarker({super.key, required this.color});

  @override
  State<PulseMarker> createState() => _PulseMarkerState();
}

class _PulseMarkerState extends State<PulseMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        for (int i = 0; i < 3; i++)
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final progress = (_controller.value + (i * 0.33)) % 1.0;
              final sizeProgress =
                  Curves.easeOutCubic.transform(progress);
              final opacityProgress =
                  (1.0 - progress).clamp(0.0, 1.0);
              return Container(
                width: 15 + (120 * sizeProgress),
                height: 15 + (120 * sizeProgress),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.color.withOpacity(opacityProgress * 0.7),
                    width: 1.5 - (progress * 1.0),
                  ),
                ),
              );
            },
          ),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.color
                      .withOpacity(0.3 * (1.0 - _controller.value)),
                  blurRadius: 15,
                  spreadRadius: 10 * _controller.value,
                ),
              ],
            ),
          ),
        ),
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: widget.color, width: 3),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.8),
                blurRadius: 15,
                spreadRadius: 2,
              ),
              const BoxShadow(
                color: Colors.white,
                blurRadius: 4,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
