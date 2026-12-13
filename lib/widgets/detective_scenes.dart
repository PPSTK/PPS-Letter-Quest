import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/alphabet_data.dart';

/// Custom-painted cartoon environments for Mini-Game 3: Letter Detective.
/// Designed to be cheerful, clean, and low-clutter so capital letters stay clearly visible.
class DetectiveSceneBackdrop extends StatelessWidget {
  final DetectiveEnvironment environment;

  const DetectiveSceneBackdrop({super.key, required this.environment});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ScenePainter(environment),
      size: Size.infinite,
    );
  }
}

class _ScenePainter extends CustomPainter {
  final DetectiveEnvironment env;
  _ScenePainter(this.env);

  @override
  void paint(Canvas canvas, Size size) {
    switch (env) {
      case DetectiveEnvironment.alphabetGarden:
        _paintGarden(canvas, size);
      case DetectiveEnvironment.toyRoom:
        _paintToyRoom(canvas, size);
      case DetectiveEnvironment.colourfulPlayground:
        _paintPlayground(canvas, size);
      case DetectiveEnvironment.underwaterAdventure:
        _paintUnderwater(canvas, size);
      case DetectiveEnvironment.spaceAdventure:
        _paintSpace(canvas, size);
    }
  }

  void _paintGarden(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFB3E5FC), Color(0xFFE1F5FE)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    // Smiling Sun
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.14),
      size.width * 0.09,
      Paint()..color = const Color(0xFFFFD54F),
    );
    // Clouds
    _drawCloud(canvas, Offset(size.width * 0.24, size.height * 0.14), size.width * 0.14);
    _drawCloud(canvas, Offset(size.width * 0.56, size.height * 0.20), size.width * 0.11);

    // Rolling green hills
    final hillBack = Path()
      ..moveTo(0, size.height * 0.62)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.48, size.width, size.height * 0.60)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hillBack, Paint()..color = const Color(0xFFA5D6A7));

    final hillFront = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.65, size.height * 0.60, size.width, size.height * 0.74)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hillFront, Paint()..color = const Color(0xFF81C784));

    // Tree on left
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.09, size.height * 0.44, size.width * 0.06, size.height * 0.22),
      Paint()..color = const Color(0xFF8D6E63),
    );
    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.40),
      size.width * 0.11,
      Paint()..color = const Color(0xFF66BB6A),
    );
  }

  void _paintToyRoom(Canvas canvas, Size size) {
    // Warm pastel wall
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFFFF3E0));
    // Wooden floor
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.74, size.width, size.height * 0.26),
      Paint()..color = const Color(0xFFD7CCC8),
    );
    // Colorful rug
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(size.width * 0.5, size.height * 0.85), width: size.width * 0.72, height: size.height * 0.14),
        const Radius.circular(24),
      ),
      Paint()..color = const Color(0xFFFFCCBC),
    );
    // Window
    final win = Rect.fromLTWH(size.width * 0.66, size.height * 0.10, size.width * 0.24, size.height * 0.20);
    canvas.drawRRect(
      RRect.fromRectAndRadius(win, const Radius.circular(14)),
      Paint()..color = const Color(0xFFB3E5FC),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(win, const Radius.circular(14)),
      Paint()
        ..color = const Color(0xFF8D6E63)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    // Bunting triangles
    const colors = [Color(0xFFEC407A), Color(0xFF29B6F6), Color(0xFFFFCA28), Color(0xFF66BB6A)];
    for (int i = 0; i < 6; i++) {
      final x = size.width * (0.08 + i * 0.10);
      final tri = Path()
        ..moveTo(x, 0)
        ..lineTo(x + size.width * 0.08, 0)
        ..lineTo(x + size.width * 0.04, size.height * 0.07)
        ..close();
      canvas.drawPath(tri, Paint()..color = colors[i % colors.length]);
    }
  }

  void _paintPlayground(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFE3F2FD));
    _drawCloud(canvas, Offset(size.width * 0.22, size.height * 0.12), size.width * 0.12);
    _drawCloud(canvas, Offset(size.width * 0.76, size.height * 0.16), size.width * 0.13);

    // Grass
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.70, size.width, size.height * 0.30),
      Paint()..color = const Color(0xFF9CCC65),
    );

    // Slide silhouette on right
    final slidePaint = Paint()
      ..color = const Color(0xFFFFA726)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.72, size.height * 0.45),
      Offset(size.width * 0.90, size.height * 0.72),
      slidePaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.72, size.height * 0.45),
      Offset(size.width * 0.72, size.height * 0.72),
      Paint()
        ..color = const Color(0xFF8D6E63)
        ..strokeWidth = 7,
    );

    // Wooden fence posts
    for (int i = 0; i < 5; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * (0.06 + i * 0.12), size.height * 0.62, 12, size.height * 0.11),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFFFFF8E1),
      );
    }
  }

  void _paintUnderwater(Canvas canvas, Size size) {
    final water = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF4FC3F7), Color(0xFF0288D1)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, water);

    // Sandy seabed
    final sand = Path()
      ..moveTo(0, size.height * 0.80)
      ..quadraticBezierTo(size.width * 0.5, size.height * 0.72, size.width, size.height * 0.82)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(sand, Paint()..color = const Color(0xFFFFE082));

    // Gentle bubbles
    final bubblePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (int i = 0; i < 7; i++) {
      canvas.drawCircle(
        Offset(size.width * (0.12 + i * 0.13), size.height * (0.18 + (i % 3) * 0.12)),
        8.0 + (i % 3) * 4,
        bubblePaint,
      );
    }

    // Seaweed
    final weed = Paint()
      ..color = const Color(0xFF26A69A)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final x in [0.10, 0.88]) {
      final p = Path()
        ..moveTo(size.width * x, size.height * 0.85)
        ..quadraticBezierTo(size.width * (x + 0.03), size.height * 0.72, size.width * x, size.height * 0.60);
      canvas.drawPath(p, weed);
    }
  }

  void _paintSpace(Canvas canvas, Size size) {
    final space = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, space);

    // Twinkling stars
    final rng = math.Random(7);
    final starPaint = Paint()..color = const Color(0xFFFFF59D);
    for (int i = 0; i < 24; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height * 0.85),
        2.0 + rng.nextDouble() * 2.5,
        starPaint,
      );
    }

    // Friendly ringed planet
    final planetCenter = Offset(size.width * 0.80, size.height * 0.22);
    canvas.drawCircle(planetCenter, size.width * 0.09, Paint()..color = const Color(0xFFFF8A65));
    canvas.drawOval(
      Rect.fromCenter(center: planetCenter, width: size.width * 0.26, height: size.width * 0.07),
      Paint()
        ..color = const Color(0xFFFFE082)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    // Moon surface curve
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width * 0.5, size.height * 0.96), width: size.width * 1.3, height: size.height * 0.30),
      Paint()..color = const Color(0xFFCFD8DC),
    );
  }

  void _drawCloud(Canvas canvas, Offset center, double radius) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawCircle(center, radius * 0.65, paint);
    canvas.drawCircle(Offset(center.dx - radius * 0.5, center.dy + radius * 0.12), radius * 0.48, paint);
    canvas.drawCircle(Offset(center.dx + radius * 0.5, center.dy + radius * 0.12), radius * 0.48, paint);
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) => oldDelegate.env != env;
}
