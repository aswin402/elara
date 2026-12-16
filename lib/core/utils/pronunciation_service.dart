import 'package:just_audio/just_audio.dart';

/// Plays word pronunciation audio when an audio asset or cached URL is available.
class PronunciationService {
  AudioPlayer? _player;

  Future<bool> playAudio(String? audioUrl) async {
    final source = audioUrl?.trim() ?? '';
    if (source.isEmpty) return false;

    try {
      _player ??= AudioPlayer();
      if (source.startsWith('assets/')) {
        await _player!.setAsset(source);
      } else {
        await _player!.setUrl(source);
      }
      await _player!.play();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> dispose() async {
    await _player?.dispose();
    _player = null;
  }
}
