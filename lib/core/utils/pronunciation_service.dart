import 'dart:async';

import 'package:just_audio/just_audio.dart';

/// Plays word pronunciation audio when a bundled asset or remote audio URL
/// is available, handling replay reset, cancellation, timeout, and safe
/// disposal cleanly.
class PronunciationService {
  PronunciationService({
    this.loadTimeout = const Duration(seconds: 8),
  });

  final Duration loadTimeout;
  AudioPlayer? _player;
  bool _disposed = false;
  int _playbackToken = 0;

  Future<bool> playAudio(String? audioUrl) async {
    if (_disposed) return false;
    final source = audioUrl?.trim() ?? '';
    if (source.isEmpty) return false;

    final resolved = _parseSource(source);
    if (resolved == null) return false;

    final token = ++_playbackToken;

    try {
      final player = _player ??= AudioPlayer();

      // Always stop prior playback so `just_audio`'s `playing` flag resets
      // after a completed clip; otherwise the 2nd+ `play()` returns instantly.
      await player.stop();
      if (_disposed || token != _playbackToken) return false;

      switch (resolved.kind) {
        case _AudioKind.asset:
          await player.setAsset(resolved.path).timeout(loadTimeout);
        case _AudioKind.remoteUrl:
          await player.setUrl(resolved.path).timeout(loadTimeout);
        case _AudioKind.localFile:
          await player.setFilePath(resolved.path).timeout(loadTimeout);
      }

      if (_disposed || token != _playbackToken) return false;
      await player.seek(Duration.zero);
      if (_disposed || token != _playbackToken) return false;

      await player.play();
      // Reset player state after playback finishes so subsequent plays start clean.
      if (!_disposed && token == _playbackToken) {
        await player.stop();
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    _playbackToken++;
    if (_disposed) return;
    try {
      await _player?.stop();
    } catch (_) {
      // Safe no-op.
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    _playbackToken++;
    final player = _player;
    _player = null;
    try {
      await player?.dispose();
    } catch (_) {
      // Safe no-op on shutdown.
    }
  }

  _ParsedAudioSource? _parseSource(String source) {
    final uri = Uri.tryParse(source);
    if (uri == null) return null;

    if (uri.scheme == 'https' || uri.scheme == 'http') {
      return uri.host.isNotEmpty
          ? _ParsedAudioSource(_AudioKind.remoteUrl, uri.toString())
          : null;
    }
    if (uri.scheme == 'file') {
      return _ParsedAudioSource(_AudioKind.localFile, uri.toFilePath());
    }
    if (uri.scheme == 'asset') {
      final path = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
      return path.isNotEmpty
          ? _ParsedAudioSource(_AudioKind.asset, path)
          : null;
    }
    if (!uri.hasScheme && source.startsWith('assets/')) {
      return _ParsedAudioSource(_AudioKind.asset, source);
    }
    return null;
  }
}

enum _AudioKind { asset, remoteUrl, localFile }

class _ParsedAudioSource {
  const _ParsedAudioSource(this.kind, this.path);

  final _AudioKind kind;
  final String path;
}
