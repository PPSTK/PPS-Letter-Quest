import 'dart:math';

import '../models/alphabet_data.dart';
import '../models/player_profile.dart';

/// A single round specification inside a mini-game session.
class GameRoundSpec {
  final MiniGameType gameType;
  final String targetLetter;
  final List<String> options; // For Find / Match / Detective / Pop
  final List<String> sortingTokens; // For Letter Sorting (multiple occurrences of target)
  final DifficultyTier tier;
  final bool useFontVariants;
  final bool movingBalloons;
  final double balloonSpeed;
  final DetectiveEnvironment scene;

  const GameRoundSpec({
    required this.gameType,
    required this.targetLetter,
    required this.options,
    required this.sortingTokens,
    required this.tier,
    required this.useFontVariants,
    required this.movingBalloons,
    required this.balloonSpeed,
    required this.scene,
  });
}

/// Adaptive educational engine that schedules letters, picks visual-discrimination
/// distractors progressively, randomises positions, and prevents predictable patterns.
class LearningEngine {
  final Random _random;

  LearningEngine({Random? random}) : _random = random ?? Random();

  /// Builds a complete sequential stage session: introduces/mixes stage letters,
  /// previously learned letters, and any letters flagged as needing extra practice,
  /// across all 5 mini-games.
  List<GameRoundSpec> buildSequentialStageSession({
    required LearningStage stage,
    required PlayerProfile profile,
    int roundCount = 6,
  }) {
    final introducedPool = <String>{
      ...stage.letters,
      for (int i = 0; i < stage.stageNumber - 1 && i < kLearningStages.length; i++)
        ...kLearningStages[i].letters,
    }.toList();

    final practiceNeeded = profile.lettersNeedingPractice
        .where((l) => introducedPool.contains(l))
        .toList();

    // Rotate through all 5 mini-games so the child experiences variety without boredom.
    final games = List<MiniGameType>.from(MiniGameType.values)..shuffle(_random);

    final rounds = <GameRoundSpec>[];
    String? lastTarget;

    for (int i = 0; i < roundCount; i++) {
      String target;
      if (i < stage.letters.length) {
        // Ensure every new stage letter gets direct practice.
        target = stage.letters[i];
      } else if (practiceNeeded.isNotEmpty && i % 2 == 1) {
        target = practiceNeeded[_random.nextInt(practiceNeeded.length)];
      } else {
        // Mix new stage letters (70% weight) and previously introduced letters (30% weight).
        final useNew = _random.nextDouble() < 0.7 || introducedPool.length <= stage.letters.length;
        final source = useNew ? stage.letters : introducedPool;
        target = _pickNonRepeating(source, lastTarget);
      }
      lastTarget = target;

      final mastery = profile.mastery[target] ?? LetterMastery(letter: target);
      final tier = _tierForStageAndMastery(stage.tier, mastery);
      final gameType = games[i % games.length];

      rounds.add(
        buildRound(
          gameType: gameType,
          targetLetter: target,
          tier: tier,
          stageTier: stage.tier,
          scene: stage.scene,
          allowedPool: stage.stageNumber == 1
              ? ['A', 'B', 'C', 'M', 'O', 'S']
              : kAlphabet,
        ),
      );
    }

    return rounds;
  }

  /// Builds a Free Practice session for a specific letter or full A-Z mix.
  List<GameRoundSpec> buildFreePracticeSession({
    required MiniGameType gameType,
    String? fixedLetter,
    required PlayerProfile profile,
    DetectiveEnvironment? preferredScene,
    int roundCount = 5,
  }) {
    final rounds = <GameRoundSpec>[];
    String? lastTarget;
    final scenes = DetectiveEnvironment.values;

    for (int i = 0; i < roundCount; i++) {
      final target = fixedLetter ?? _pickAdaptiveFreeLetter(profile, lastTarget);
      lastTarget = target;

      final mastery = profile.mastery[target] ?? LetterMastery(letter: target);
      final tier = mastery.recommendedTier;
      final stageTier = _stageTierFromDifficulty(tier);

      rounds.add(
        buildRound(
          gameType: gameType,
          targetLetter: target,
          tier: tier,
          stageTier: stageTier,
          scene: preferredScene ?? scenes[(i + _random.nextInt(scenes.length)) % scenes.length],
          allowedPool: kAlphabet,
        ),
      );
    }
    return rounds;
  }

  GameRoundSpec buildRound({
    required MiniGameType gameType,
    required String targetLetter,
    required DifficultyTier tier,
    required EducationalStageTier stageTier,
    required DetectiveEnvironment scene,
    List<String> allowedPool = kAlphabet,
  }) {
    final choiceCount = _choiceCountForGame(gameType, tier);
    final includeSimilar = stageTier == EducationalStageTier.visualDiscrimination ||
        stageTier == EducationalStageTier.independentRecognition ||
        tier.index >= DifficultyTier.medium.index;

    final options = _buildOptions(
      target: targetLetter,
      totalCount: choiceCount,
      includeSimilar: includeSimilar,
      pool: allowedPool,
    );

    final useFontVariants = stageTier == EducationalStageTier.independentRecognition ||
        (gameType == MiniGameType.letterMatching && tier.index >= DifficultyTier.medium.index);

    final movingBalloons = stageTier != EducationalStageTier.initialRecognition ||
        tier.index >= DifficultyTier.easy.index;

    final balloonSpeed = switch (tier) {
      DifficultyTier.beginner => 0.0,
      DifficultyTier.easy => 0.35,
      DifficultyTier.medium => 0.55,
      DifficultyTier.advanced => 0.75,
      DifficultyTier.challenge => 0.95,
    };

    final sortingTokens = _buildSortingTokens(
      target: targetLetter,
      tier: tier,
      includeSimilar: includeSimilar,
      pool: allowedPool,
    );

    return GameRoundSpec(
      gameType: gameType,
      targetLetter: targetLetter,
      options: options,
      sortingTokens: sortingTokens,
      tier: tier,
      useFontVariants: useFontVariants,
      movingBalloons: movingBalloons,
      balloonSpeed: balloonSpeed,
      scene: scene,
    );
  }

