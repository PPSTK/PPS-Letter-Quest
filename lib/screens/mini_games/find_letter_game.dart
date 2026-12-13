import 'package:flutter/material.dart';

import '../../engine/learning_engine.dart';
import '../../services/audio_service.dart';
import '../../theme/pps_theme.dart';
import '../../widgets/pps_mascot.dart';
import '../../widgets/pps_scroll_view.dart';
import '../../widgets/pps_widgets.dart';

/// Mini-Game 1: Find the Letter.
/// Shows a prominent target capital letter and asks the child to tap the matching
/// letter among 2, 3, 4, 6, or 8 choices.
class FindLetterGame extends StatefulWidget {
  final GameRoundSpec spec;
  final void Function(bool correctOnFirstTry) onRoundComplete;

  const FindLetterGame({
    super.key,
    required this.spec,
    required this.onRoundComplete,
  });

  @override
  State<FindLetterGame> createState() => _FindLetterGameState();
}

class _FindLetterGameState extends State<FindLetterGame> {
  final Set<String> _triedWrong = {};
  bool _completed = false;
  String _feedback = 'Tap the matching letter!';
  MascotMood _mood = MascotMood.happy;

  @override
  void initState() {
    super.initState();
    _playPrompt();
  }

  @override
  void didUpdateWidget(covariant FindLetterGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spec != widget.spec) {
      _triedWrong.clear();
      _completed = false;
      _feedback = 'Tap the matching letter!';
      _mood = MascotMood.happy;
      _playPrompt();
    }
  }

  void _playPrompt() {
    AudioService.instance.playFindPrompt(widget.spec.targetLetter);
  }

  void _handleTap(String choice) {
    if (_completed) return;

    if (choice == widget.spec.targetLetter) {
      final firstTry = _triedWrong.isEmpty;
      setState(() {
        _completed = true;
        _mood = MascotMood.cheering;
        _feedback = 'You found ${widget.spec.targetLetter}! Great job!';
      });
      AudioService.instance.playChimeSfx();
      AudioService.instance.playPraise();
      Future<void>.delayed(const Duration(milliseconds: 950), () {
        if (mounted) widget.onRoundComplete(firstTry);
      });
    } else {
      setState(() {
        _triedWrong.add(choice);
        _mood = MascotMood.encouraging;
        _feedback = 'That is $choice. Try again! Find ${widget.spec.targetLetter}.';
      });
      AudioService.instance.playSoftTrySfx();
      AudioService.instance.playTryAgain();
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.spec.options;
    final crossAxisCount = options.length <= 2
        ? 2
        : options.length <= 4
            ? 2
            : options.length <= 6
                ? 3
                : 4;

    return Stack(
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
            children: [
              // Prominent Target Letter Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: PpsTheme.white,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: PpsTheme.goldBright, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x16000000),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => AudioService.instance.playLetterName(widget.spec.targetLetter),
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: PpsTheme.maroon,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: PpsTheme.goldBright, width: 3),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          widget.spec.targetLetter,
                          style: PpsTheme.letterStyle(
                            size: 54,
                            color: PpsTheme.goldBright,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Find the letter ${widget.spec.targetLetter}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: PpsTheme.maroon,
                            ),
                          ),
                          const SizedBox(height: 8),
                          RepeatAudioButton(
                            onTap: _playPrompt,
                            label: 'Hear Again',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Mascot encouragement
              PpsMascot(
                size: 62,
                mood: _mood,
                message: _feedback,
              ),
              const SizedBox(height: 14),

              // Choice cards grid — dynamically sized & scrollable if viewport is very short
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final rows = (options.length / crossAxisCount).ceil().clamp(1, 4);
                    final cellW = (constraints.maxWidth - (crossAxisCount - 1) * 14) / crossAxisCount;
                    final cellH = (constraints.maxHeight - (rows - 1) * 14) / rows;
                    final aspect = (cellW / cellH.clamp(68.0, 260.0)).clamp(0.75, 4.5);

                    return PpsScrollShell(
                      enableKeyboard: false,
                      builder: (context, scrollController) => GridView.builder(
                        controller: scrollController,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: aspect,
                        ),
                        itemCount: options.length,
                        itemBuilder: (context, index) {
                        final letter = options[index];
                        final isTarget = letter == widget.spec.targetLetter;
                        final isWrong = _triedWrong.contains(letter);
                        final showSuccess = _completed && isTarget;
                        final showHintPulse =
                            _triedWrong.length >= 2 && isTarget && !_completed;
                        final baseColor = PpsTheme.colorForLetter(letter);

                        return AnimatedScale(
                          scale: showSuccess ? 1.07 : (isWrong ? 0.94 : 1.0),
                          duration: const Duration(milliseconds: 200),
                          child: Material(
                            color: showSuccess
                                ? PpsTheme.mint
                                : isWrong
                                    ? Colors.grey.shade200
                                    : PpsTheme.white,
                            borderRadius: BorderRadius.circular(24),
                            elevation: isWrong ? 1 : 5,
                            child: InkWell(
                              onTap: () => _handleTap(letter),
                              borderRadius: BorderRadius.circular(24),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: showSuccess || showHintPulse
                                        ? PpsTheme.goldBright
                                        : isWrong
                                            ? Colors.grey.shade400
                                            : baseColor.withValues(alpha: 0.65),
                                    width: showHintPulse || showSuccess ? 4 : 3,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  letter,
                                  style: PpsTheme.letterStyle(
                                    size: options.length <= 4 ? 58 : 42,
                                    color: showSuccess
                                        ? PpsTheme.white
                                        : isWrong
                                            ? Colors.grey.shade500
                                            : baseColor,
                                  ),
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
