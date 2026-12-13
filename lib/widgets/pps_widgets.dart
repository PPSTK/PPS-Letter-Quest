import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/pps_theme.dart';

/// Displays the official supplied Prism Premier School logo
/// preserving its exact proportions and appearance.
class PpsLogoWidget extends StatelessWidget {
  final double size;

  const PpsLogoWidget({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/images/pps_logo.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

/// Large child-friendly 3D tactile button with generous touch target.
class PpsBigButton extends StatelessWidget {
  final String label;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;
  final double height;

  const PpsBigButton({
    super.key,
    required this.label,
    this.subtitle,
    required this.icon,
    this.color = PpsTheme.maroon,
    this.textColor = PpsTheme.white,
    required this.onTap,
    this.height = 72,
  });

  @override
  Widget build(BuildContext context) {
    final shadowColor = Color.lerp(color, Colors.black, 0.32) ?? PpsTheme.maroonDark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          constraints: BoxConstraints(minHeight: height),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: PpsTheme.goldBright.withValues(alpha: 0.7), width: 2),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                offset: const Offset(0, 5),
                blurRadius: 0,
              ),
              const BoxShadow(
                color: Color(0x22000000),
                offset: Offset(0, 8),
                blurRadius: 12,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: textColor.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: textColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: textColor.withValues(alpha: 0.88),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: textColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// Prominent speaker button to replay letter name or game instruction.
class RepeatAudioButton extends StatelessWidget {
  final VoidCallback onTap;
  final String label;

  const RepeatAudioButton({
    super.key,
    required this.onTap,
    this.label = 'Listen',
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PpsTheme.goldBright,
      borderRadius: BorderRadius.circular(30),
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.volume_up_rounded, color: PpsTheme.maroonDark, size: 24),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: PpsTheme.maroonDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rainbow progress pips shown at the top of game rounds.
class RoundProgressPips extends StatelessWidget {
  final int total;
  final int current;

  const RoundProgressPips({
    super.key,
    required this.total,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final done = i < current;
        final active = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 26 : 14,
          height: 12,
          decoration: BoxDecoration(
            color: done
                ? PpsTheme.mint
                : active
                    ? PpsTheme.goldBright
                    : PpsTheme.maroon.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(8),
            border: active ? Border.all(color: PpsTheme.maroon, width: 1.5) : null,
          ),
        );
      }),
    );
  }
}

/// Lightweight custom-painted confetti burst for rewarding celebrations.
class ConfettiBurst extends StatefulWidget {
  final bool active;

  const ConfettiBurst({super.key, required this.active});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.active) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant ConfettiBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _ConfettiPainter(progress: _controller.value),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  _ConfettiPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final rng = math.Random(42);
    const colors = [
      PpsTheme.goldBright,
      PpsTheme.maroon,
      PpsTheme.sky,
      PpsTheme.mint,
      PpsTheme.berry,
      PpsTheme.sunny,
    ];
    final alpha = (1.0 - progress).clamp(0.0, 1.0);
    for (int i = 0; i < 28; i++) {
      final angle = rng.nextDouble() * math.pi * 2;
      final speed = 0.25 + rng.nextDouble() * 0.75;
      final r = progress * math.min(size.width, size.height) * 0.55 * speed;
      final x = size.width * 0.5 + math.cos(angle) * r;
      final y = size.height * 0.42 + math.sin(angle) * r + progress * progress * 80;
      final paint = Paint()..color = colors[i % colors.length].withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), 5 + (i % 4).toDouble(), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
