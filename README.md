# Viral Sesler

Viral sesleri dinleyip tek dokunuşla WhatsApp sohbetlerine gönderen Flutter uygulaması (Android ve iOS).

## Çalıştırma

```bash
flutter pub get
flutter run
```

Bir Android telefon veya emülatör ya da (Mac'te) iOS simülatörü bağlı olmalı. Paylaşım menüsünün WhatsApp'ı göstermesi için gerçek bir telefonda denemek en iyisi.

## Klasör yapısı

```
lib/
  main.dart                  Uygulamanın girişi, tema
  models/sound.dart          Ses modeli ve Türkçe arama
  data/sound_repository.dart Seslerin kaynağı (şimdilik assets/sounds.json)
  services/player_service.dart  Sesi çalma/durdurma (just_audio)
  services/share_service.dart   Sesi WhatsApp'a gönderme (share_plus)
  screens/home_screen.dart   Ana ekran: arama, kategoriler, liste
  widgets/sound_tile.dart    Listedeki tek bir ses satırı
assets/
  sounds.json                Ses listesi
  sounds/                    Ses dosyaları
```

## Yeni ses eklemek (şimdilik)

1. `.mp3` dosyasını `assets/sounds/` klasörüne koy.
2. `assets/sounds.json` dosyasına bir satır ekle: `id`, `title`, `category`, `asset`, `tags`.

Şu anki dört ses sadece deneme amaçlı üretilmiş tonlardır. Telif hakkı sana ait olmayan sesleri mağaza sürümüne koyma.

## WhatsApp'a gönderme nasıl çalışıyor?

WhatsApp'ın üçüncü parti uygulamaların doğrudan bir sohbete mesaj atmasına izin veren bir API'si yok. Uygulama sesi geçici bir dosyaya yazar ve telefonun paylaşım menüsünü açar. Kullanıcı WhatsApp'ı ve sohbeti seçer.

## Yol haritası

- [x] 1. adım: Ses listesi, arama, kategori, dinleme, WhatsApp'a paylaşım
- [ ] 2. adım: Firebase (Storage, Firestore, Auth), kullanıcı yüklemesi, moderasyon kuyruğu
- [ ] 3. adım: AdMob, gizlilik politikası, ikon, mağaza gönderimi
