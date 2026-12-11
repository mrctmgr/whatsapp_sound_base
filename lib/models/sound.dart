/// Uygulamadaki tek bir sesi temsil eder.
///
/// Şimdilik sesler uygulamanın içindeki dosyalardan ([asset]) geliyor.
/// 2. adımda Firebase'e geçtiğimizde [url] alanı dolu olacak.
class Sound {
  const Sound({
    required this.id,
    required this.title,
    required this.category,
    this.asset,
    this.url,
    this.tags = const [],
  }) : assert(asset != null || url != null, 'asset veya url gerekli');

  final String id;
  final String title;
  final String category;
  final String? asset;
  final String? url;
  final List<String> tags;

  /// Paylaşılan dosyanın uzantısı (mp3, m4a, ...).
  String get extension {
    final source = asset ?? Uri.parse(url!).path;
    final dot = source.lastIndexOf('.');
    return dot == -1 ? 'mp3' : source.substring(dot + 1);
  }

  factory Sound.fromJson(Map<String, dynamic> json) {
    return Sound(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String? ?? 'Diğer',
      asset: json['asset'] as String?,
      url: json['url'] as String?,
      tags: (json['tags'] as List<dynamic>? ?? const []).cast<String>(),
    );
  }

  /// Başlık, kategori veya etiketlerde arama yapar (Türkçe harf duyarsız).
  bool matches(String query) {
    final q = normalizeTr(query.trim());
    if (q.isEmpty) return true;
    return [title, category, ...tags].any((s) => normalizeTr(s).contains(q));
  }
}

/// Türkçe karakterleri sadeleştirir: "İĞNE" ve "igne" aynı kabul edilir.
String normalizeTr(String input) {
  const map = {
    'İ': 'i',
    'I': 'i',
    'ı': 'i',
    'Ş': 's',
    'ş': 's',
    'Ğ': 'g',
    'ğ': 'g',
    'Ü': 'u',
    'ü': 'u',
    'Ö': 'o',
    'ö': 'o',
    'Ç': 'c',
    'ç': 'c',
  };
  final buffer = StringBuffer();
  for (final ch in input.split('')) {
    buffer.write(map[ch] ?? ch.toLowerCase());
  }
  return buffer.toString();
}
