import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

/// Plays short sounds made by the app itself.
class SoundPlayer {
  AudioPlayer? _player;

  /// Starts [wav] from the beginning, replacing anything already playing.
  /// Other apps' music is only turned down, not stopped.
  Future<void> play(Uint8List wav) async {
    final player = _player ??= AudioPlayer();
    await player.stop();
    await player.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          audioFocus: AndroidAudioFocus.gainTransientMayDuck,
        ),
      ),
    );
    await player.play(BytesSource(wav, mimeType: 'audio/wav'));
  }

  Future<void> stop() async => _player?.stop();

  Future<void> dispose() async => _player?.dispose();
}
