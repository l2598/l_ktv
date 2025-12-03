import 'package:flutter/material.dart';
import 'dart:math';

class AudioWaveAnimation extends StatefulWidget {
  final bool isPlaying;
  final int barCount;
  final double barWidth;
  final double barSpacing;
  final double minBarHeight;
  final double maxBarHeight;
  final Color barColor;
  final Duration animationDuration;

  const AudioWaveAnimation({
    Key? key,
    required this.isPlaying,
    this.barCount = 5,
    this.barWidth = 4,
    this.barSpacing = 4,
    this.minBarHeight = 8,
    this.maxBarHeight = 32,
    this.barColor = Colors.white70,
    this.animationDuration = const Duration(milliseconds: 400),
  }) : super(key: key);

  @override
  _AudioWaveAnimationState createState() => _AudioWaveAnimationState();
}

class _AudioWaveAnimationState extends State<AudioWaveAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<double> _barHeights;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    _barHeights = List.generate(widget.barCount, (index) => widget.minBarHeight);

    if (widget.isPlaying) {
      _startAnimation();
    }
  }

  @override
  void didUpdateWidget(covariant AudioWaveAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _startAnimation();
      } else {
        _stopAnimation();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startAnimation() {
    _controller.repeat();
    _controller.addListener(() {
      setState(() {
        _updateBarHeights();
      });
    });
  }

  void _stopAnimation() {
    _controller.stop();
    setState(() {
      _barHeights = List.generate(widget.barCount, (index) => widget.minBarHeight);
    });
  }

  void _updateBarHeights() {
    for (int i = 0; i < widget.barCount; i++) {
      // Use sine wave for smooth animation with different phases
      final phase = i * 0.4;
      final value = (1 + sin(_controller.value * 2 * 3.1416 + phase)) / 2;
      _barHeights[i] = widget.minBarHeight +
          value * (widget.maxBarHeight - widget.minBarHeight);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(widget.barCount, (index) {
        return AnimatedContainer(
          duration: widget.animationDuration,
          width: widget.barWidth,
          height: _barHeights[index],
          margin: EdgeInsets.symmetric(horizontal: widget.barSpacing / 2),
          decoration: BoxDecoration(
            color: widget.barColor,
            borderRadius: BorderRadius.circular(widget.barWidth / 2),
          ),
        );
      }),
    );
  }
}
