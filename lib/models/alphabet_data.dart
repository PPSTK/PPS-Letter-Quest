import 'package:flutter/material.dart';

/// All 26 English capital letters in strict alphabetical order.
const List<String> kAlphabet = [
  'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I',
  'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R',
  'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
];

enum MiniGameType {
  findLetter,
  letterMatching,
  letterDetective,
  popBalloon,
  letterSorting,
}

extension MiniGameTypeInfo on MiniGameType {
  String get title {
    switch (this) {
      case MiniGameType.findLetter:
        return 'Find the Letter';
      case MiniGameType.letterMatching:
        return 'Letter Matching';
      case MiniGameType.letterDetective:
        return 'Letter Detective';
      case MiniGameType.popBalloon:
        return 'Pop the Letter';
      case MiniGameType.letterSorting:
        return 'Letter Sorting';
    }
  }

  String get subtitle {
    switch (this) {
      case MiniGameType.findLetter:
        return 'Spot the right capital letter';
      case MiniGameType.letterMatching:
        return 'Find the matching twin card';
      case MiniGameType.letterDetective:
        return 'Hunt letters in fun scenes';
      case MiniGameType.popBalloon:
        return 'Tap the floating letter balloon';
      case MiniGameType.letterSorting:
        return 'Collect letters in the basket';
    }
  }

  IconData get icon {
    switch (this) {
      case MiniGameType.findLetter:
        return Icons.touch_app_rounded;
      case MiniGameType.letterMatching:
        return Icons.style_rounded;
      case MiniGameType.letterDetective:
        return Icons.search_rounded;
      case MiniGameType.popBalloon:
        return Icons.celebration_rounded;
      case MiniGameType.letterSorting:
        return Icons.shopping_basket_rounded;
    }
  }

  Color get accentColor {
    switch (this) {
      case MiniGameType.findLetter:
        return const Color(0xFF1E88E5);
      case MiniGameType.letterMatching:
        return const Color(0xFF8E24AA);
      case MiniGameType.letterDetective:
        return const Color(0xFF43A047);
      case MiniGameType.popBalloon:
        return const Color(0xFFEC407A);
      case MiniGameType.letterSorting:
        return const Color(0xFFFB8C00);
    }
  }
}

enum DetectiveEnvironment {
  alphabetGarden,
  toyRoom,
  colourfulPlayground,
  underwaterAdventure,
  spaceAdventure,
}

extension DetectiveEnvironmentInfo on DetectiveEnvironment {
  String get label {
    switch (this) {
      case DetectiveEnvironment.alphabetGarden:
        return 'Alphabet Garden';
      case DetectiveEnvironment.toyRoom:
        return 'Toy Room';
      case DetectiveEnvironment.colourfulPlayground:
        return 'Playground';
      case DetectiveEnvironment.underwaterAdventure:
        return 'Underwater';
      case DetectiveEnvironment.spaceAdventure:
        return 'Space Adventure';
    }
  }
}

class LetterInfo {
  final String letter;
  final String sampleWord;
  final String emoji;
  final List<String> similarLetters;

  const LetterInfo({
    required this.letter,
    required this.sampleWord,
    required this.emoji,
    required this.similarLetters,
  });
}

