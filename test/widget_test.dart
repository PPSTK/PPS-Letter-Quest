import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pps_letter_quest/engine/learning_engine.dart';
import 'package:pps_letter_quest/main.dart';
import 'package:pps_letter_quest/models/alphabet_data.dart';
import 'package:pps_letter_quest/models/player_profile.dart';
import 'package:pps_letter_quest/screens/alphabet_selection_screen.dart';
import 'package:pps_letter_quest/screens/main_menu_screen.dart';
import 'package:pps_letter_quest/screens/mini_games/find_letter_game.dart';
import 'package:pps_letter_quest/screens/mini_games/letter_detective_game.dart';
import 'package:pps_letter_quest/screens/mini_games/letter_matching_game.dart';
import 'package:pps_letter_quest/screens/mini_games/letter_sorting_game.dart';
import 'package:pps_letter_quest/screens/mini_games/pop_balloon_game.dart';
import 'package:pps_letter_quest/screens/stage_selection_screen.dart';
import 'package:pps_letter_quest/services/storage_service.dart';
import 'package:pps_letter_quest/theme/pps_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Alphabet & Curriculum Integrity', () {
    test('Contains all 26 English capital letters A-Z without omission or duplication', () {
      expect(kAlphabet.length, 26);
      expect(kAlphabet.toSet().length, 26);
      expect(kAlphabet.join(), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ');
      for (final ch in kAlphabet) {
        expect(kLetterCatalog.containsKey(ch), isTrue, reason: 'Missing catalog entry for $ch');
      }
    });

    test('Sequential stages cover all 26 letters in order with zero omissions or duplicates', () {
      final stageLetters = <String>[];
      for (final stage in kLearningStages) {
        stageLetters.addAll(stage.letters);
      }
      expect(stageLetters.length, 26);
      expect(stageLetters.toSet().length, 26);
      expect(stageLetters.join(), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ');
    });
  });

  group('Smart Learning Engine & Progression', () {
    test('Beginner rounds offer 2 choices and include target letter', () {
      final engine = LearningEngine();
      final round = engine.buildRound(
        gameType: MiniGameType.findLetter,
        targetLetter: 'A',
        tier: DifficultyTier.beginner,
        stageTier: EducationalStageTier.initialRecognition,
        scene: DetectiveEnvironment.alphabetGarden,
      );
      expect(round.options.length, 2);
      expect(round.options.contains('A'), isTrue);
    });

    test('Difficulty progression covers 2, 3, 4, 6, 8 choices for Find the Letter', () {
      final engine = LearningEngine();
      final expected = {
        DifficultyTier.beginner: 2,
        DifficultyTier.easy: 3,
        DifficultyTier.medium: 4,
        DifficultyTier.advanced: 6,
        DifficultyTier.challenge: 8,
      };
      for (final entry in expected.entries) {
        final round = engine.buildRound(
          gameType: MiniGameType.findLetter,
          targetLetter: 'B',
          tier: entry.key,
          stageTier: EducationalStageTier.visualDiscrimination,
          scene: DetectiveEnvironment.toyRoom,
        );
        expect(round.options.length, entry.value);
        expect(round.options.contains('B'), isTrue);
        expect(round.options.toSet().length, entry.value);
      }
    });

    test('Letter Sorting builds multiple target occurrences', () {
      final engine = LearningEngine();
      final round = engine.buildRound(
        gameType: MiniGameType.letterSorting,
        targetLetter: 'M',
        tier: DifficultyTier.medium,
        stageTier: EducationalStageTier.visualDiscrimination,
        scene: DetectiveEnvironment.spaceAdventure,
      );
      final targetCount = round.sortingTokens.where((l) => l == 'M').length;
      expect(targetCount, greaterThanOrEqualTo(3));
      expect(round.sortingTokens.length, greaterThan(targetCount));
    });

    test('Progress saves, unlocks next stage on mastery, and resumes across restarts', () async {
      SharedPreferences.setMockInitialValues({});
      final state = AppStateController();
      await state.load();
      await state.updateSettings(soundEnabled: false);

      expect(state.activeProfile.unlockedStageIndex, 0);
      await state.recordLetterAttempt(letter: 'A', correctOnFirstTry: true);
      await state.recordLetterAttempt(letter: 'B', correctOnFirstTry: false);
      expect(state.activeProfile.lettersNeedingPractice, contains('B'));

      await state.completeSession(
        isSequential: true,
        stageNumber: 1,
        primaryGame: MiniGameType.findLetter,
        primaryLetter: 'A',
        starsEarned: 3,
        accuracy: 0.85,
      );
      expect(state.activeProfile.unlockedStageIndex, 1);
      expect(state.activeProfile.totalStars, 3);

      // Simulate app restart by creating a new controller instance
      final reloaded = AppStateController();
      await reloaded.load();
      expect(reloaded.activeProfile.unlockedStageIndex, 1);
      expect(reloaded.activeProfile.totalStars, 3);
      expect(reloaded.activeProfile.recognisedCount, greaterThanOrEqualTo(1));
    });
  });

  group('UI Screens & Mini-Game Widget Tests', () {
    Future<AppStateController> createSilentState() async {
      SharedPreferences.setMockInitialValues({});
      final state = AppStateController();
      await state.load();
      await state.updateSettings(soundEnabled: false);
      return state;
    }

    testWidgets('Main menu renders PPS branding and primary controls', (tester) async {
      final state = await createSilentState();
      await tester.pumpWidget(
        MaterialApp(theme: PpsTheme.buildTheme(), home: MainMenuScreen(state: state)),
      );
      expect(find.text('PPS Letter Quest'), findsOneWidget);
      expect(find.text('Continue Adventure'), findsOneWidget);
      expect(find.text('Learning Modes'), findsOneWidget);
      expect(find.text('Mini-Games'), findsOneWidget);
    });

    testWidgets('Free Practice displays all 26 capital letters A-Z without lock', (tester) async {
      final state = await createSilentState();
      await tester.pumpWidget(
        MaterialApp(
          theme: PpsTheme.buildTheme(),
          home: AlphabetSelectionScreen(state: state),
        ),
      );
      for (final ch in kAlphabet) {
        final finder = find.text(ch);
        await tester.scrollUntilVisible(
          finder,
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(finder, findsWidgets, reason: 'Letter $ch missing on Free Practice grid');
      }
      expect(find.byIcon(Icons.lock_rounded), findsNothing);
    });

    testWidgets('Smartphone portrait screen size (360x640) renders Main Menu without overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = await createSilentState();
      await tester.pumpWidget(
        MaterialApp(theme: PpsTheme.buildTheme(), home: MainMenuScreen(state: state)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('PPS Letter Quest'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AppScrollBehavior allows mouse-drag scrolling on Free Practice grid', (tester) async {
      tester.view.physicalSize = const Size(400, 500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = await createSilentState();
      await tester.pumpWidget(
        MaterialApp(
          scrollBehavior: const AppScrollBehavior(),
          theme: PpsTheme.buildTheme(),
          home: AlphabetSelectionScreen(state: state),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      final scrollableFinder = find.byType(GridView);
      final beforePixels = tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;

      await tester.drag(scrollableFinder, const Offset(0, -250));
      await tester.pump(const Duration(milliseconds: 200));

      final afterPixels = tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;
      expect(afterPixels, greaterThan(beforePixels));
    });

    testWidgets('MainMenu renders visible Scrollbar and scrolls with ArrowDown/PageDown', (tester) async {
      tester.view.physicalSize = const Size(500, 460);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = await createSilentState();
      await tester.pumpWidget(
        MaterialApp(
          scrollBehavior: const AppScrollBehavior(),
          theme: PpsTheme.buildTheme(),
          home: MainMenuScreen(state: state),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Scrollbar), findsOneWidget);
      final pos = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      expect(pos.maxScrollExtent, greaterThan(0));
      final beforePixels = pos.pixels;
      await tester.tap(find.text('PPS Letter Quest'));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final afterPixels = pos.pixels;
      expect(afterPixels, greaterThan(beforePixels));
    });

    testWidgets('Sequential Stage Selection locks Stage 2 until Stage 1 completed', (tester) async {
      final state = await createSilentState();
      await tester.pumpWidget(
        MaterialApp(
          theme: PpsTheme.buildTheme(),
          home: StageSelectionScreen(state: state),
        ),
      );
      expect(find.text('Stage 1: A, B, C'), findsOneWidget);
      expect(find.byIcon(Icons.lock_rounded), findsWidgets);
    });

    testWidgets('Find the Letter mini-game handles wrong and correct taps gracefully', (tester) async {
      bool? firstTryResult;
      const spec = GameRoundSpec(
        gameType: MiniGameType.findLetter,
        targetLetter: 'A',
        options: ['B', 'A'],
        sortingTokens: ['A', 'A', 'A', 'B', 'C', 'D'],
        tier: DifficultyTier.beginner,
        useFontVariants: false,
        movingBalloons: false,
        balloonSpeed: 0,
        scene: DetectiveEnvironment.alphabetGarden,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PpsTheme.buildTheme(),
          home: Scaffold(
            body: FindLetterGame(
              spec: spec,
              onRoundComplete: (firstTry) => firstTryResult = firstTry,
            ),
          ),
        ),
      );

      // Tap wrong choice B first
      await tester.tap(find.text('B'));
      await tester.pump();
      expect(find.textContaining('Try again'), findsOneWidget);
      expect(firstTryResult, isNull);

      // Tap correct choice A (the one inside the GridView)
      await tester.tap(find.text('A').last);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(firstTryResult, isFalse);
    });

    testWidgets('Letter Matching mini-game completes on tapping matching twin', (tester) async {
      bool? firstTryResult;
      const spec = GameRoundSpec(
        gameType: MiniGameType.letterMatching,
        targetLetter: 'E',
        options: ['F', 'E'],
        sortingTokens: ['E', 'E', 'E', 'F', 'L', 'T'],
        tier: DifficultyTier.medium,
        useFontVariants: true,
        movingBalloons: false,
        balloonSpeed: 0,
        scene: DetectiveEnvironment.toyRoom,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PpsTheme.buildTheme(),
          home: Scaffold(
            body: LetterMatchingGame(
              spec: spec,
              onRoundComplete: (firstTry) => firstTryResult = firstTry,
            ),
          ),
        ),
      );

      await tester.tap(find.text('E').last);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(firstTryResult, isTrue);
    });

    testWidgets('Letter Sorting mini-game collects all target letters via tap', (tester) async {
      bool? firstTryResult;
      const spec = GameRoundSpec(
        gameType: MiniGameType.letterSorting,
        targetLetter: 'C',
        options: ['C', 'G'],
        sortingTokens: ['C', 'G', 'C', 'O', 'C', 'Q'],
        tier: DifficultyTier.beginner,
        useFontVariants: false,
        movingBalloons: false,
        balloonSpeed: 0,
        scene: DetectiveEnvironment.colourfulPlayground,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PpsTheme.buildTheme(),
          home: Scaffold(
            body: LetterSortingGame(
              spec: spec,
              onRoundComplete: (firstTry) => firstTryResult = firstTry,
            ),
          ),
        ),
      );

      // Tap all 3 'C' tokens in the GridView
      for (int i = 0; i < 3; i++) {
        await tester.tap(find.text('C').last);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(milliseconds: 1100));
      expect(firstTryResult, isTrue);
    });

    testWidgets('Letter Detective mini-game finds target letter in scene', (tester) async {
      bool? firstTryResult;
      const spec = GameRoundSpec(
        gameType: MiniGameType.letterDetective,
        targetLetter: 'G',
        options: ['A', 'G', 'C', 'O'],
        sortingTokens: ['G', 'G', 'G', 'C', 'O', 'Q'],
        tier: DifficultyTier.beginner,
        useFontVariants: false,
        movingBalloons: false,
        balloonSpeed: 0,
        scene: DetectiveEnvironment.underwaterAdventure,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PpsTheme.buildTheme(),
          home: Scaffold(
            body: LetterDetectiveGame(
              spec: spec,
              onRoundComplete: (firstTry) => firstTryResult = firstTry,
            ),
          ),
        ),
      );

      await tester.tap(find.text('G').last);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(firstTryResult, isTrue);
    });

    testWidgets('Pop the Correct Letter mini-game pops target balloon', (tester) async {
      bool? firstTryResult;
      const spec = GameRoundSpec(
        gameType: MiniGameType.popBalloon,
        targetLetter: 'P',
        options: ['B', 'P', 'R'],
        sortingTokens: ['P', 'P', 'P', 'R', 'B', 'D'],
        tier: DifficultyTier.beginner,
        useFontVariants: false,
        movingBalloons: false,
        balloonSpeed: 0,
        scene: DetectiveEnvironment.alphabetGarden,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PpsTheme.buildTheme(),
          home: Scaffold(
            body: PopBalloonGame(
              spec: spec,
              onRoundComplete: (firstTry) => firstTryResult = firstTry,
            ),
          ),
        ),
      );

      await tester.tap(find.text('P').last);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(firstTryResult, isTrue);
    });

    testWidgets('Find the Letter fits and scrolls cleanly on wide short laptop screen (1280x550)', (tester) async {
      tester.view.physicalSize = const Size(1280, 550);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      bool? firstTryResult;
      const spec = GameRoundSpec(
        gameType: MiniGameType.findLetter,
        targetLetter: 'A',
        options: ['B', 'A', 'C', 'M', 'O', 'S', 'E', 'F'],
        sortingTokens: ['A', 'A', 'A', 'B', 'C', 'D'],
        tier: DifficultyTier.challenge,
        useFontVariants: false,
        movingBalloons: false,
        balloonSpeed: 0,
        scene: DetectiveEnvironment.alphabetGarden,
      );

      await tester.pumpWidget(
        MaterialApp(
          scrollBehavior: const AppScrollBehavior(),
          theme: PpsTheme.buildTheme(),
          home: Scaffold(
            body: FindLetterGame(
              spec: spec,
              onRoundComplete: (firstTry) => firstTryResult = firstTry,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      await tester.tap(find.text('A').last);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(firstTryResult, isTrue);
    });
  });
}
