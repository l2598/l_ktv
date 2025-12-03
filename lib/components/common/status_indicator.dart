import 'package:flutter/material.dart';

class StatusIndicator extends StatelessWidget {
  final bool isActive;
  final double size;
  final Color activeColor;
  final Color inactiveColor;
  final Duration pulseDuration;
  final Duration pingDuration;

  const StatusIndicator({
    Key? key,
    required this.isActive,
    this.size = 12.0,
    this.activeColor = Colors.white,
    this.inactiveColor = Colors.grey,
    this.pulseDuration = const Duration(seconds: 3),
    this.pingDuration = const Duration(seconds: 3),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Main indicator
          AnimatedContainer(
            duration: pulseDuration,
            decoration: BoxDecoration(
              color: isActive
                  ? activeColor.withOpacity(0.8)
                  : inactiveColor.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
          ),
          // Ping effect
          Positioned.fill(
            child: AnimatedContainer(
              duration: pingDuration,
              decoration: BoxDecoration(
                color: isActive
                    ? activeColor.withOpacity(0.3)
                    : inactiveColor.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              transform: Matrix4.identity()
                ..scale(isActive ? 1.5 : 1.0),
              // opacity: isActive ? 1.0 : 0.0,
            ),
          ),
        ],
      ),
    );
  }
}

class StatusIndicatorWithText extends StatelessWidget {
  final bool isActive;
  final String text;
  final TextStyle textStyle;
  final double spacing;

  const StatusIndicatorWithText({
    Key? key,
    required this.isActive,
    required this.text,
    this.textStyle = const TextStyle(
      color: Color(0xFFCCCCCC),
      fontSize: 12,
    ),
    this.spacing = 8,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StatusIndicator(isActive: isActive),
        SizedBox(width: spacing),
        Text(
          text,
          style: textStyle,
        ),
      ],
    );
  }
}
