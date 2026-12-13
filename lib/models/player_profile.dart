import 'alphabet_data.dart';

enum DifficultyTier {
  beginner, // 2 choices
  easy, // 3 choices
  medium, // 4 choices
  advanced, // 6 choices
  challenge, // 8 choices
}

extension DifficultyTierExt on DifficultyTier {
  int get choiceCount {
    switch (this) {
      case DifficultyTier.beginner:
        return 2;
      case DifficultyTier.easy:
        return 3;
      case DifficultyTier.medium:
        return 4;
      case DifficultyTier.advanced:
        return 6;
      case DifficultyTier.challenge:
        return 8;
    }
  }

  String get label {
    switch (this) {
      case DifficultyTier.beginner:
        return 'Beginner';
      case DifficultyTier.easy:
        return 'Easy';
      case DifficultyTier.medium:
        return 'Medium';
      case DifficultyTier.advanced:
        return 'Advanced';
      case DifficultyTier.challenge:
        return 'Challenge';
    }
  }
}

class LetterMastery {
  final String letter;
  bool introduced;
  int attempts;
  int correctFirstTry;
  int consecutiveCorrect;
  int incorrectCount;
  bool needsPractice;

  LetterMastery({
    required this.letter,
    this.introduced = false,
    this.attempts = 0,
    this.correctFirstTry = 0,
    this.consecutiveCorrect = 0,
    this.incorrectCount = 0,
    this.needsPractice = false,
  });

  bool get isRecognised => correctFirstTry >= 1 && !needsPractice;
  bool get isMastered => consecutiveCorrect >= 3 || (correctFirstTry >= 4 && !needsPractice);

  DifficultyTier get recommendedTier {
    if (needsPractice || consecutiveCorrect == 0) return DifficultyTier.beginner;
    if (consecutiveCorrect == 1) return DifficultyTier.easy;
    if (consecutiveCorrect == 2) return DifficultyTier.medium;
    if (consecutiveCorrect == 3) return DifficultyTier.advanced;
    return DifficultyTier.challenge;
  }

  Map<String, dynamic> toJson() => {
        'letter': letter,
        'introduced': introduced,
        'attempts': attempts,
        'correctFirstTry': correctFirstTry,
        'consecutiveCorrect': consecutiveCorrect,
        'incorrectCount': incorrectCount,
        'needsPractice': needsPractice,
      };

  factory LetterMastery.fromJson(Map<String, dynamic> json) => LetterMastery(
        letter: json['letter'] as String,
        introduced: json['introduced'] as bool? ?? false,
        attempts: json['attempts'] as int? ?? 0,
        correctFirstTry: json['correctFirstTry'] as int? ?? 0,
        consecutiveCorrect: json['consecutiveCorrect'] as int? ?? 0,
        incorrectCount: json['incorrectCount'] as int? ?? 0,
        needsPractice: json['needsPractice'] as bool? ?? false,
      );
}

class ActivityHistoryItem {
  final String mode; // 'sequential' or 'free'
  final String gameType;
  final String targetLetter;
  final int starsEarned;
  final int timestampMs;

  const ActivityHistoryItem({
    required this.mode,
    required this.gameType,
    required this.targetLetter,
    required this.starsEarned,
    required this.timestampMs,
  });

  Map<String, dynamic> toJson() => {
        'mode': mode,
        'gameType': gameType,
        'targetLetter': targetLetter,
        'starsEarned': starsEarned,
        'timestampMs': timestampMs,
      };

  factory ActivityHistoryItem.fromJson(Map<String, dynamic> json) => ActivityHistoryItem(
        mode: json['mode'] as String? ?? 'free',
        gameType: json['gameType'] as String? ?? 'findLetter',
        targetLetter: json['targetLetter'] as String? ?? 'A',
        starsEarned: json['starsEarned'] as int? ?? 3,
        timestampMs: json['timestampMs'] as int? ?? 0,
      );
}

class PlayerProfile {
  final String id;
  String name;
  String avatarEmoji;
  int unlockedStageIndex; // 0..8
  int currentStageRound; // resume checkpoint within current stage
  int totalStars;
  int activitiesCompleted;
  Map<String, int> stageBestStars; // stageNumber string -> 0..3
  Map<String, int> gameCounts; // MiniGameType.name -> count
  Map<String, LetterMastery> mastery;
  List<String> unlockedBadges;
  List<ActivityHistoryItem> freePracticeHistory;

