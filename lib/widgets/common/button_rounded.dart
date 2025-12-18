import 'package:flutter/material.dart';
import 'dart:ui';

class RoundedButtonWidget extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color startColor;
  final Color endColor;
  final double borderRadius;
  final TextStyle textStyle;
  final double pressScale;

  const RoundedButtonWidget({
    super.key,
    required this.text,
    this.onPressed,
    this.startColor = const Color(0xFFFFD54F),
    this.endColor = const Color(0xFFFF9800),
    this.borderRadius = 25.0,
    this.textStyle = const TextStyle(
      fontFamily: 'ThuPhapGiaoLong',
      color: Colors.white,
      fontSize: 28,
      fontWeight: FontWeight.w400,
      shadows: [
        Shadow(color: Colors.black54, offset: Offset(2, 2), blurRadius: 3),
      ],
      decoration: TextDecoration.none,
    ),
    this.pressScale = 0.96,
  });

  @override
  State<RoundedButtonWidget> createState() => _RoundedButtonWidgetState();
}

class _RoundedButtonWidgetState extends State<RoundedButtonWidget>
    with SingleTickerProviderStateMixin {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails details) {
    setState(() => _scale = widget.pressScale);
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _scale = 1.0);
    widget.onPressed?.call();
  }

  void _onTapCancel() {
    setState(() => _scale = 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 60),
        curve: Curves.easeOut,
        child: CustomPaint(
          painter: _RoundedButtonPainter(
            startColor: widget.startColor,
            endColor: widget.endColor,
            borderRadius: widget.borderRadius,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            alignment: Alignment.center,
            child: Text(
              widget.text,
              style: widget.textStyle,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundedButtonPainter extends CustomPainter {
  final Color startColor;
  final Color endColor;
  final double borderRadius;

  _RoundedButtonPainter({
    required this.startColor,
    required this.endColor,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    // Bóng mờ
    final shadowPaint = Paint()
      ..color = Colors.black26
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawRRect(rrect.shift(const Offset(0, 3)), shadowPaint);

    // Gradient nền
    final gradientPaint = Paint()
      ..shader = LinearGradient(
        colors: [startColor, endColor],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);
    canvas.drawRRect(rrect, gradientPaint);

    // Viền sáng
    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(rrect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
