import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/pps_theme.dart';

enum MascotMood { happy, cheering, encouraging }

/// Original vector-drawn PPS cartoon mascot: "Pip the Prism Owl".
/// Animated gentle bobbing and cheering without heavy image overhead.
class PpsMascot extends StatefulWidget {
  final double size;
  final MascotMood mood;
  final String? message;

  const PpsMascot({
    super.key,
    this.size = 96,
    this.mood = MascotMood.happy,
    this.message,
  });

  @override
  State<PpsMascot> createState() => _PpsMascotState();
}

class _PpsMascotState extends State<PpsMascot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final owl = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final amp = widget.mood == MascotMood.cheering ? 6.0 : 3.0;
        final dy = math.sin(_controller.value * math.pi * 2) * amp;
        return Transform.translate(
          offset: Offset(0, dy),
          child: CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _OwlPainter(
              mood: widget.mood,
              wavePhase: _controller.value,
            ),
          ),
        );
      },
    );

    if (widget.message == null || widget.message!.isEmpty) {
      return owl;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        owl,
        const SizedBox(width: 10),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: PpsTheme.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PpsTheme.gold, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              widget.message!,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: PpsTheme.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OwlPainter extends CustomPainter {
  final MascotMood mood;
  final double wavePhase;

  _OwlPainter({required this.mood, required this.wavePhase});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    // Soft shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.93), width: w * 0.56, height: h * 0.08),
      Paint()..color = const Color(0x22000000),
    );

    // Wings
    final wingPaint = Paint()..color = PpsTheme.maroonDark;
    final wingAngle = mood == MascotMood.cheering
        ? -0.35 + math.sin(wavePhase * math.pi * 2) * 0.25
        : 0.12;

    canvas.save();
    canvas.translate(w * 0.22, h * 0.56);
    canvas.rotate(wingAngle);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: w * 0.22, height: h * 0.34), wingPaint);
    canvas.restore();

    canvas.save();
    canvas.translate(w * 0.78, h * 0.56);
    canvas.rotate(-wingAngle);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: w * 0.22, height: h * 0.34), wingPaint);
    canvas.restore();

    // Main owl body (PPS Maroon)
    final bodyPaint = Paint()..color = PpsTheme.maroon;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, h * 0.56), width: w * 0.62, height: h * 0.66),
        Radius.circular(w * 0.31),
      ),
      bodyPaint,
    );

    // Warm cream belly
    final bellyPaint = Paint()..color = PpsTheme.cream;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.66), width: w * 0.44, height: h * 0.38),
      bellyPaint,
    );

    // Mini prism rainbow stripes on belly
    const stripeColors = [
      Color(0xFFE53935),
      Color(0xFFFB8C00),
      Color(0xFFFDD835),
      Color(0xFF43A047),
      Color(0xFF1E88E5),
    ];
    for (int i = 0; i < stripeColors.length; i++) {
      final y = h * 0.63 + i * (h * 0.025);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, y), width: w * (0.24 - i * 0.02), height: h * 0.018),
          const Radius.circular(4),
        ),
        Paint()..color = stripeColors[i],
      );
    }

    // Owl ear tufts
    final leftTuft = Path()
      ..moveTo(w * 0.24, h * 0.30)
      ..lineTo(w * 0.18, h * 0.17)
      ..lineTo(w * 0.34, h * 0.24)
      ..close();
    final rightTuft = Path()
      ..moveTo(w * 0.76, h * 0.30)
      ..lineTo(w * 0.82, h * 0.17)
      ..lineTo(w * 0.66, h * 0.24)
      ..close();
    canvas.drawPath(leftTuft, bodyPaint);
    canvas.drawPath(rightTuft, bodyPaint);

    // Golden spectacles / eye circles
    final eyeRing = Paint()
      ..color = PpsTheme.goldBright
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032;
    final eyeWhite = Paint()..color = PpsTheme.white;
    final leftEye = Offset(w * 0.39, h * 0.40);
    final rightEye = Offset(w * 0.61, h * 0.40);

    canvas.drawCircle(leftEye, w * 0.125, eyeWhite);
    canvas.drawCircle(rightEye, w * 0.125, eyeWhite);
    canvas.drawCircle(leftEye, w * 0.125, eyeRing);
    canvas.drawCircle(rightEye, w * 0.125, eyeRing);

    // Pupils
    final pupil = Paint()..color = PpsTheme.ink;
    canvas.drawCircle(Offset(leftEye.dx + w * 0.01, leftEye.dy), w * 0.055, pupil);
    canvas.drawCircle(Offset(rightEye.dx - w * 0.01, rightEye.dy), w * 0.055, pupil);

    // Eye sparkles
    final sparkle = Paint()..color = PpsTheme.white;
    canvas.drawCircle(Offset(leftEye.dx - w * 0.015, leftEye.dy - w * 0.025), w * 0.02, sparkle);
    canvas.drawCircle(Offset(rightEye.dx - w * 0.03, rightEye.dy - w * 0.025), w * 0.02, sparkle);

    // Golden beak
    final beak = Path()
      ..moveTo(w * 0.45, h * 0.46)
      ..lineTo(w * 0.55, h * 0.46)
      ..lineTo(cx, h * 0.54)
      ..close();
    canvas.drawPath(beak, Paint()..color = PpsTheme.sunny);

    // Graduation / Explorer cap (Maroon + Gold tassel)
    final capTop = Path()
      ..moveTo(cx, h * 0.08)
      ..lineTo(w * 0.74, h * 0.17)
      ..lineTo(cx, h * 0.25)
      ..lineTo(w * 0.26, h * 0.17)
      ..close();
    canvas.drawPath(capTop, Paint()..color = PpsTheme.maroonDark);
    canvas.drawPath(
      capTop,
      Paint()
        ..color = PpsTheme.goldBright
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.02,
    );
    canvas.drawLine(
      Offset(w * 0.70, h * 0.18),
      Offset(w * 0.74, h * 0.28),
      Paint()
        ..color = PpsTheme.goldBright
        ..strokeWidth = w * 0.025
        ..strokeCap = StrokeCap.round,
    );

    // Feet
    final feetPaint = Paint()..color = PpsTheme.goldBright;
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.39, h * 0.89), width: w * 0.12, height: h * 0.06), feetPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.61, h * 0.89), width: w * 0.12, height: h * 0.06), feetPaint);
  }

  @override
  bool shouldRepaint(covariant _OwlPainter oldDelegate) =>
      oldDelegate.mood != mood || oldDelegate.wavePhase != wavePhase;
}
