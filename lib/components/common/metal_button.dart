import 'package:flutter/material.dart';
import 'package:l_ktv/app/theme.dart';

class MetalButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onPressed;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool disabled;

  const MetalButton({
    Key? key,
    required this.child,
    required this.onPressed,
    this.borderRadius = 8.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.disabled = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? 0.7 : 1.0,
      child: Container(
        decoration: AppTheme.metalButtonDecoration,
        padding: const EdgeInsets.all(2),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: disabled ? null : onPressed,
            borderRadius: BorderRadius.circular(borderRadius - 2),
            child: Container(
              decoration: AppTheme.metalButtonContentDecoration,
              padding: padding,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class MetalButtonText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final bool isGradient;

  const MetalButtonText({
    Key? key,
    required this.text,
    this.style = const TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      letterSpacing: 1.2,
    ),
    this.isGradient = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isGradient) {
      return ShaderMask(
        shaderCallback: (bounds) => AppTheme.textGradient.createShader(bounds),
        child: Text(
          text,
          style: style.copyWith(color: Colors.white),
        ),
      );
    }
    return Text(
      text,
      style: style,
    );
  }
}
