import 'package:flutter/material.dart';

import '../../engine/learning_engine.dart';
import '../../services/audio_service.dart';
import '../../theme/pps_theme.dart';
import '../../widgets/pps_mascot.dart';
import '../../widgets/pps_scroll_view.dart';
import '../../widgets/pps_widgets.dart';

/// Mini-Game 2: Letter Matching.
/// Displays a capital letter card on top and invites the child to tap its
/// matching twin card. At advanced tiers, introduces standard non-distorted
/// common font variations (sans-serif, serif, monospace).
class LetterMatchingGame extends StatefulWidget {
  final GameRoundSpec spec;
  final void Function(bool correctOnFirstTry) onRoundComplete;

  const LetterMatchingGame({
    super.key,
    required this.spec,
    required this.onRoundComplete,
  });

  @override
  State<LetterMatchingGame> createState() => _LetterMatchingGameState();
}

class _LetterMatchingGameState extends State<LetterMatchingGame> {
  final Set<String> _triedWrong = {};
  bool _completed = false;
  MascotMood _mood = MascotMood.happy;
  String _message = 'Find the matching twin letter!';

  @override
  void initState() {
    super.initState();
    _playPrompt();
  }

  @override
  void didUpdateWidget(covariant LetterMatchingGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spec != widget.spec) {
      _triedWrong.clear();
      _completed = false;
      _mood = MascotMood.happy;
      _message = 'Find the matching twin letter!';
      _playPrompt();
    }
  }

  void _playPrompt() {
    AudioService.instance.playMatchPrompt();
  }

  void _onCardTap(String letter) {
    if (_completed) return;
    if (letter == widget.spec.targetLetter) {
      final firstTry = _triedWrong.isEmpty;
      setState(() {
        _completed = true;
        _mood = MascotMood.cheering;
        _message = 'Perfect match! Both say ${widget.spec.targetLetter}!';
      });
      AudioService.instance.playChimeSfx();
      AudioService.instance.playPraise();
      Future<void>.delayed(const Duration(milliseconds: 950), () {
        if (mounted) widget.onRoundComplete(firstTry);
      });
    } else {
      setState(() {
        _triedWrong.add(letter);
        _mood = MascotMood.encouraging;
        _message = 'That is $letter. Look closely and try again!';
      });
      AudioService.instance.playSoftTrySfx();
      AudioService.instance.playTryAgain();
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.spec.options;
    final targetColor = PpsTheme.colorForLetter(widget.spec.targetLetter);
    final cols = options.length <= 2 ? 2 : (options.length <= 4 ? 2 : 3);

    return Stack(
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
            children: [
              // Target Twin Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [PpsTheme.maroon, PpsTheme.maroonDark],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: PpsTheme.goldBright, width: 3),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'MATCH THIS LETTER',
                          style: TextStyle(
                            color: PpsTheme.goldSoft,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            letterSpacing: 1.0,
                          ),
                        ),
                        RepeatAudioButton(
                          onTap: () => AudioService.instance.playLetterName(widget.spec.targetLetter),
                          label: 'Say ${widget.spec.targetLetter}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () => AudioService.instance.playLetterName(widget.spec.targetLetter),
                      child: Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          color: PpsTheme.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: PpsTheme.goldBright, width: 3),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          widget.spec.targetLetter,
                          style: PpsTheme.letterStyle(
                            size: 72,
                            color: targetColor,
                            fontVariant: 0,
                          ),
                        ),
                      ),
                    ),
                    if (widget.spec.useFontVariants) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'Font Explorer: Same letter, different print style!',
                        style: TextStyle(
                          color: PpsTheme.goldSoft,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              PpsMascot(size: 58, mood: _mood, message: _message),
              const SizedBox(height: 12),

              // Candidate Twin Cards — dynamically sized & scrollable if viewport is very short
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final rows = (options.length / cols).ceil().clamp(1, 3);
                    final cellW = (constraints.maxWidth - (cols - 1) * 14) / cols;
                    final cellH = (constraints.maxHeight - (rows - 1) * 14) / rows;
                    final aspect = (cellW / cellH.clamp(68.0, 260.0)).clamp(0.75, 4.5);

                    return PpsScrollShell(
                      enableKeyboard: false,
                      builder: (context, scrollController) => GridView.builder(
                        controller: scrollController,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: aspect,
                        ),
                        itemCount: options.length,
                        itemBuilder: (context, index) {
                        final letter = options[index];
                        final isMatch = letter == widget.spec.targetLetter;
                        final isWrong = _triedWrong.contains(letter);
                        final showSuccess = _completed && isMatch;
                        final fontVariant =
                            widget.spec.useFontVariants ? ((index % 2) + 1) : 0;

                        return Material(
                          color: showSuccess
                              ? PpsTheme.mint
                              : isWrong
                                  ? Colors.grey.shade200
                                  : PpsTheme.white,
                          borderRadius: BorderRadius.circular(24),
                          elevation: isWrong ? 1 : 5,
                          child: InkWell(
                            onTap: () => _onCardTap(letter),
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: showSuccess
                                      ? PpsTheme.goldBright
                                      : isWrong
                                          ? Colors.grey.shade400
                                          : PpsTheme.lavender.withValues(alpha: 0.55),
                                  width: 3,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                letter,
                                style: PpsTheme.letterStyle(
                                  size: options.length <= 4 ? 56 : 44,
                                  color: showSuccess
                                      ? PpsTheme.white
                                      : isWrong
                                          ? Colors.grey.shade500
                                          : PpsTheme.ink,
                                  fontVariant: fontVariant,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
          ),
        ),
        ConfettiBurst(active: _completed),
      ],
    );
  }
}
