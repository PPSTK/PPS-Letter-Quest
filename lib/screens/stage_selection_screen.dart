import 'package:flutter/material.dart';

import '../models/alphabet_data.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/pps_theme.dart';
import '../widgets/pps_scroll_view.dart';
import 'letter_intro_screen.dart';

/// Screen 5: Learning Stage Selection (Mode A: Sequential Learning A-Z).
/// Shows all 9 progressive stages, unlocked states, stars earned, and resume indicator.
class StageSelectionScreen extends StatelessWidget {
  final AppStateController state;

  const StageSelectionScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final profile = state.activeProfile;
        return Scaffold(
          appBar: AppBar(title: const Text('Learning Adventure')),
          body: SafeArea(
            child: PpsScrollShell(
              builder: (context, scrollController) => ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: kLearningStages.length,
                itemBuilder: (context, index) {
                final stage = kLearningStages[index];
                final unlocked = index <= profile.unlockedStageIndex;
                final isCurrent = index == profile.unlockedStageIndex;
                final stars = profile.stageBestStars[stage.stageNumber.toString()] ?? 0;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Material(
                    color: unlocked ? PpsTheme.white : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(24),
                    elevation: unlocked ? 4 : 1,
                    child: InkWell(
                      onTap: () {
                        if (!unlocked) {
                          AudioService.instance.playSoftTrySfx();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Complete Stage ${stage.stageNumber - 1} first to unlock ${stage.letters.join(", ")}!',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => LetterIntroScreen(
                              state: state,
                              stage: stage,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isCurrent
                                ? PpsTheme.goldBright
                                : unlocked
                                    ? PpsTheme.maroon.withValues(alpha: 0.45)
                                    : Colors.grey.shade400,
                            width: isCurrent ? 3.5 : 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: unlocked ? PpsTheme.maroon : Colors.grey.shade400,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              alignment: Alignment.center,
                              child: unlocked
                                  ? Text(
                                      '${stage.stageNumber}',
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                        color: PpsTheme.goldBright,
                                      ),
                                    )
                                  : const Icon(Icons.lock_rounded, color: PpsTheme.white, size: 28),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          stage.title,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w900,
                                            color: unlocked ? PpsTheme.ink : Colors.grey.shade600,
                                          ),
                                        ),
                                      ),
                                      if (isCurrent)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: PpsTheme.goldBright,
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Text(
                                            'NEXT',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w900,
                                              color: PpsTheme.maroonDark,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    stage.subtitle,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: unlocked ? PpsTheme.mutedInk : Colors.grey.shade500,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: List.generate(3, (s) {
                                      return Icon(
                                        s < stars ? Icons.star_rounded : Icons.star_border_rounded,
                                        color: unlocked ? PpsTheme.goldBright : Colors.grey.shade400,
                                        size: 22,
                                      );
                                    }),
                                  ),
                                ],
                              ),
                            ),
                            if (unlocked)
                              const Icon(Icons.play_circle_fill_rounded,
                                  color: PpsTheme.maroon, size: 36),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            ),
          ),
        );
      },
    );
  }
}
