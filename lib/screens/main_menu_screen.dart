import 'package:flutter/material.dart';

import '../models/alphabet_data.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/pps_theme.dart';
import '../widgets/pps_mascot.dart';
import '../widgets/pps_scroll_view.dart';
import '../widgets/pps_widgets.dart';
import 'letter_intro_screen.dart';
import 'mini_game_selection_screen.dart';
import 'mode_selection_screen.dart';
import 'progress_screen.dart';
import 'settings_screen.dart';

/// Screen 2: Main Menu with child-friendly icon-first controls, quick resume,
/// profile pill, and sound toggle.
class MainMenuScreen extends StatefulWidget {
  final AppStateController state;

  const MainMenuScreen({super.key, required this.state});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  @override
  void initState() {
    super.initState();
    AudioService.instance.playWelcome();
  }

  void _resumeSequential() {
    final profile = widget.state.activeProfile;
    final stage = kLearningStages[
        profile.unlockedStageIndex.clamp(0, kLearningStages.length - 1)];
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LetterIntroScreen(
          state: widget.state,
          stage: stage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final profile = widget.state.activeProfile;
        final soundOn = widget.state.settings.soundEnabled;

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [PpsTheme.cream, Color(0xFFFFF0D9)],
              ),
            ),
            child: SafeArea(
              child: PpsScrollShell(
                builder: (context, scrollController) => SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 860),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 680;
                          return Column(
                            children: [
                    // Top Bar: Profile Pill & Sound Toggle
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => SettingsScreen(state: widget.state),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: PpsTheme.white,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: PpsTheme.gold, width: 2),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(profile.avatarEmoji, style: const TextStyle(fontSize: 22)),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      profile.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: PpsTheme.maroon,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.star_rounded,
                                      color: PpsTheme.goldBright, size: 20),
                                  Text(
                                    '${profile.totalStars}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: PpsTheme.ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: () => widget.state.toggleSound(),
                          style: IconButton.styleFrom(
                            backgroundColor: soundOn ? PpsTheme.maroon : Colors.grey.shade400,
                            foregroundColor: PpsTheme.goldBright,
                            minimumSize: const Size(52, 52),
                          ),
                          icon: Icon(
                            soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                            size: 28,
                          ),
                          tooltip: soundOn ? 'Sound On' : 'Sound Off',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // PPS Brand Header Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [PpsTheme.maroon, PpsTheme.maroonDark],
                        ),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: PpsTheme.goldBright, width: 3),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x28000000),
                            blurRadius: 12,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: PpsTheme.cream,
                              shape: BoxShape.circle,
                            ),
                            child: const PpsLogoWidget(size: 72),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PPS Letter Quest',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: PpsTheme.goldBright,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'The Capital Letter Adventure',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: PpsTheme.white,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Prism Premier School',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: PpsTheme.goldSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Mascot Greeting
                    PpsMascot(
                      size: 68,
                      mood: MascotMood.happy,
                      message:
                          'Hi ${profile.name}! Let\'s learn capital letters A to Z!',
                    ),
                    const SizedBox(height: 12),

                    // Big Resume / Continue Learning Button
                    PpsBigButton(
                      label: 'Continue Adventure',
                      subtitle: 'Resume ${profile.resumeLabel}',
                      icon: Icons.play_arrow_rounded,
                      color: PpsTheme.maroon,
                      textColor: PpsTheme.goldBright,
                      height: 70,
                      onTap: _resumeSequential,
                    ),
                    const SizedBox(height: 10),

                    if (isWide)
                      Row(
                        children: [
                          Expanded(
                            child: PpsBigButton(
                              label: 'Learning Modes',
                              subtitle: 'Sequential or Free A–Z',
                              icon: Icons.map_rounded,
                              color: PpsTheme.sky,
                              textColor: PpsTheme.white,
                              height: 66,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ModeSelectionScreen(state: widget.state),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: PpsBigButton(
                              label: 'Mini-Games',
                              subtitle: 'Play all 5 letter games',
                              icon: Icons.games_rounded,
                              color: PpsTheme.sunny,
                              textColor: PpsTheme.white,
                              height: 66,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        MiniGameSelectionScreen(state: widget.state),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      )
                    else ...[
                      // Choose Game Mode
                      PpsBigButton(
                        label: 'Learning Modes',
                        subtitle: 'Sequential Path or Free A–Z Practice',
                        icon: Icons.map_rounded,
                        color: PpsTheme.sky,
                        textColor: PpsTheme.white,
                        height: 66,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ModeSelectionScreen(state: widget.state),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),

                      // Mini-Games Arcade
                      PpsBigButton(
                        label: 'Mini-Games',
                        subtitle: 'Play all 5 fun letter games',
                        icon: Icons.games_rounded,
                        color: PpsTheme.sunny,
                        textColor: PpsTheme.white,
                        height: 66,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MiniGameSelectionScreen(state: widget.state),
                            ),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 12),

                    // Bottom Grid: Progress & Settings
                    Row(
                      children: [
                        Expanded(
                          child: _SquareMenuCard(
                            label: 'My Progress',
                            icon: Icons.emoji_events_rounded,
                            color: PpsTheme.mint,
                            badgeText: '${profile.recognisedCount}/26',
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ProgressScreen(state: widget.state),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _SquareMenuCard(
                            label: 'Settings',
                            icon: Icons.settings_rounded,
                            color: PpsTheme.lavender,
                            badgeText: 'Parent',
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => SettingsScreen(state: widget.state),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SquareMenuCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final String badgeText;
  final VoidCallback onTap;

  const _SquareMenuCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.badgeText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PpsTheme.white,
      borderRadius: BorderRadius.circular(24),
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withValues(alpha: 0.65), width: 2.5),
          ),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: PpsTheme.ink,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
