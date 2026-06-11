# Kalori Takip Uygulaması

Mobil Programlama dersi dönem sonu projesi.
Günlük yenen ürünlerin kalorilerini takip eden Flutter uygulaması.

## Proje Kriterlerini Karşılama Durumu

| Kriter | Karşılanma Şekli |
|---|---|
| En az 3 ekran | 4 ekran: Ana Sayfa, Arama, Porsiyon/Ekleme, Geçmiş |
| Veritabanı | Yerel SQLite (sqflite paketi) — ekleme, listeleme, silme, gruplama |
| API entegrasyonu | Open Food Facts API (ücretsiz, anahtarsız) — ürün arama ve kalori bilgisi |
| UX/UI | Material 3 tasarım, ilerleme çubuğu, hızlı porsiyon seçimi, boş durum mesajları |
| Kod düzeni | Tüm sınıf ve fonksiyonlar Türkçe açıklama satırlarıyla belgelenmiştir |

## Kurulum

1. Yeni bir Flutter projesi oluşturun:
   ```
   flutter create kalori_takip
   ```
2. Bu klasördeki `pubspec.yaml` dosyasını ve `lib/` klasörünün tamamını
   oluşturulan projenin üzerine kopyalayın (var olanların yerine).
3. Bağımlılıkları indirin:
   ```
   flutter pub get
   ```
4. Android için internet izni: `android/app/src/main/AndroidManifest.xml`
   dosyasında `<manifest>` etiketinin hemen içine şu satırı ekleyin:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
   (Debug modda genelde otomatik vardır, release derlemesi için şarttır.)
5. Çalıştırın:
   ```
   flutter run
   ```

## Dosya Yapısı

```
lib/
├── main.dart                      # Giriş noktası, tema tanımı
├── models/
│   └── yiyecek.dart               # Yiyecek ve ArananUrun model sınıfları
├── services/
│   ├── veritabani_servisi.dart    # SQLite CRUD işlemleri (singleton)
│   └── api_servisi.dart           # Open Food Facts API istemcisi
└── screens/
    ├── ana_sayfa.dart             # 1. Ekran: günlük özet + liste
    ├── arama_ekrani.dart          # 2. Ekran: API ile ürün arama
    ├── ekleme_ekrani.dart         # 3. Ekran: gramaj girişi + kayıt
    └── gecmis_ekrani.dart         # 4. Ekran: günlere göre toplamlar
```

## Kullanılan Teknolojiler

- **Flutter / Dart** — çapraz platform mobil geliştirme
- **sqflite** — yerel SQLite veritabanı
- **http** — REST API istekleri
- **shared_preferences** — günlük kalori hedefinin kalıcı saklanması
- **intl** — Türkçe tarih biçimlendirme
- **Open Food Facts API** — ürün ve besin değeri verisi
  (https://tr.openfoodfacts.org — ücretsiz, API anahtarı gerektirmez)
