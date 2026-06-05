import 'dart:math';
import 'package:flutter/material.dart';

class BouncingEqualizer extends StatefulWidget {
  final Color color;
  const BouncingEqualizer({super.key, required this.color});

  @override
  State<BouncingEqualizer> createState() => _BouncingEqualizerState();
}

class _BouncingEqualizerState extends State<BouncingEqualizer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(4, (index) {
              final double factor = (sin(_controller.value * 2 * pi + (index * pi / 2.5)) + 1.0) / 2.0;
              final double height = 3.0 + (factor * 16.0);
              return Container(
                width: 3,
                height: height,
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