const Map<String, LetterInfo> kLetterCatalog = {
  'A': LetterInfo(letter: 'A', sampleWord: 'Apple', emoji: '🍎', similarLetters: ['V', 'H', 'M']),
  'B': LetterInfo(letter: 'B', sampleWord: 'Ball', emoji: '⚽', similarLetters: ['D', 'P', 'R']),
  'C': LetterInfo(letter: 'C', sampleWord: 'Cat', emoji: '🐱', similarLetters: ['G', 'O', 'Q']),
  'D': LetterInfo(letter: 'D', sampleWord: 'Dog', emoji: '🐶', similarLetters: ['B', 'O', 'P']),
  'E': LetterInfo(letter: 'E', sampleWord: 'Elephant', emoji: '🐘', similarLetters: ['F', 'L', 'B']),
  'F': LetterInfo(letter: 'F', sampleWord: 'Fish', emoji: '🐟', similarLetters: ['E', 'P', 'T']),
  'G': LetterInfo(letter: 'G', sampleWord: 'Goat', emoji: '🐐', similarLetters: ['C', 'O', 'Q']),
  'H': LetterInfo(letter: 'H', sampleWord: 'Hat', emoji: '👒', similarLetters: ['N', 'M', 'A']),
  'I': LetterInfo(letter: 'I', sampleWord: 'Igloo', emoji: '🏔️', similarLetters: ['J', 'L', 'T']),
  'J': LetterInfo(letter: 'J', sampleWord: 'Jug', emoji: '🏺', similarLetters: ['I', 'L', 'U']),
  'K': LetterInfo(letter: 'K', sampleWord: 'Kite', emoji: '🪁', similarLetters: ['X', 'R', 'H']),
  'L': LetterInfo(letter: 'L', sampleWord: 'Lion', emoji: '🦁', similarLetters: ['I', 'T', 'E']),
  'M': LetterInfo(letter: 'M', sampleWord: 'Mango', emoji: '🥭', similarLetters: ['N', 'W', 'H']),
  'N': LetterInfo(letter: 'N', sampleWord: 'Nest', emoji: '🪺', similarLetters: ['M', 'H', 'Z']),
  'O': LetterInfo(letter: 'O', sampleWord: 'Orange', emoji: '🍊', similarLetters: ['Q', 'C', 'D']),
  'P': LetterInfo(letter: 'P', sampleWord: 'Parrot', emoji: '🦜', similarLetters: ['R', 'B', 'F']),
  'Q': LetterInfo(letter: 'Q', sampleWord: 'Queen', emoji: '👑', similarLetters: ['O', 'G', 'C']),
  'R': LetterInfo(letter: 'R', sampleWord: 'Rabbit', emoji: '🐰', similarLetters: ['P', 'B', 'K']),
  'S': LetterInfo(letter: 'S', sampleWord: 'Sun', emoji: '☀️', similarLetters: ['Z', 'C', 'G']),
  'T': LetterInfo(letter: 'T', sampleWord: 'Tiger', emoji: '🐯', similarLetters: ['I', 'L', 'F']),
  'U': LetterInfo(letter: 'U', sampleWord: 'Umbrella', emoji: '☂️', similarLetters: ['V', 'J', 'O']),
  'V': LetterInfo(letter: 'V', sampleWord: 'Van', emoji: '🚐', similarLetters: ['W', 'U', 'Y']),
  'W': LetterInfo(letter: 'W', sampleWord: 'Watch', emoji: '⌚', similarLetters: ['M', 'V', 'N']),
  'X': LetterInfo(letter: 'X', sampleWord: 'Xylophone', emoji: '🎵', similarLetters: ['K', 'Y', 'Z']),
  'Y': LetterInfo(letter: 'Y', sampleWord: 'Yo-Yo', emoji: '🪀', similarLetters: ['V', 'X', 'T']),
  'Z': LetterInfo(letter: 'Z', sampleWord: 'Zebra', emoji: '🦓', similarLetters: ['N', 'S', 'X']),
};

enum EducationalStageTier {
  initialRecognition,
  basicRecognition,
  visualDiscrimination,
  independentRecognition,
}

class LearningStage {
  final int stageNumber;
  final String title;
  final String subtitle;
  final List<String> letters;
  final EducationalStageTier tier;
  final DetectiveEnvironment scene;

  const LearningStage({
    required this.stageNumber,
    required this.title,
    required this.subtitle,
    required this.letters,
    required this.tier,
    required this.scene,
  });
}

