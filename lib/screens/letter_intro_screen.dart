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

/// Interactive letter introduction card before launching mini-game rounds.
/// Uses very large, clear capital letter displays and automatic voice pronunciation.
class LetterIntroScreen extends StatefulWidget {
  final AppStateController state;
  final LearningStage? stage;
  final String? singleLetter;

  const LetterIntroScreen({
    super.key,
    required this.state,
    this.stage,
    this.singleLetter,
  });

  @override
  State<LetterIntroScreen> createState() => _LetterIntroScreenState();
}

class _LetterIntroScreenState extends State<LetterIntroScreen> {
  int _index = 0;

  List<String> get _letters =>
      widget.stage?.letters ?? [widget.singleLetter ?? 'A'];

  String get _currentLetter => _letters[_index];

  @override
  void initState() {
    super.initState();
    _announceCurrent();
  }

  void _announceCurrent() {
    final l = _currentLetter;
    widget.state.markLetterIntroduced(l);
    AudioService.instance.playLetterIntro(l);
  }

  void _nextOrStart() {
    if (_index + 1 < _letters.length) {
      setState(() => _index += 1);
      _announceCurrent();
    } else {
      _startActivities();
    }
  }

  void _startActivities() {
    final engine = LearningEngine();
    if (widget.stage != null) {
      final stage = widget.stage!;
      final rounds = engine.buildSequentialStageSession(
        stage: stage,
        profile: widget.state.activeProfile,
        roundCount: 6,
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => GameSessionScreen(
            state: widget.state,
            rounds: rounds,
            isSequential: true,
            stage: stage,
            sessionTitle: stage.title,
          ),
        ),
      );
    } else {
      final letter = widget.singleLetter ?? 'A';
      final games = MiniGameType.values;
      final rounds = List.generate(games.length, (i) {
        return engine
            .buildFreePracticeSession(
              gameType: games[i],
              fixedLetter: letter,
              profile: widget.state.activeProfile,
              roundCount: 1,
            )
            .first;
      });
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => GameSessionScreen(
            state: widget.state,
            rounds: rounds,
            isSequential: false,
            sessionTitle: 'Practice Letter $letter',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final letter = _currentLetter;
    final info = kLetterCatalog[letter];
    final color = PpsTheme.colorForLetter(letter);
    final isLast = _index + 1 >= _letters.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.stage?.title ?? 'Meet Letter $letter'),
      ),
      body: SafeArea(
        child: PpsScrollShell(
          builder: (context, scrollController) => SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  children: [
                    RoundProgressPips(total: _letters.length, current: _index),
                    const SizedBox(height: 12),

                    PpsMascot(
                      size: 68,
                      mood: MascotMood.happy,
                      message: 'Tap the big letter to hear its name!',
                    ),
                    const SizedBox(height: 14),

                    GestureDetector(
                      onTap: () => AudioService.instance.playLetterName(letter),
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxWidth: 300),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                        decoration: BoxDecoration(
                          color: PpsTheme.white,
                          borderRadius: BorderRadius.circular(36),
                          border: Border.all(color: PpsTheme.goldBright, width: 4),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x22000000),
                              blurRadius: 16,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              letter,
                              style: PpsTheme.letterStyle(size: 120, color: color),
                            ),
                            if (info != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                '${info.emoji}  ${info.sampleWord}',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: PpsTheme.maroon,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    RepeatAudioButton(
                      onTap: () => AudioService.instance.playLetterName(letter),
                      label: 'Say "$letter"',
                    ),
                    const SizedBox(height: 16),

                    PpsBigButton(
                      label: isLast ? "Let's Play!" : 'Next Letter',
                      subtitle: isLast
                          ? 'Start fun recognition mini-games'
                          : 'Meet ${_letters[_index + 1]}',
                      icon: isLast ? Icons.play_arrow_rounded : Icons.arrow_forward_rounded,
                      color: PpsTheme.maroon,
                      textColor: PpsTheme.goldBright,
                      onTap: _nextOrStart,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
