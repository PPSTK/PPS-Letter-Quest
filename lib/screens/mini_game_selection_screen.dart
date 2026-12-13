import 'package:flutter/material.dart';

import '../engine/learning_engine.dart';
import '../models/alphabet_data.dart';
import '../services/storage_service.dart';
import '../theme/pps_theme.dart';
import '../widgets/pps_scroll_view.dart';
import 'game_session_screen.dart';

/// Screen 6: Mini-Game Selection (Screen 6).
/// Lets children or parents pick any of the 5 mini-games directly, either for a
/// selected letter or across the full A-Z alphabet.
class MiniGameSelectionScreen extends StatefulWidget {
  final AppStateController state;
  final String? fixedLetter;

  const MiniGameSelectionScreen({
    super.key,
    required this.state,
    this.fixedLetter,
  });

  @override
  State<MiniGameSelectionScreen> createState() => _MiniGameSelectionScreenState();
}

class _MiniGameSelectionScreenState extends State<MiniGameSelectionScreen> {
  DetectiveEnvironment _selectedScene = DetectiveEnvironment.alphabetGarden;

  void _launchGame(MiniGameType gameType) {
    final engine = LearningEngine();
    final rounds = engine.buildFreePracticeSession(
      gameType: gameType,
      fixedLetter: widget.fixedLetter,
      profile: widget.state.activeProfile,
      preferredScene: gameType == MiniGameType.letterDetective ? _selectedScene : null,
      roundCount: 5,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameSessionScreen(
          state: widget.state,
          rounds: rounds,
          isSequential: false,
          sessionTitle: widget.fixedLetter != null
              ? '${gameType.title} · ${widget.fixedLetter}'
              : gameType.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.fixedLetter != null
              ? 'Games for Letter ${widget.fixedLetter}'
              : 'Choose a Mini-Game',
        ),
      ),
      body: SafeArea(
        child: PpsScrollShell(
          builder: (context, scrollController) => ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(16),
            children: [
            // Environment selector chip bar for Letter Detective
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: PpsTheme.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: PpsTheme.gold, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detective Scene Theme:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: PpsTheme.maroon,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: DetectiveEnvironment.values.map((env) {
                        final selected = env == _selectedScene;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(env.label),
                            selected: selected,
                            selectedColor: PpsTheme.maroon,
                            checkmarkColor: PpsTheme.goldBright,
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: selected ? PpsTheme.goldBright : PpsTheme.ink,
                            ),
                            onSelected: (_) => setState(() => _selectedScene = env),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            for (final game in MiniGameType.values)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                child: Material(
                  color: PpsTheme.white,
                  borderRadius: BorderRadius.circular(24),
                  elevation: 4,
                  child: InkWell(
                    onTap: () => _launchGame(game),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: game.accentColor, width: 2.5),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: game.accentColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(game.icon, color: PpsTheme.white, size: 34),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  game.title,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                    color: PpsTheme.ink,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  game.subtitle,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: PpsTheme.mutedInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.play_circle_fill_rounded,
                              color: game.accentColor, size: 36),
                        ],
                      ),
                    ),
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
