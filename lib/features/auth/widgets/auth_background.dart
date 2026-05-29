import 'dart:math';
import 'package:flutter/material.dart';

class AuthBackground extends StatelessWidget {
  final Widget child;

  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background color
          Container(
            color: Theme.of(context).colorScheme.background,
          ),
          
          // Custom painted shapes
          Positioned.fill(
            child: CustomPaint(
              painter: _MedicalShapesPainter(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
              ),
            ),
          ),
          
          // The actual content
          SafeArea(child: child),
        ],
      ),
    );
  }
}

class _MedicalShapesPainter extends CustomPainter {
  final Color color;

  _MedicalShapesPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Draw some subtle cross (medical star) shapes
    _drawCross(canvas, Offset(size.width * 0.1, size.height * 0.1), 40, paint);
    _drawCross(canvas, Offset(size.width * 0.85, size.height * 0.3), 60, paint);
    _drawCross(canvas, Offset(size.width * 0.2, size.height * 0.8), 50, paint);
    
    // Draw some circles
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.1), 80, paint);
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.6), 40, paint);
  }

  void _drawCross(Canvas canvas, Offset center, double size, Paint paint) {
    final thickness = size * 0.3;
    // Horizontal bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: size, height: thickness),
        Radius.circular(thickness / 2),
      ),
      paint,
    );
    // Vertical bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: thickness, height: size),
        Radius.circular(thickness / 2),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
