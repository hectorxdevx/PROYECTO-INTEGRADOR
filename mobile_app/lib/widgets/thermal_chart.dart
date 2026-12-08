import 'package:flutter/material.dart';

/// Pintor de curva térmica con degradado Minimalist Blue para telemetría de Racks IoT.
class ThermalChartPainter extends CustomPainter {
  final Color color;

  const ThermalChartPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = color
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(0, size.height * 0.72)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.68,
        size.width * 0.35,
        size.height * 0.25,
        size.width * 0.62,
        size.height * 0.22,
      )
      ..cubicTo(
        size.width * 0.78,
        size.height * 0.18,
        size.width * 0.88,
        size.height * 0.32,
        size.width,
        size.height * 0.18,
      );

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final paintFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.28),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, paintFill);
    canvas.drawPath(path, paintLine);

    canvas.drawCircle(
      Offset(size.width * 0.66, size.height * 0.21),
      5.5,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant ThermalChartPainter oldDelegate) =>
      oldDelegate.color != color;
}
