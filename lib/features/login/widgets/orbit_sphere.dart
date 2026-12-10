import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/app_theme.dart';

/// Esfera com o "O" e duas órbitas, do painel de marca do login.
class OrbitSphere extends StatelessWidget {
  const OrbitSphere({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.1,
      height: size,
      child: CustomPaint(
        painter: _SpherePainter(),
        foregroundPainter: _OrbitsPainter(),
        child: Center(
          child: Text(
            'O',
            style: AppTheme.serif(
              fontSize: size * 0.36,
              color: Colors.white,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _SpherePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.height * 0.4;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final fill = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.4, -0.45),
        radius: 1.05,
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFB8B8B8),
          Color(0xFF4A4A4A),
          Color(0xFF0D0D0D),
        ],
        stops: [0.0, 0.28, 0.68, 1.0],
      ).createShader(rect);
    canvas.drawCircle(center, radius, fill);

    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.18);
    canvas.drawCircle(center, radius, outline);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OrbitsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.6);

    final orbit = Rect.fromCenter(
      center: Offset.zero,
      width: size.width * 0.98,
      height: size.height * 0.36,
    );

    for (final angulo in [32.0, -28.0]) {
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(angulo * math.pi / 180)
        ..drawOval(orbit, paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
