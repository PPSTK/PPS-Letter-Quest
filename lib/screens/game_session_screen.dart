import 'package:flutter/material.dart';

import '../engine/learning_engine.dart';
import '../models/alphabet_data.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/pps_theme.dart';
import '../widgets/pps_widgets.dart';
import 'mini_games/find_letter_game.dart';
import 'mini_games/letter_detective_game.dart';
import 'mini_games/letter_matching_game.dart';
import 'mini_games/letter_sorting_game.dart';
import 'mini_games/pop_balloon_game.dart';
import 'results_screen.dart';

/// Screen 7: Hosts active mini-game rounds, tracks learning performance,
/// saves automatic checkpoints, and guards against accidental exits.
class GameSessionScreen extends StatefulWidget {
  final AppStateController state;
  final List<GameRoundSpec> rounds;
  final bool isSequential;
  final LearningStage? stage;
  final String sessionTitle;

  const GameSessionScreen({
    super.key,
    required this.state,
    required this.rounds,
    required this.isSequential,
    this.stage,
    required this.sessionTitle,
  });

  @override
  State<GameSessionScreen> createState() => _GameSessionScreenState();
}

class _GameSessionScreenState extends State<GameSessionScreen> {
  int _roundIndex = 0;
  int _firstTryCorrect = 0;

  @override
  void initState() {
    super.initState();
    if (widget.isSequential) {
      final saved = widget.state.activeProfile.currentStageRound;
      if (saved > 0 && saved < widget.rounds.length) {
        _roundIndex = saved;
      }
    }
  }

  Future<void> _onRoundComplete(bool correctOnFirstTry) async {
    final current = widget.rounds[_roundIndex];
    if (correctOnFirstTry) {
      _firstTryCorrect += 1;
    }

    await widget.state.recordLetterAttempt(
      letter: current.targetLetter,
      correctOnFirstTry: correctOnFirstTry,
    );

    if (_roundIndex + 1 < widget.rounds.length) {
      final next = _roundIndex + 1;
      if (widget.isSequential) {
        await widget.state.saveSequentialCheckpoint(next);
      }
      if (!mounted) return;
      setState(() => _roundIndex = next);
    } else {
      await _finishSession();
    }
  }

  Future<void> _finishSession() async {
    final total = widget.rounds.length;
    final accuracy = total == 0 ? 1.0 : _firstTryCorrect / total;
    final starsEarned = accuracy >= 0.85
        ? 3
        : accuracy >= 0.5
            ? 2
            : 1;

    final primary = widget.rounds.first;
    final newBadges = await widget.state.completeSession(
      isSequential: widget.isSequential,
      stageNumber: widget.stage?.stageNumber,
      primaryGame: primary.gameType,
      primaryLetter: primary.targetLetter,
      starsEarned: starsEarned,
      accuracy: accuracy,
    );

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          state: widget.state,
          starsEarned: starsEarned,
          firstTryCorrect: _firstTryCorrect,
          totalRounds: total,
          isSequential: widget.isSequential,
          completedStage: widget.stage,
          newBadges: newBadges,
          replayRounds: widget.rounds,
          sessionTitle: widget.sessionTitle,
        ),
      ),
    );
  }

  Future<bool> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Leave Activity?',
          style: TextStyle(fontWeight: FontWeight.w800, color: PpsTheme.maroon),
        ),
        content: const Text(
          'Your progress is saved automatically. Do you want to go back to the menu?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Playing', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: PpsTheme.maroon,
              foregroundColor: PpsTheme.goldBright,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.rounds[_roundIndex];
    final soundOn = widget.state.settings.soundEnabled;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final ok = await _confirmExit();
        if (ok && context.mounted) {
          AudioService.instance.stopVoice();
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.home_rounded, size: 28),
            tooltip: 'Back to Menu',
            onPressed: () async {
              final ok = await _confirmExit();
              if (ok && context.mounted) {
                AudioService.instance.stopVoice();
                Navigator.of(context).pop();
              }
            },
          ),
          title: Text(spec.gameType.title),
          actions: [
            IconButton(
              icon: Icon(
                soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                color: PpsTheme.goldBright,
              ),
              onPressed: () => setState(() {
                widget.state.toggleSound();
              }),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.sessionTitle,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: PpsTheme.mutedInk,
                      ),
                    ),
                    Text(
                      '${_roundIndex + 1} / ${widget.rounds.length}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: PpsTheme.maroon,
                      ),
                    ),
                  ],
                ),
              ),
              RoundProgressPips(total: widget.rounds.length, current: _roundIndex),
              const SizedBox(height: 6),
              Expanded(child: _buildMiniGame(spec)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniGame(GameRoundSpec spec) {
    final key = ValueKey('round_${_roundIndex}_${spec.gameType.name}_${spec.targetLetter}');
    switch (spec.gameType) {
      case MiniGameType.findLetter:
        return FindLetterGame(key: key, spec: spec, onRoundComplete: _onRoundComplete);
      case MiniGameType.letterMatching:
        return LetterMatchingGame(key: key, spec: spec, onRoundComplete: _onRoundComplete);
      case MiniGameType.letterDetective:
        return LetterDetectiveGame(key: key, spec: spec, onRoundComplete: _onRoundComplete);
      case MiniGameType.popBalloon:
        return PopBalloonGame(key: key, spec: spec, onRoundComplete: _onRoundComplete);
      case MiniGameType.letterSorting:
        return LetterSortingGame(key: key, spec: spec, onRoundComplete: _onRoundComplete);
    }
  }
}