/// 9 manageable sequential stages covering all 26 capital letters A-Z without gaps or duplicates.
const List<LearningStage> kLearningStages = [
  LearningStage(
    stageNumber: 1,
    title: 'Stage 1: A, B, C',
    subtitle: 'First Friendly Letters',
    letters: ['A', 'B', 'C'],
    tier: EducationalStageTier.initialRecognition,
    scene: DetectiveEnvironment.alphabetGarden,
  ),
  LearningStage(
    stageNumber: 2,
    title: 'Stage 2: D, E, F',
    subtitle: 'Early Recognition',
    letters: ['D', 'E', 'F'],
    tier: EducationalStageTier.initialRecognition,
    scene: DetectiveEnvironment.toyRoom,
  ),
  LearningStage(
    stageNumber: 3,
    title: 'Stage 3: G, H, I',
    subtitle: 'Growing Confidence',
    letters: ['G', 'H', 'I'],
    tier: EducationalStageTier.basicRecognition,
    scene: DetectiveEnvironment.colourfulPlayground,
  ),
  LearningStage(
    stageNumber: 4,
    title: 'Stage 4: J, K, L',
    subtitle: 'Shape Explorers',
    letters: ['J', 'K', 'L'],
    tier: EducationalStageTier.basicRecognition,
    scene: DetectiveEnvironment.underwaterAdventure,
  ),
  LearningStage(
    stageNumber: 5,
    title: 'Stage 5: M, N, O',
    subtitle: 'Spot the Difference',
    letters: ['M', 'N', 'O'],
    tier: EducationalStageTier.visualDiscrimination,
    scene: DetectiveEnvironment.spaceAdventure,
  ),
  LearningStage(
    stageNumber: 6,
    title: 'Stage 6: P, Q, R',
    subtitle: 'Sharp Eyes Practice',
    letters: ['P', 'Q', 'R'],
    tier: EducationalStageTier.visualDiscrimination,
    scene: DetectiveEnvironment.alphabetGarden,
  ),
  LearningStage(
    stageNumber: 7,
    title: 'Stage 7: S, T, U',
    subtitle: 'Mix & Match Mastery',
    letters: ['S', 'T', 'U'],
    tier: EducationalStageTier.visualDiscrimination,
    scene: DetectiveEnvironment.colourfulPlayground,
  ),
  LearningStage(
    stageNumber: 8,
    title: 'Stage 8: V, W, X',
    subtitle: 'Independent Stars',
    letters: ['V', 'W', 'X'],
    tier: EducationalStageTier.independentRecognition,
    scene: DetectiveEnvironment.underwaterAdventure,
  ),
  LearningStage(
    stageNumber: 9,
    title: 'Stage 9: Y, Z',
    subtitle: 'Grand A–Z Champion',
    letters: ['Y', 'Z'],
    tier: EducationalStageTier.independentRecognition,
    scene: DetectiveEnvironment.spaceAdventure,
  ),
];

class BadgeDefinition {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const BadgeDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}

const List<BadgeDefinition> kBadgeCatalog = [
  BadgeDefinition(
    id: 'first_step',
    title: 'First Star',
    description: 'Completed your first activity',
    icon: Icons.star_rounded,
    color: Color(0xFFF4C430),
  ),
  BadgeDefinition(
    id: 'five_letters',
    title: '5-Letter Explorer',
    description: 'Recognised 5 capital letters',
    icon: Icons.explore_rounded,
    color: Color(0xFF1E88E5),
  ),
  BadgeDefinition(
    id: 'halfway_hero',
    title: 'Halfway Hero',
    description: 'Recognised 13 capital letters',
    icon: Icons.emoji_events_rounded,
    color: Color(0xFF43A047),
  ),
  BadgeDefinition(
    id: 'detective_ace',
    title: 'Letter Detective',
    description: 'Completed 3 Letter Detective games',
    icon: Icons.search_rounded,
    color: Color(0xFF00897B),
  ),
  BadgeDefinition(
    id: 'balloon_star',
    title: 'Balloon Popper',
    description: 'Completed 3 Pop the Letter games',
    icon: Icons.celebration_rounded,
    color: Color(0xFFEC407A),
  ),
  BadgeDefinition(
    id: 'sorter_pro',
    title: 'Basket Champion',
    description: 'Completed 3 Letter Sorting games',
    icon: Icons.shopping_basket_rounded,
    color: Color(0xFFFB8C00),
  ),
  BadgeDefinition(
    id: 'az_champion',
    title: 'A–Z Champion',
    description: 'Recognised all 26 capital letters!',
    icon: Icons.workspace_premium_rounded,
    color: Color(0xFF7A0C15),
  ),
];
