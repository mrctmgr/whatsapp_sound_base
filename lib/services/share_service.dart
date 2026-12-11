import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/sound.dart';

/// Bir sesi geçici bir dosyaya yazıp telefonun paylaşım menüsünü açar.
///
/// WhatsApp'ın uygulamaların doğrudan sohbete mesaj atmasına izin veren bir
/// API'si yok. Bu yüzden paylaşım menüsünü açıyoruz, kullanıcı WhatsApp'ı ve
/// sohbeti seçiyor. Piyasadaki benzer uygulamalar da böyle çalışır.
class ShareService {
  ShareService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<ShareResult> shareSound(Sound sound, {Rect? origin}) async {
    final file = await _prepareFile(sound);
    return SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: _mimeType(sound.extension))],
        // iPad'de menünün nereden açılacağı (yoksa iPad'de çöker).
        sharePositionOrigin: origin,
      ),
    );
  }

  Future<File> _prepareFile(Sound sound) async {
    final dir = await getTemporaryDirectory();
    // Dosya adı WhatsApp'ta görünür, o yüzden okunur bir isim veriyoruz.
    final file = File(
      '${dir.path}/${_safeName(sound.title)}.${sound.extension}',
    );
    if (await file.exists()) return file;

    if (sound.asset != null) {
      final data = await rootBundle.load(sound.asset!);
      await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
    } else {
      final response = await _client.get(Uri.parse(sound.url!));
      if (response.statusCode != 200) {
        throw HttpException('Ses indirilemedi (${response.statusCode})');
      }
      await file.writeAsBytes(response.bodyBytes, flush: true);
    }
    return file;
  }

  static String _safeName(String title) => title
      .replaceAll(RegExp(r'[^\w\sçğıöşüÇĞİÖŞÜ-]'), '')
      .trim()
      .replaceAll(RegExp(r'\s+'), '_');

  static String _mimeType(String ext) => switch (ext.toLowerCase()) {
    'm4a' || 'aac' => 'audio/aac',
    'ogg' || 'opus' => 'audio/ogg',
    'wav' => 'audio/wav',
    _ => 'audio/mpeg',
  };
}
