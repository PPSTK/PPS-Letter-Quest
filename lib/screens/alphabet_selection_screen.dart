import 'package:flutter/material.dart';

import '../models/alphabet_data.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/pps_theme.dart';
import '../widgets/pps_scroll_view.dart';
import 'letter_intro_screen.dart';
import 'mini_game_selection_screen.dart';

/// Screen 4: Free Practice Alphabet Selection (all 26 capital letters A-Z
/// immediately accessible with zero sequential restrictions).
class AlphabetSelectionScreen extends StatelessWidget {
  final AppStateController state;

  const AlphabetSelectionScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final profile = state.activeProfile;
        return Scaffold(
          appBar: AppBar(title: const Text('Free Practice: A–Z')),
          body: SafeArea(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: PpsTheme.goldSoft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: PpsTheme.gold, width: 2),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.touch_app_rounded, color: PpsTheme.maroon),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Tap any letter to hear it and choose a fun activity!',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: PpsTheme.maroonDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 900
                          ? 7
                          : constraints.maxWidth >= 600
                              ? 6
                              : 4;
                      return PpsScrollShell(
                        builder: (context, scrollController) => GridView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.all(16),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.96,
                          ),
                          itemCount: kAlphabet.length,
                          itemBuilder: (context, index) {
                      final letter = kAlphabet[index];
                      final mastery = profile.mastery[letter];
                      final recognised = mastery?.isRecognised ?? false;
                      final needsPractice = mastery?.needsPractice ?? false;
                      final color = PpsTheme.colorForLetter(letter);

                      return Material(
                        color: PpsTheme.white,
                        borderRadius: BorderRadius.circular(20),
                        elevation: 4,
                        child: InkWell(
                          onTap: () {
                            AudioService.instance.playLetterName(letter);
                            _showLetterOptionsSheet(context, letter);
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: color, width: 2.5),
                            ),
                            child: Stack(
                              children: [
                                Center(
                                  child: Text(
                                    letter,
                                    style: PpsTheme.letterStyle(size: 38, color: color),
                                  ),
                                ),
                                if (recognised)
                                  const Positioned(
                                    top: 4,
                                    right: 4,
                                    child: Icon(Icons.star_rounded,
                                        color: PpsTheme.goldBright, size: 18),
                                  )
                                else if (needsPractice)
                                  const Positioned(
                                    top: 4,
                                    right: 4,
                                    child: Icon(Icons.refresh_rounded,
                                        color: PpsTheme.sunny, size: 16),
                                  ),
                              ],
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
        );
      },
    );
  }

  void _showLetterOptionsSheet(BuildContext context, String letter) {
    final info = kLetterCatalog[letter];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: PpsTheme.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: PpsTheme.maroon,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: PpsTheme.goldBright, width: 3),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      letter,
                      style: PpsTheme.letterStyle(size: 46, color: PpsTheme.goldBright),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Capital Letter $letter',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: PpsTheme.maroon,
                          ),
                        ),
                        if (info != null)
                          Text(
                            '${info.emoji}  $letter for ${info.sampleWord}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: PpsTheme.mutedInk,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton.filled(
                    onPressed: () => AudioService.instance.playLetterName(letter),
                    style: IconButton.styleFrom(backgroundColor: PpsTheme.goldBright),
                    icon: const Icon(Icons.volume_up_rounded, color: PpsTheme.maroonDark),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PpsTheme.maroon,
                    foregroundColor: PpsTheme.goldBright,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LetterIntroScreen(
                          state: state,
                          singleLetter: letter,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.school_rounded, size: 24),
                  label: const Text(
                    'Learn & Play Mix',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PpsTheme.maroon,
                    side: const BorderSide(color: PpsTheme.maroon, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MiniGameSelectionScreen(
                          state: state,
                          fixedLetter: letter,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.games_rounded),
                  label: Text(
                    'Pick a Mini-Game for $letter',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
