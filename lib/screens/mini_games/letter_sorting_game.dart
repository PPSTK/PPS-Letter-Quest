import 'package:flutter/material.dart';

import '../../engine/learning_engine.dart';
import '../../services/audio_service.dart';
import '../../theme/pps_theme.dart';
import '../../widgets/pps_mascot.dart';
import '../../widgets/pps_scroll_view.dart';
import '../../widgets/pps_widgets.dart';

/// Mini-Game 5: Letter Sorting.
/// Displays a collection basket and multiple capital letter tokens.
/// Supports BOTH tap-to-collect (for young children) and drag-and-drop into the basket.
class LetterSortingGame extends StatefulWidget {
  final GameRoundSpec spec;
  final void Function(bool correctOnFirstTry) onRoundComplete;

  const LetterSortingGame({
    super.key,
    required this.spec,
    required this.onRoundComplete,
  });

  @override
  State<LetterSortingGame> createState() => _LetterSortingGameState();
}

class _LetterSortingGameState extends State<LetterSortingGame> {
  final Set<int> _collectedIndices = {};
  final Set<int> _wrongIndices = {};
  bool _hadMistake = false;
  bool _completed = false;
  bool _hoveringBasket = false;
  MascotMood _mood = MascotMood.happy;
  String _message = 'Tap or drag every matching letter into the basket!';

  int get _totalTargets =>
      widget.spec.sortingTokens.where((l) => l == widget.spec.targetLetter).length;

  @override
  void initState() {
    super.initState();
    _playPrompt();
  }

  @override
  void didUpdateWidget(covariant LetterSortingGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spec != widget.spec) {
      _collectedIndices.clear();
      _wrongIndices.clear();
      _hadMistake = false;
      _completed = false;
      _hoveringBasket = false;
      _mood = MascotMood.happy;
      _message = 'Tap or drag every matching letter into the basket!';
      _playPrompt();
    }
  }

  void _playPrompt() {
    AudioService.instance.playCollectPrompt(widget.spec.targetLetter);
  }

  void _collectIndex(int idx) {
    if (_completed || _collectedIndices.contains(idx)) return;
    final letter = widget.spec.sortingTokens[idx];

    if (letter == widget.spec.targetLetter) {
      setState(() {
        _collectedIndices.add(idx);
        _mood = MascotMood.cheering;
        final left = _totalTargets - _collectedIndices.length;
        _message = left == 0
            ? 'All ${widget.spec.targetLetter}s collected! Wonderful!'
            : 'Great! $left more ${widget.spec.targetLetter} to find!';
      });
      AudioService.instance.playChimeSfx();

      if (_collectedIndices.length >= _totalTargets) {
        setState(() => _completed = true);
        AudioService.instance.playPraise();
        Future<void>.delayed(const Duration(milliseconds: 950), () {
          if (mounted) widget.onRoundComplete(!_hadMistake);
        });
      }
    } else {
      setState(() {
        _hadMistake = true;
        _wrongIndices.add(idx);
        _mood = MascotMood.encouraging;
        _message = 'That is $letter. Put only ${widget.spec.targetLetter} in the basket!';
      });
      AudioService.instance.playSoftTrySfx();
      AudioService.instance.playTryAgain();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = widget.spec.sortingTokens;
    final totalTargets = _totalTargets;

    return Stack(
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(
            children: [
              // Target Instruction Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: PpsTheme.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: PpsTheme.sunny, width: 2.5),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: PpsTheme.sunny.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: PpsTheme.sunny, width: 2.5),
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
                        'Collect all ${widget.spec.targetLetter}s!',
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
              const SizedBox(height: 10),

              // Letter Tokens Grid (Tap OR Drag) — dynamically sized & scrollable on short screens
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const cols = 3;
                    final rows = (tokens.length / cols).ceil().clamp(1, 4);
                    final cellW = (constraints.maxWidth - (cols - 1) * 12) / cols;
                    final cellH = (constraints.maxHeight - (rows - 1) * 12) / rows;
                    final aspect = (cellW / cellH.clamp(58.0, 200.0)).clamp(0.85, 4.5);

                    return PpsScrollShell(
                      enableKeyboard: false,
                      builder: (context, scrollController) => GridView.builder(
                        controller: scrollController,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: aspect,
                        ),
                        itemCount: tokens.length,
                        itemBuilder: (context, index) {
                        final letter = tokens[index];
                        final collected = _collectedIndices.contains(index);
                        final wrong = _wrongIndices.contains(index);

                        if (collected) {
                          return Container(
                            decoration: BoxDecoration(
                              color: PpsTheme.mint.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: PpsTheme.mint, width: 2),
                            ),
                            child: const Icon(Icons.check_circle_rounded,
                                color: PpsTheme.mint, size: 36),
                          );
                        }

                        final tile = _SortingTokenCard(
                          letter: letter,
                          isWrong: wrong,
                          onTap: () => _collectIndex(index),
                        );

                        return Draggable<int>(
                          data: index,
                          feedback: Material(
                            color: Colors.transparent,
                            child: SizedBox(
                              width: 92,
                              height: 82,
                              child: _SortingTokenCard(
                                letter: letter,
                                isWrong: false,
                                onTap: () {},
                              ),
                            ),
                          ),
                          childWhenDragging: Opacity(opacity: 0.35, child: tile),
                          child: tile,
                        );
                      },
                    ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),

              // Collection Basket (DragTarget + Visual Star Counter)
              DragTarget<int>(
                onWillAcceptWithDetails: (_) {
                  setState(() => _hoveringBasket = true);
                  return true;
                },
                onLeave: (_) => setState(() => _hoveringBasket = false),
                onAcceptWithDetails: (details) {
                  setState(() => _hoveringBasket = false);
                  _collectIndex(details.data);
                },
                builder: (context, candidateData, rejectedData) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _hoveringBasket
                            ? [PpsTheme.goldBright, PpsTheme.sunny]
                            : [PpsTheme.maroon, PpsTheme.maroonDark],
                      ),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: PpsTheme.goldBright, width: 3),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x28000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_basket_rounded,
                          size: 40,
                          color: _hoveringBasket ? PpsTheme.maroonDark : PpsTheme.goldBright,
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Letter ${widget.spec.targetLetter} Basket',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: _hoveringBasket ? PpsTheme.maroonDark : PpsTheme.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: List.generate(totalTargets, (i) {
                                final filled = i < _collectedIndices.length;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: Icon(
                                    filled ? Icons.star_rounded : Icons.star_outline_rounded,
                                    color: PpsTheme.goldBright,
                                    size: 26,
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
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

class _SortingTokenCard extends StatelessWidget {
  final String letter;
  final bool isWrong;
  final VoidCallback onTap;

  const _SortingTokenCard({
    required this.letter,
    required this.isWrong,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isWrong ? Colors.grey.shade400 : PpsTheme.colorForLetter(letter);
    return Material(
      color: isWrong ? Colors.grey.shade200 : PpsTheme.white,
      borderRadius: BorderRadius.circular(22),
      elevation: isWrong ? 1 : 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: color, width: 3),
          ),
          alignment: Alignment.center,
          child: Text(
            letter,
            style: PpsTheme.letterStyle(size: 46, color: color),
          ),
        ),
      ),
    );
  }
}
