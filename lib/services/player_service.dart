import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/sound.dart';

/// Aynı anda tek bir sesin çalmasını sağlar.
/// [playingId] çalan sesin id'sini tutar, ekran bunu dinleyerek güncellenir.
class PlayerService {
  PlayerService({AudioPlayer? player}) : _player = player ?? AudioPlayer() {
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        playingId.value = null;
      }
    });
  }

  final AudioPlayer _player;
  final ValueNotifier<String?> playingId = ValueNotifier(null);

  /// Ses çalıyorsa durdurur, çalmıyorsa baştan çalar.
  Future<void> toggle(Sound sound) async {
    if (playingId.value == sound.id) {
      await stop();
      return;
    }
    await _player.stop();
    if (sound.asset != null) {
      await _player.setAsset(sound.asset!);
    } else {
      await _player.setUrl(sound.url!);
    }
    playingId.value = sound.id;
    await _player.seek(Duration.zero);
    _player.play(); // Bitene kadar beklemiyoruz.
  }

  Future<void> stop() async {
    await _player.stop();
    playingId.value = null;
  }

  Future<void> dispose() async {
    playingId.dispose();
    await _player.dispose();
  }
}
