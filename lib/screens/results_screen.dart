import 'package:flutter/material.dart';

import '../engine/learning_engine.dart';
import '../models/alphabet_data.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/pps_theme.dart';
import '../widgets/pps_mascot.dart';
import '../widgets/pps_scroll_view.dart';
import '../widgets/pps_widgets.dart';
import 'game_session_screen.dart';
import 'letter_intro_screen.dart';

/// Screen 8: Results & Rewards screen celebrating effort with stars, badges,
/// mascot cheering, and simple one-tap next actions.
class ResultsScreen extends StatefulWidget {
  final AppStateController state;
  final int starsEarned;
  final int firstTryCorrect;
  final int totalRounds;
  final bool isSequential;
  final LearningStage? completedStage;
  final List<BadgeDefinition> newBadges;
  final List<GameRoundSpec> replayRounds;
  final String sessionTitle;

  const ResultsScreen({
    super.key,
    required this.state,
    required this.starsEarned,
    required this.firstTryCorrect,
    required this.totalRounds,
    required this.isSequential,
    required this.completedStage,
    required this.newBadges,
    required this.replayRounds,
    required this.sessionTitle,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  @override
  void initState() {
    super.initState();
    AudioService.instance.playCelebrateSfx();
    if (widget.completedStage?.stageNumber == kLearningStages.length) {
      AudioService.instance.playAzComplete();
    } else {
      AudioService.instance.playStageComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final nextStageIdx = widget.completedStage != null
        ? widget.completedStage!.stageNumber
        : -1;
    final hasNextStage = widget.isSequential &&
        nextStageIdx > 0 &&
        nextStageIdx < kLearningStages.length &&
        widget.state.activeProfile.unlockedStageIndex >= nextStageIdx;

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: PpsScrollShell(
              builder: (context, scrollController) => SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(20),
                child: Column(
                children: [
                  const SizedBox(height: 12),
                  const Text(
                    'Wonderful Work!',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: PpsTheme.maroon,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.sessionTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: PpsTheme.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Stars Showcase
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      final earned = i < widget.starsEarned;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          earned ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: i == 1 ? 74 : 58,
                          color: earned ? PpsTheme.goldBright : Colors.grey.shade400,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),

                  PpsMascot(
                    size: 100,
                    mood: MascotMood.cheering,
                    message:
                        'You got ${widget.firstTryCorrect} out of ${widget.totalRounds} on the first try! Keep learning!',
                  ),
                  const SizedBox(height: 18),

                  if (widget.newBadges.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: PpsTheme.goldSoft,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: PpsTheme.goldBright, width: 2.5),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'NEW BADGE UNLOCKED!',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: PpsTheme.maroon,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final badge in widget.newBadges)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(badge.icon, color: badge.color, size: 30),
                                const SizedBox(width: 8),
                                Text(
                                  badge.title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: PpsTheme.ink,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],

                  if (hasNextStage) ...[
                    PpsBigButton(
                      label: 'Next Stage: ${kLearningStages[nextStageIdx].letters.join(", ")}',
                      subtitle: kLearningStages[nextStageIdx].subtitle,
                      icon: Icons.arrow_forward_rounded,
                      color: PpsTheme.mint,
                      onTap: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => LetterIntroScreen(
                              state: widget.state,
                              stage: kLearningStages[nextStageIdx],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                  ],

                  PpsBigButton(
                    label: 'Play Again',
                    subtitle: 'Practice these letters one more time',
                    icon: Icons.replay_rounded,
                    color: PpsTheme.sky,
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => GameSessionScreen(
                            state: widget.state,
                            rounds: widget.replayRounds,
                            isSequential: widget.isSequential,
                            stage: widget.completedStage,
                            sessionTitle: widget.sessionTitle,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  PpsBigButton(
                    label: 'Main Menu',
                    subtitle: 'Return to home screen',
                    icon: Icons.home_rounded,
                    color: PpsTheme.maroon,
                    textColor: PpsTheme.goldBright,
                    onTap: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                  ),
                ],
              ),
            ),
            ),
          ),
          const ConfettiBurst(active: true),
        ],
      ),
    );
  }
}