  int _choiceCountForGame(MiniGameType gameType, DifficultyTier tier) {
    switch (gameType) {
      case MiniGameType.findLetter:
        return tier.choiceCount; // 2, 3, 4, 6, 8
      case MiniGameType.letterMatching:
        return tier.choiceCount.clamp(2, 6);
      case MiniGameType.letterDetective:
        return (tier.choiceCount + 2).clamp(4, 8);
      case MiniGameType.popBalloon:
        return (tier.choiceCount + 1).clamp(3, 8);
      case MiniGameType.letterSorting:
        return (tier.choiceCount + 3).clamp(5, 9);
    }
  }

  List<String> _buildOptions({
    required String target,
    required int totalCount,
    required bool includeSimilar,
    required List<String> pool,
  }) {
    final selected = <String>{target};
    final info = kLetterCatalog[target];

    // Stage 3+ & higher mastery progressively introduces visually similar letters.
    if (includeSimilar && info != null) {
      final sim = List<String>.from(info.similarLetters)..shuffle(_random);
      for (final candidate in sim) {
        if (selected.length >= totalCount) break;
        if (pool.contains(candidate)) {
          selected.add(candidate);
        }
      }
    }

    final remaining = pool.where((l) => !selected.contains(l)).toList()..shuffle(_random);
    for (final candidate in remaining) {
      if (selected.length >= totalCount) break;
      selected.add(candidate);
    }

    // Fallback to full alphabet if pool was smaller than totalCount
    if (selected.length < totalCount) {
      final fallback = kAlphabet.where((l) => !selected.contains(l)).toList()..shuffle(_random);
      for (final candidate in fallback) {
        if (selected.length >= totalCount) break;
        selected.add(candidate);
      }
    }

    final list = selected.toList()..shuffle(_random);
    return list;
  }

  List<String> _buildSortingTokens({
    required String target,
    required DifficultyTier tier,
    required bool includeSimilar,
    required List<String> pool,
  }) {
    final targetOccurrences = tier.index >= DifficultyTier.medium.index ? 4 : 3;
    final totalTokens = (tier.choiceCount + 4).clamp(6, 9);
    final distractorCount = totalTokens - targetOccurrences;

    final tokens = <String>[
      for (int i = 0; i < targetOccurrences; i++) target,
    ];

    final distractors = <String>[];
    final info = kLetterCatalog[target];
    if (includeSimilar && info != null) {
      distractors.addAll(info.similarLetters.where((l) => l != target));
    }
    final others = pool.where((l) => l != target && !distractors.contains(l)).toList()
      ..shuffle(_random);
    distractors.addAll(others);

    for (int i = 0; i < distractorCount; i++) {
      tokens.add(distractors[i % distractors.length]);
    }
    tokens.shuffle(_random);
    return tokens;
  }

  DifficultyTier _tierForStageAndMastery(
    EducationalStageTier stageTier,
    LetterMastery mastery,
  ) {
    if (mastery.needsPractice) return DifficultyTier.beginner;
    switch (stageTier) {
      case EducationalStageTier.initialRecognition:
        return mastery.consecutiveCorrect >= 2 ? DifficultyTier.easy : DifficultyTier.beginner;
      case EducationalStageTier.basicRecognition:
        return mastery.consecutiveCorrect >= 2 ? DifficultyTier.medium : DifficultyTier.easy;
      case EducationalStageTier.visualDiscrimination:
        return mastery.consecutiveCorrect >= 3 ? DifficultyTier.advanced : DifficultyTier.medium;
      case EducationalStageTier.independentRecognition:
        return mastery.consecutiveCorrect >= 3 ? DifficultyTier.challenge : DifficultyTier.advanced;
    }
  }

  EducationalStageTier _stageTierFromDifficulty(DifficultyTier tier) {
    switch (tier) {
      case DifficultyTier.beginner:
        return EducationalStageTier.initialRecognition;
      case DifficultyTier.easy:
        return EducationalStageTier.basicRecognition;
      case DifficultyTier.medium:
      case DifficultyTier.advanced:
        return EducationalStageTier.visualDiscrimination;
      case DifficultyTier.challenge:
        return EducationalStageTier.independentRecognition;
    }
  }

  String _pickNonRepeating(List<String> source, String? lastTarget) {
    if (source.length <= 1) return source.first;
    final candidates = source.where((l) => l != lastTarget).toList();
    return candidates[_random.nextInt(candidates.length)];
  }

  String _pickAdaptiveFreeLetter(PlayerProfile profile, String? lastTarget) {
    final practice = profile.lettersNeedingPractice;
    if (practice.isNotEmpty && _random.nextDouble() < 0.45) {
      return _pickNonRepeating(practice, lastTarget);
    }
    return _pickNonRepeating(kAlphabet, lastTarget);
  }
}
