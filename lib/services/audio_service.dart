import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../models/player_profile.dart';

/// Offline audio service playing bundled voice MP3s and gentle synthesized WAV SFX.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  AudioPlayer? _voicePlayer;
  AudioPlayer? _sfxPlayer;
  final Random _random = Random();

  AppSettings _settings = AppSettings();
  bool _initialized = false;

  void updateSettings(AppSettings settings) {
    _settings = settings;
    if (!settings.soundEnabled) {
      stopVoice();
    }
  }

  Future<bool> _ensureInit() async {
    if (!_settings.soundEnabled) return false;
    if (_initialized) return _voicePlayer != null;
    _initialized = true;
    try {
      _voicePlayer = AudioPlayer();
      _sfxPlayer = AudioPlayer();
      await _voicePlayer?.setReleaseMode(ReleaseMode.stop);
      await _sfxPlayer?.setReleaseMode(ReleaseMode.stop);
      return true;
    } catch (_) {
      _voicePlayer = null;
      _sfxPlayer = null;
      return false;
    }
  }

  Future<void> stopVoice() async {
    try {
      await _voicePlayer?.stop();
    } catch (_) {}
  }

  Future<void> playVoiceClip(String clipName) async {
    if (!_settings.soundEnabled) return;
    if (!await _ensureInit()) return;
    try {
      await _voicePlayer?.stop();
      await _voicePlayer?.setVolume(_settings.volume);
      await _voicePlayer?.play(AssetSource('audio/$clipName.mp3'));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Audio clip skipped ($clipName): $e');
      }
    }
  }

  Future<void> playSfx(String sfxName) async {
    if (!_settings.soundEnabled || !_settings.sfxEnabled) return;
    if (!await _ensureInit()) return;
    try {
      await _sfxPlayer?.stop();
      await _sfxPlayer?.setVolume((_settings.volume * 0.85).clamp(0.0, 1.0));
      await _sfxPlayer?.play(AssetSource('audio/$sfxName.wav'));
    } catch (_) {}
  }

  Future<void> playLetterName(String letter) async {
    await playVoiceClip('letter_${letter.toUpperCase()}');
    if (_settings.phonicsHintEnabled && _settings.soundEnabled) {
      await Future<void>.delayed(const Duration(milliseconds: 950));
      await playVoiceClip('phonics_${letter.toUpperCase()}');
    }
  }

  Future<void> playLetterIntro(String letter) async {
    await playVoiceClip('intro_${letter.toUpperCase()}');
  }

  Future<void> playFindPrompt(String letter) =>
      playVoiceClip('find_${letter.toUpperCase()}');

  Future<void> playPopPrompt(String letter) =>
      playVoiceClip('pop_${letter.toUpperCase()}');

  Future<void> playCollectPrompt(String letter) =>
      playVoiceClip('collect_${letter.toUpperCase()}');

  Future<void> playMatchPrompt() => playVoiceClip('mode_match');

  Future<void> playDetectivePrompt() => playVoiceClip('mode_detective');

  Future<void> playPraise() {
    final idx = _random.nextInt(6) + 1;
    return playVoiceClip('praise_$idx');
  }

  Future<void> playTryAgain() {
    final idx = _random.nextInt(3) + 1;
    return playVoiceClip('try_$idx');
  }

  Future<void> playStageComplete() => playVoiceClip('stage_complete');
  Future<void> playWelcome() => playVoiceClip('welcome');
  Future<void> playAzComplete() => playVoiceClip('az_complete');

  Future<void> playPopSfx() => playSfx('sfx_pop');
  Future<void> playChimeSfx() => playSfx('sfx_chime');
  Future<void> playSoftTrySfx() => playSfx('sfx_soft_try');
  Future<void> playCelebrateSfx() => playSfx('sfx_celebrate');
  Future<void> playTapSfx() => playSfx('sfx_tap');
}
