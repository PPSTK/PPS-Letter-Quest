import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../engine/learning_engine.dart';
import '../../services/audio_service.dart';
import '../../theme/pps_theme.dart';
import '../../widgets/pps_mascot.dart';
import '../../widgets/pps_widgets.dart';

/// Mini-Game 4: Pop the Correct Letter.
/// Displays cheerful letter balloons. Starts stationary/gently bobbing for beginners
/// and introduces slow upward floating later. Never punishes slow responses.
class PopBalloonGame extends StatefulWidget {
  final GameRoundSpec spec;
  final void Function(bool correctOnFirstTry) onRoundComplete;

  const PopBalloonGame({
    super.key,
    required this.spec,
    required this.onRoundComplete,
  });

  @override
  State<PopBalloonGame> createState() => _PopBalloonGameState();
}

class _PopBalloonGameState extends State<PopBalloonGame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  final Set<String> _triedWrong = {};
  bool _popped = false;
  MascotMood _mood = MascotMood.happy;
  String _message = 'Tap the balloon with the right letter!';

  @override
  void initState() {
    super.initState();
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _playPrompt();
  }

  @override
  void didUpdateWidget(covariant PopBalloonGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spec != widget.spec) {
      _triedWrong.clear();
      _popped = false;
      _mood = MascotMood.happy;
      _message = 'Tap the balloon with the right letter!';
      _playPrompt();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _playPrompt() {
    AudioService.instance.playPopPrompt(widget.spec.targetLetter);
  }

  void _tapBalloon(String letter) {
    if (_popped) return;
    if (letter == widget.spec.targetLetter) {
      final firstTry = _triedWrong.isEmpty;
      setState(() {
        _popped = true;
        _mood = MascotMood.cheering;
        _message = 'POP! You popped ${widget.spec.targetLetter}!';
      });
      AudioService.instance.playPopSfx();
      AudioService.instance.playPraise();
      Future<void>.delayed(const Duration(milliseconds: 950), () {
        if (mounted) widget.onRoundComplete(firstTry);
      });
    } else {
      setState(() {
        _triedWrong.add(letter);
        _mood = MascotMood.encouraging;
        _message = 'That balloon is $letter! Look for ${widget.spec.targetLetter}.';
      });
      AudioService.instance.playSoftTrySfx();
      AudioService.instance.playTryAgain();
    }
  }

  @override
  Widget build(BuildContext context) {
    final letters = widget.spec.options;

    return Stack(
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(
            children: [
              // Prompt Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: PpsTheme.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: PpsTheme.berry, width: 2.5),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: PpsTheme.berry.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                        border: Border.all(color: PpsTheme.berry, width: 2.5),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        widget.spec.targetLetter,
                        style: PpsTheme.letterStyle(size: 38, color: PpsTheme.maroon),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Pop the letter ${widget.spec.targetLetter}!',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: PpsTheme.maroon,
                        ),
                      ),
                    ),
                    RepeatAudioButton(onTap: _playPrompt, label: 'Hear'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              PpsMascot(size: 54, mood: _mood, message: _message),
              const SizedBox(height: 8),

              // Sky Playground with Balloons
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFB3E5FC), Color(0xFFE1F5FE), Color(0xFFFFF9F0)],
                      ),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: PpsTheme.sky, width: 3),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        final h = constraints.maxHeight;
                        final cols = letters.length <= 4 ? 2 : 3;
                        final rows = (letters.length / cols).ceil();

                        return AnimatedBuilder(
                          animation: _ticker,
                          builder: (context, _) {
                            return Stack(
                              children: List.generate(letters.length, (i) {
                                final letter = letters[i];
                                final col = i % cols;
                                final row = i ~/ cols;
                                final cellW = w / cols;
                                final cellH = h / rows;

                                final baseX = cellW * (col + 0.5);
                                final baseY = cellH * (row + 0.48);

                                final t = _ticker.value * math.pi * 2;
                                final bobX = math.sin(t + i * 1.4) * 6.0;
                                double dy = math.cos(t + i * 1.1) * 7.0;

                                if (widget.spec.movingBalloons) {
                                  // Slow continuous upward drift that wraps smoothly without disappearing forever
                                  final drift = ((_ticker.value * widget.spec.balloonSpeed + i * 0.21) % 1.0);
                                  final span = h * 0.72;
                                  final wrappedY = h * 0.84 - drift * span;
                                  dy = wrappedY - baseY;
                                }

                                final left = (baseX + bobX - 46).clamp(8.0, w - 96);
                                final top = (baseY + dy - 56).clamp(8.0, h - 118);

                                final isTarget = letter == widget.spec.targetLetter;
                                final isWrong = _triedWrong.contains(letter);
                                final isPoppedTarget = _popped && isTarget;

                                return Positioned(
                                  left: left,
                                  top: top,
                                  child: GestureDetector(
                                    onTap: () => _tapBalloon(letter),
                                    child: AnimatedScale(
                                      scale: isPoppedTarget ? 0.0 : (isWrong ? 0.88 : 1.0),
                                      duration: const Duration(milliseconds: 220),
                                      child: _BalloonWidget(
                                        letter: letter,
                                        color: isWrong
                                            ? Colors.grey.shade400
                                            : PpsTheme.colorForLetter(letter),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
          ),
        ),
        ConfettiBurst(active: _popped),
      ],
    );
  }
}

class _BalloonWidget extends StatelessWidget {
  final String letter;
  final Color color;

  const _BalloonWidget({required this.letter, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      height: 114,
      child: Column(
        children: [
          Container(
            width: 86,
            height: 92,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.35, -0.4),
                radius: 0.85,
                colors: [
                  Color.lerp(color, Colors.white, 0.45) ?? color,
                  color,
                ],
              ),
              borderRadius: const BorderRadius.all(Radius.elliptical(86, 94)),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x28000000),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              letter,
              style: PpsTheme.letterStyle(size: 46, color: PpsTheme.white),
            ),
          ),
          // Balloon knot & short string
          Container(
            width: 12,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Container(
            width: 2.5,
            height: 14,
            color: Colors.brown.shade400,
          ),
        ],
      ),
    );
  }
}