  PlayerProfile({
    required this.id,
    required this.name,
    required this.avatarEmoji,
    this.unlockedStageIndex = 0,
    this.currentStageRound = 0,
    this.totalStars = 0,
    this.activitiesCompleted = 0,
    Map<String, int>? stageBestStars,
    Map<String, int>? gameCounts,
    Map<String, LetterMastery>? mastery,
    List<String>? unlockedBadges,
    List<ActivityHistoryItem>? freePracticeHistory,
  })  : stageBestStars = stageBestStars ?? {},
        gameCounts = gameCounts ?? {},
        mastery = mastery ??
            {
              for (final l in kAlphabet)
                l: LetterMastery(letter: l, introduced: l == 'A'),
            },
        unlockedBadges = unlockedBadges ?? [],
        freePracticeHistory = freePracticeHistory ?? [];

  int get recognisedCount =>
      mastery.values.where((m) => m.isRecognised).length;

  int get introducedCount =>
      mastery.values.where((m) => m.introduced).length;

  List<String> get lettersNeedingPractice =>
      mastery.values.where((m) => m.needsPractice).map((m) => m.letter).toList();

  double get overallProgress =>
      (recognisedCount / kAlphabet.length).clamp(0.0, 1.0);

  String get resumeLabel {
    final stage = kLearningStages[unlockedStageIndex.clamp(0, kLearningStages.length - 1)];
    return 'Stage ${stage.stageNumber}: ${stage.letters.join(", ")}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatarEmoji': avatarEmoji,
        'unlockedStageIndex': unlockedStageIndex,
        'currentStageRound': currentStageRound,
        'totalStars': totalStars,
        'activitiesCompleted': activitiesCompleted,
        'stageBestStars': stageBestStars,
        'gameCounts': gameCounts,
        'mastery': mastery.map((k, v) => MapEntry(k, v.toJson())),
        'unlockedBadges': unlockedBadges,
        'freePracticeHistory': freePracticeHistory.map((e) => e.toJson()).toList(),
      };

  factory PlayerProfile.fromJson(Map<String, dynamic> json) {
    final rawMastery = json['mastery'] as Map<String, dynamic>? ?? {};
    final parsedMastery = <String, LetterMastery>{};
    for (final l in kAlphabet) {
      if (rawMastery[l] is Map<String, dynamic>) {
        parsedMastery[l] = LetterMastery.fromJson(rawMastery[l] as Map<String, dynamic>);
      } else {
        parsedMastery[l] = LetterMastery(letter: l, introduced: l == 'A');
      }
    }

    final rawStageStars = json['stageBestStars'] as Map<String, dynamic>? ?? {};
    final rawGameCounts = json['gameCounts'] as Map<String, dynamic>? ?? {};
    final rawHistory = json['freePracticeHistory'] as List<dynamic>? ?? [];

    return PlayerProfile(
      id: json['id'] as String? ?? 'default',
      name: json['name'] as String? ?? 'Little Explorer',
      avatarEmoji: json['avatarEmoji'] as String? ?? '🦉',
      unlockedStageIndex: (json['unlockedStageIndex'] as int? ?? 0).clamp(0, kLearningStages.length - 1),
      currentStageRound: json['currentStageRound'] as int? ?? 0,
      totalStars: json['totalStars'] as int? ?? 0,
      activitiesCompleted: json['activitiesCompleted'] as int? ?? 0,
      stageBestStars: rawStageStars.map((k, v) => MapEntry(k, (v as num).toInt())),
      gameCounts: rawGameCounts.map((k, v) => MapEntry(k, (v as num).toInt())),
      mastery: parsedMastery,
      unlockedBadges: (json['unlockedBadges'] as List<dynamic>? ?? []).cast<String>(),
      freePracticeHistory: rawHistory
          .whereType<Map<String, dynamic>>()
          .map(ActivityHistoryItem.fromJson)
          .toList(),
    );
  }
}

class AppSettings {
  bool soundEnabled;
  bool sfxEnabled;
  double volume;
  bool phonicsHintEnabled;

  AppSettings({
    this.soundEnabled = true,
    this.sfxEnabled = true,
    this.volume = 0.9,
    this.phonicsHintEnabled = false,
  });

  Map<String, dynamic> toJson() => {
        'soundEnabled': soundEnabled,
        'sfxEnabled': sfxEnabled,
        'volume': volume,
        'phonicsHintEnabled': phonicsHintEnabled,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        soundEnabled: json['soundEnabled'] as bool? ?? true,
        sfxEnabled: json['sfxEnabled'] as bool? ?? true,
        volume: (json['volume'] as num? ?? 0.9).toDouble().clamp(0.0, 1.0),
        phonicsHintEnabled: json['phonicsHintEnabled'] as bool? ?? false,
      );
}
