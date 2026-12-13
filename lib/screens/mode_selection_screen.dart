import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/pps_theme.dart';
import '../widgets/pps_mascot.dart';
import '../widgets/pps_scroll_view.dart';
import '../widgets/pps_widgets.dart';
import 'alphabet_selection_screen.dart';
import 'mini_game_selection_screen.dart';
import 'stage_selection_screen.dart';

/// Screen 3: Mode Selection (Mode A: Sequential Learning vs Mode B: Free Practice).
class ModeSelectionScreen extends StatelessWidget {
  final AppStateController state;

  const ModeSelectionScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Learning Mode')),
      body: SafeArea(
        child: PpsScrollShell(
          builder: (context, scrollController) => SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(18),
            child: Column(
            children: [
              const PpsMascot(
                size: 80,
                mood: MascotMood.happy,
                message: 'How would you like to play today?',
              ),
              const SizedBox(height: 20),

              // Mode A: Sequential Learning
              _ModeCard(
                badge: 'MODE A · STEP BY STEP',
                title: 'Sequential Learning',
                description:
                    'Start from letter A and unlock new stages as you master each group of letters!',
                icon: Icons.route_rounded,
                color: PpsTheme.maroon,
                accentColor: PpsTheme.goldBright,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => StageSelectionScreen(state: state),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),

              // Mode B: Free Practice
              _ModeCard(
                badge: 'MODE B · ALL 26 LETTERS',
                title: 'Free Practice',
                description:
                    'Pick any capital letter from A to Z and play your favourite activities freely!',
                icon: Icons.grid_view_rounded,
                color: PpsTheme.mint,
                accentColor: PpsTheme.white,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AlphabetSelectionScreen(state: state),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),

              PpsBigButton(
                label: 'Jump to Mini-Games',
                subtitle: 'Choose Find, Match, Detective, Pop, or Sorting',
                icon: Icons.games_rounded,
                color: PpsTheme.sunny,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MiniGameSelectionScreen(state: state),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final String badge;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final Color accentColor;
  final VoidCallback onTap;

  const _ModeCard({
    required this.badge,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PpsTheme.white,
      borderRadius: BorderRadius.circular(28),
      elevation: 5,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: color, width: 3),
          ),
          child: Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(icon, color: accentColor, size: 38),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: color,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: PpsTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: PpsTheme.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
