import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/alphabet_data.dart';
import '../models/player_profile.dart';
import 'audio_service.dart';

/// Central offline state controller managing local child profiles,
/// automatic progress saving, badges, and settings.
class AppStateController extends ChangeNotifier {
  static const String _profilesKey = 'pps_lq_profiles_v1';
  static const String _activeProfileKey = 'pps_lq_active_profile_v1';
  static const String _settingsKey = 'pps_lq_settings_v1';

  SharedPreferences? _prefs;
  List<PlayerProfile> _profiles = [];
  String _activeProfileId = 'default';
  AppSettings _settings = AppSettings();
  bool _loaded = false;

  bool get isLoaded => _loaded;
  List<PlayerProfile> get profiles => List.unmodifiable(_profiles);
  AppSettings get settings => _settings;

  PlayerProfile get activeProfile {
    return _profiles.firstWhere(
      (p) => p.id == _activeProfileId,
      orElse: () => _profiles.first,
    );
  }

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final rawSettings = _prefs?.getString(_settingsKey);
    if (rawSettings != null) {
      try {
        _settings = AppSettings.fromJson(jsonDecode(rawSettings) as Map<String, dynamic>);
      } catch (_) {
        _settings = AppSettings();
      }
    }
    AudioService.instance.updateSettings(_settings);

    final rawProfiles = _prefs?.getString(_profilesKey);
    if (rawProfiles != null) {
      try {
        final decoded = jsonDecode(rawProfiles) as List<dynamic>;
        _profiles = decoded
            .whereType<Map<String, dynamic>>()
            .map(PlayerProfile.fromJson)
            .toList();
      } catch (_) {
        _profiles = [];
      }
    }

    if (_profiles.isEmpty) {
      _profiles = [
        PlayerProfile(
          id: 'default',
          name: 'Little Explorer',
          avatarEmoji: '🦉',
        ),
      ];
    }

