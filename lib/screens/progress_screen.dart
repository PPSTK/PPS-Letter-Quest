import 'package:flutter/material.dart';

import '../models/alphabet_data.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/pps_theme.dart';
import '../widgets/pps_scroll_view.dart';
import 'letter_intro_screen.dart';

/// Screen 9: Child-friendly visual progress screen showing A-Z recognition stars,
/// letters needing extra practice, and unlocked badges.
class ProgressScreen extends StatelessWidget {
  final AppStateController state;

  const ProgressScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final profile = state.activeProfile;
        final practiceList = profile.lettersNeedingPractice;

        return Scaffold(
          appBar: AppBar(title: const Text('My Progress')),
          body: SafeArea(
            child: PpsScrollShell(
              builder: (context, scrollController) => ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                children: [
                // Summary Banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [PpsTheme.maroon, PpsTheme.maroonDark],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: PpsTheme.goldBright, width: 3),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatBubble(
                            icon: Icons.abc_rounded,
                            value: '${profile.recognisedCount}/26',
                            label: 'Letters',
                          ),
                          _StatBubble(
                            icon: Icons.star_rounded,
                            value: '${profile.totalStars}',
                            label: 'Stars',
                          ),
                          _StatBubble(
                            icon: Icons.check_circle_rounded,
                            value: '${profile.activitiesCompleted}',
                            label: 'Games',
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: profile.overallProgress,
                          minHeight: 12,
                          backgroundColor: Colors.white24,
                          color: PpsTheme.goldBright,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Letters needing extra practice
                if (practiceList.isNotEmpty) ...[
                  const Text(
                    'Let\'s Practice Together',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: PpsTheme.maroon,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: practiceList.map((l) {
                      return ActionChip(
                        avatar: const Icon(Icons.play_arrow_rounded, color: PpsTheme.maroon),
                        label: Text(
                          'Practice $l',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        backgroundColor: PpsTheme.goldSoft,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => LetterIntroScreen(
                                state: state,
                                singleLetter: l,
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                ],

                // A-Z Star Board
                const Text(
                  'A–Z Star Board',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: PpsTheme.maroon,
                  ),
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: kAlphabet.length,
                  itemBuilder: (context, index) {
                    final letter = kAlphabet[index];
                    final rec = profile.mastery[letter];
                    final mastered = rec?.isRecognised ?? false;
                    final introduced = rec?.introduced ?? false;
                    final needs = rec?.needsPractice ?? false;

                    final bg = mastered
                        ? PpsTheme.mint
                        : needs
                            ? PpsTheme.sunny
                            : introduced
                                ? PpsTheme.goldSoft
                                : Colors.grey.shade200;

                    return GestureDetector(
                      onTap: () => AudioService.instance.playLetterName(letter),
                      child: Container(
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: mastered ? PpsTheme.goldBright : Colors.black12,
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          letter,
                          style: PpsTheme.letterStyle(
                            size: 22,
                            color: (mastered || needs) ? PpsTheme.white : PpsTheme.ink,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Badges Showcase
                const Text(
                  'My Badges',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: PpsTheme.maroon,
                  ),
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.9,
                  ),
                  itemCount: kBadgeCatalog.length,
                  itemBuilder: (context, index) {
                    final badge = kBadgeCatalog[index];
                    final unlocked = profile.unlockedBadges.contains(badge.id);

                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: unlocked ? PpsTheme.white : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: unlocked ? badge.color : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            badge.icon,
                            color: unlocked ? badge.color : Colors.grey.shade400,
                            size: 30,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  badge.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: unlocked ? PpsTheme.ink : Colors.grey.shade500,
                                  ),
                                ),
                                Text(
                                  badge.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11, color: PpsTheme.mutedInk),
                                ),
                              ],
                            ),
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
        );
      },
    );
  }
}

class _StatBubble extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatBubble({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: PpsTheme.goldBright, size: 30),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: PpsTheme.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: PpsTheme.goldSoft,
          ),
        ),
      ],
    );
  }
}
