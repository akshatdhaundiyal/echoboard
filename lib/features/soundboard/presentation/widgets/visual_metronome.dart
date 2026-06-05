import 'package:flutter/material.dart';

class VisualMetronome extends StatefulWidget {
  final double bpm;
  const VisualMetronome({super.key, required this.bpm});

  @override
  State<VisualMetronome> createState() => _VisualMetronomeState();
}

class _VisualMetronomeState extends State<VisualMetronome> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    final durationMs = (60.0 / widget.bpm * 1000).toInt();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: durationMs),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(VisualMetronome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bpm != widget.bpm) {
      final durationMs = (60.0 / widget.bpm * 1000).toInt();
      _controller.duration = Duration(milliseconds: durationMs);
      _controller.repeat(reverse: true);
    }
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
          return Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.lerp(
                Colors.purpleAccent.withValues(alpha: 0.1),
                Colors.purpleAccent,
                _controller.value,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.purpleAccent.withValues(alpha: 0.6 * _controller.value),
                  blurRadius: 12 * _controller.value,
                  spreadRadius: 2 * _controller.value,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