    _activeProfileId = _prefs?.getString(_activeProfileKey) ?? _profiles.first.id;
    if (!_profiles.any((p) => p.id == _activeProfileId)) {
      _activeProfileId = _profiles.first.id;
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _profilesKey,
      jsonEncode(_profiles.map((p) => p.toJson()).toList()),
    );
    await prefs.setString(_activeProfileKey, _activeProfileId);
    await prefs.setString(_settingsKey, jsonEncode(_settings.toJson()));
  }

  Future<void> updateSettings({
    bool? soundEnabled,
    bool? sfxEnabled,
    double? volume,
    bool? phonicsHintEnabled,
  }) async {
    _settings = AppSettings(
      soundEnabled: soundEnabled ?? _settings.soundEnabled,
      sfxEnabled: sfxEnabled ?? _settings.sfxEnabled,
      volume: volume ?? _settings.volume,
      phonicsHintEnabled: phonicsHintEnabled ?? _settings.phonicsHintEnabled,
    );
    AudioService.instance.updateSettings(_settings);
    await _save();
    notifyListeners();
  }

  Future<void> toggleSound() => updateSettings(soundEnabled: !_settings.soundEnabled);

  Future<void> selectProfile(String profileId) async {
    if (_profiles.any((p) => p.id == profileId)) {
      _activeProfileId = profileId;
      await _save();
      notifyListeners();
    }
  }

  Future<void> addProfile({required String name, required String avatarEmoji}) async {
    if (_profiles.length >= 6) return;
    final cleanName = name.trim().isEmpty ? 'Learner ${_profiles.length + 1}' : name.trim();
    final id = 'p_${DateTime.now().millisecondsSinceEpoch}';
    _profiles.add(
      PlayerProfile(
        id: id,
        name: cleanName,
        avatarEmoji: avatarEmoji,
      ),
    );
    _activeProfileId = id;
    await _save();
    notifyListeners();
  }

  Future<void> deleteProfile(String profileId) async {
    if (_profiles.length <= 1) return;
    _profiles.removeWhere((p) => p.id == profileId);
    if (_activeProfileId == profileId) {
      _activeProfileId = _profiles.first.id;
    }
    await _save();
    notifyListeners();
  }

  /// Marks a letter as introduced (for Sequential Learning & Progress tracking).
  Future<void> markLetterIntroduced(String letter) async {
    final profile = activeProfile;
    final record = profile.mastery[letter];
    if (record != null && !record.introduced) {
      record.introduced = true;
      await _save();
      notifyListeners();
    }
  }

  /// Records a single answer attempt for smart adaptive tracking.
  Future<void> recordLetterAttempt({
    required String letter,
    required bool correctOnFirstTry,
  }) async {
    final profile = activeProfile;
    final record = profile.mastery[letter] ?? LetterMastery(letter: letter);
    record.introduced = true;
    record.attempts += 1;
    if (correctOnFirstTry) {
      record.correctFirstTry += 1;
      record.consecutiveCorrect += 1;
      if (record.consecutiveCorrect >= 2) {
        record.needsPractice = false;
      }
    } else {
      record.incorrectCount += 1;
      record.consecutiveCorrect = 0;
      record.needsPractice = true;
    }
    profile.mastery[letter] = record;
    await _save();
    notifyListeners();
  }

  /// Saves partial checkpoint inside sequential learning so the child can resume cleanly.
  Future<void> saveSequentialCheckpoint(int roundIndex) async {
    activeProfile.currentStageRound = roundIndex;
    await _save();
    notifyListeners();
  }

  /// Completes a learning session (Sequential Stage or Free Practice) and unlocks
  /// badges + next sequential stage based on performance.
  Future<List<BadgeDefinition>> completeSession({
    required bool isSequential,
    int? stageNumber,
    required MiniGameType primaryGame,
    required String primaryLetter,
    required int starsEarned,
    required double accuracy,
  }) async {
    final profile = activeProfile;
    profile.totalStars += starsEarned;
    profile.activitiesCompleted += 1;
    profile.gameCounts[primaryGame.name] = (profile.gameCounts[primaryGame.name] ?? 0) + 1;

    if (isSequential && stageNumber != null) {
      final key = stageNumber.toString();
      final prev = profile.stageBestStars[key] ?? 0;
      if (starsEarned > prev) {
        profile.stageBestStars[key] = starsEarned;
      }

      // Unlock next stage based on actual performance (accuracy >= 50%), not time played!
      if (accuracy >= 0.5 &&
          stageNumber - 1 >= profile.unlockedStageIndex &&
          profile.unlockedStageIndex < kLearningStages.length - 1) {
        profile.unlockedStageIndex = stageNumber;
        final nextStage = kLearningStages[profile.unlockedStageIndex];
        for (final l in nextStage.letters) {
          profile.mastery[l]?.introduced = true;
        }
      }
      profile.currentStageRound = 0;
    } else {
      profile.freePracticeHistory.insert(
        0,
        ActivityHistoryItem(
          mode: 'free',
          gameType: primaryGame.name,
          targetLetter: primaryLetter,
          starsEarned: starsEarned,
          timestampMs: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      if (profile.freePracticeHistory.length > 30) {
        profile.freePracticeHistory = profile.freePracticeHistory.sublist(0, 30);
      }
    }

    final newlyUnlocked = _evaluateBadges(profile);
    await _save();
    notifyListeners();
    return newlyUnlocked;
  }

  List<BadgeDefinition> _evaluateBadges(PlayerProfile profile) {
    final newly = <BadgeDefinition>[];
    void unlock(String id) {
      if (!profile.unlockedBadges.contains(id)) {
        profile.unlockedBadges.add(id);
        final match = kBadgeCatalog.where((b) => b.id == id);
        if (match.isNotEmpty) newly.add(match.first);
      }
    }

    if (profile.activitiesCompleted >= 1) unlock('first_step');
    if (profile.recognisedCount >= 5) unlock('five_letters');
    if (profile.recognisedCount >= 13) unlock('halfway_hero');
    if (profile.recognisedCount >= 26) unlock('az_champion');
    if ((profile.gameCounts[MiniGameType.letterDetective.name] ?? 0) >= 3) {
      unlock('detective_ace');
    }
    if ((profile.gameCounts[MiniGameType.popBalloon.name] ?? 0) >= 3) {
      unlock('balloon_star');
    }
    if ((profile.gameCounts[MiniGameType.letterSorting.name] ?? 0) >= 3) {
      unlock('sorter_pro');
    }

    return newly;
  }

  Future<void> resetActiveProfileProgress() async {
    final current = activeProfile;
    final idx = _profiles.indexWhere((p) => p.id == current.id);
    if (idx != -1) {
      _profiles[idx] = PlayerProfile(
        id: current.id,
        name: current.name,
        avatarEmoji: current.avatarEmoji,
      );
      await _save();
      notifyListeners();
    }
  }
}
