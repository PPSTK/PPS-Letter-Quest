import 'package:flutter/material.dart';

import '../../engine/learning_engine.dart';
import '../../models/alphabet_data.dart';
import '../../services/audio_service.dart';
import '../../theme/pps_theme.dart';
import '../../widgets/detective_scenes.dart';
import '../../widgets/pps_widgets.dart';

/// Mini-Game 3: Letter Detective.
/// Scatters clear, well-contrasted capital letters across a colourful cartoon scene
/// and invites the child to spot and tap the target letter.
class LetterDetectiveGame extends StatefulWidget {
  final GameRoundSpec spec;
  final void Function(bool correctOnFirstTry) onRoundComplete;

  const LetterDetectiveGame({
    super.key,
    required this.spec,
    required this.onRoundComplete,
  });

  @override
  State<LetterDetectiveGame> createState() => _LetterDetectiveGameState();
}

class _LetterDetectiveGameState extends State<LetterDetectiveGame> {
  final Set<String> _triedWrong = {};
  bool _found = false;
  String _hintText = 'Look around the picture and tap the target letter!';

  // Pre-validated safe, non-overlapping relative positions inside the scene.
  static const List<Offset> _safeAnchors = [
    Offset(0.18, 0.22),
    Offset(0.52, 0.19),
    Offset(0.80, 0.30),
    Offset(0.24, 0.48),
    Offset(0.60, 0.46),
    Offset(0.82, 0.62),
    Offset(0.20, 0.76),
    Offset(0.50, 0.78),
  ];

  @override
  void initState() {
    super.initState();
    _playPrompt();
  }

  @override
  void didUpdateWidget(covariant LetterDetectiveGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spec != widget.spec) {
      _triedWrong.clear();
      _found = false;
      _hintText = 'Look around the picture and tap the target letter!';
      _playPrompt();
    }
  }

  void _playPrompt() {
    AudioService.instance.playFindPrompt(widget.spec.targetLetter);
  }

  void _tapSpot(String letter) {
    if (_found) return;
    if (letter == widget.spec.targetLetter) {
      final firstTry = _triedWrong.isEmpty;
      setState(() {
        _found = true;
        _hintText = 'Awesome detective work! You found ${widget.spec.targetLetter}!';
      });
      AudioService.instance.playChimeSfx();
      AudioService.instance.playPraise();
      Future<void>.delayed(const Duration(milliseconds: 950), () {
        if (mounted) widget.onRoundComplete(firstTry);
      });
    } else {
      setState(() {
        _triedWrong.add(letter);
        _hintText = 'That is $letter. Keep looking for ${widget.spec.targetLetter}!';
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
              // Magnifying Glass Target Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: PpsTheme.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: PpsTheme.goldBright, width: 2.5),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: PpsTheme.mint.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                        border: Border.all(color: PpsTheme.mint, width: 3),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        widget.spec.targetLetter,
                        style: PpsTheme.letterStyle(size: 38, color: PpsTheme.maroon),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${widget.spec.scene.label} · Find ${widget.spec.targetLetter}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: PpsTheme.maroon,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _hintText,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: PpsTheme.mutedInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _playPrompt,
                      style: IconButton.styleFrom(backgroundColor: PpsTheme.goldBright),
                      icon: const Icon(Icons.volume_up_rounded, color: PpsTheme.maroonDark),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Illustrated Scene Canvas with Clearly Visible Letter Tokens
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: PpsTheme.maroon, width: 3),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        final h = constraints.maxHeight;
                        const tokenSize = 66.0;

                        return Stack(
                          children: [
                            DetectiveSceneBackdrop(environment: widget.spec.scene),
                            for (int i = 0; i < letters.length && i < _safeAnchors.length; i++)
                              Builder(
                                builder: (context) {
                                  final letter = letters[i];
                                  final anchor = _safeAnchors[i];
                                  final isTarget = letter == widget.spec.targetLetter;
                                  final isWrong = _triedWrong.contains(letter);
                                  final highlight = _found && isTarget;
                                  final hintGlow = _triedWrong.length >= 2 && isTarget && !_found;
                                  final left = (anchor.dx * w - tokenSize / 2)
                                      .clamp(10.0, w - tokenSize - 10.0);
                                  final top = (anchor.dy * h - tokenSize / 2)
                                      .clamp(10.0, h - tokenSize - 10.0);

                                  return Positioned(
                                    left: left,
                                    top: top,
                                    child: GestureDetector(
                                      onTap: () => _tapSpot(letter),
                                      child: AnimatedScale(
                                        scale: highlight ? 1.25 : (isWrong ? 0.85 : 1.0),
                                        duration: const Duration(milliseconds: 220),
                                        child: Container(
                                          width: tokenSize,
                                          height: tokenSize,
                                          decoration: BoxDecoration(
                                            color: highlight
                                                ? PpsTheme.mint
                                                : isWrong
                                                    ? Colors.white.withValues(alpha: 0.65)
                                                    : PpsTheme.white,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: highlight || hintGlow
                                                  ? PpsTheme.goldBright
                                                  : PpsTheme.colorForLetter(letter),
                                              width: highlight || hintGlow ? 4.5 : 3.5,
                                            ),
                                            boxShadow: const [
                                              BoxShadow(
                                                color: Color(0x33000000),
                                                blurRadius: 8,
                                                offset: Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            letter,
                                            style: PpsTheme.letterStyle(
                                              size: 38,
                                              color: highlight
                                                  ? PpsTheme.white
                                                  : isWrong
                                                      ? Colors.grey
                                                      : PpsTheme.colorForLetter(letter),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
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
        ConfettiBurst(active: _found),
      ],
    );
  }
}
