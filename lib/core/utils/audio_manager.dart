import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioManager {
  static final AudioPlayer _bgmPlayer = AudioPlayer();

  static bool sfxEnabled = true;
  static bool bgmEnabled = true;

  /// Starts looping background music
  static Future<void> playBgm() async {
    if (!bgmEnabled) return;
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.play(AssetSource('audio/battle_music.mp3'));
    } catch (e) {
      debugPrint("AudioManager: BGM asset not found or player error (gracefully skipped): $e");
    }
  }

  /// Plays a single sound effect
  static Future<void> playSfx(String fileName) async {
    if (!sfxEnabled) return;
    try {
      // Create a temporary player for overlapping sound effects
      final player = AudioPlayer();
      await player.play(AssetSource('audio/$fileName'));
    } catch (e) {
      debugPrint("AudioManager: SFX asset '$fileName' not found or player error (gracefully skipped): $e");
    }
  }

  /// Stops background music
  static Future<void> stopBgm() async {
    try {
      await _bgmPlayer.stop();
    } catch (e) {
      debugPrint("AudioManager: Error stopping BGM: $e");
    }
  }

  /// Updates sound configurations dynamically
  static void updateSettings({required bool sfx, required bool bgm}) {
    sfxEnabled = sfx;
    bgmEnabled = bgm;

    if (!bgmEnabled) {
      stopBgm();
    } else {
      playBgm();
    }
  }
}
