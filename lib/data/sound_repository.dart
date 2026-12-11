import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/sound.dart';

/// Seslerin nereden geldiğini gizleyen arayüz.
///
/// Ekranlar sadece bu arayüzü bilir. 2. adımda [FirebaseSoundRepository]
/// yazıp main.dart'ta değiştirmek yeterli olacak.
abstract class SoundRepository {
  Future<List<Sound>> fetchSounds();
}

/// Sesleri uygulamanın içindeki assets/sounds.json dosyasından okur.
class AssetSoundRepository implements SoundRepository {
  AssetSoundRepository({AssetBundle? bundle, this.path = 'assets/sounds.json'})
    : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String path;

  @override
  Future<List<Sound>> fetchSounds() async {
    final raw = await _bundle.loadString(path);
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Sound.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }
}
