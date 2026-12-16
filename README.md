<div align="center">

# 🚁 Drone Link V2

**Profesyonel Drone Pilotları için Uçtan Uca Uçuş Planlama, Envanter, Güvenlik ve Portföy Yönetim Uygulaması**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.11+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![Supabase](https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)](https://supabase.com/)
[![Riverpod](https://img.shields.io/badge/State-Riverpod%202.6-2D3748?style=for-the-badge)](https://riverpod.dev/)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey?style=for-the-badge)](#kurulum-ve-calistirma)
[![Version](https://img.shields.io/badge/Version-1.0.0%2B1-blue?style=for-the-badge)](#)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](#lisans)

</div>

---

## 📖 Genel Bakış (Overview)

**Drone Link V2**, amatör ve profesyonel İHA (İnsansız Hava Aracı) pilotlarının saha operasyonlarını tek bir karanlık mod (dark-mode) mobil arayüz üzerinden güvenli, düzenli ve mevzuata uygun şekilde yönetmesi için geliştirilmiş kapsamlı bir **Flutter** uygulamasıdır.

**Çözdüğü Problem:** Drone pilotları ekipman takibi (drone & batarya döngüsü), lokasyon keşfi, hava sahası (NOTAM) ve hava durumu kontrolleri, risk analizi, uçuş planlama, uçuş kayıt defteri (logbook) ve çekim portföyü gibi süreçleri genellikle dağınık araçlarda yönetmek zorunda kalır. **Drone Link V2**, tüm bu iş akışlarını **Supabase (PostgreSQL)** destekli tek bir platformda birleştirir.

---

## ✨ Öne Çıkan Özellikler (Features)

- **🔐 Kimlik Doğrulama ve Pilot Profili:** Supabase Auth tabanlı kayıt/giriş akışı; SHGM kayıt numarası, İHA lisans türü/numarası ve toplam uçuş istatistikleri takibi.
- **📊 Pilot Kontrol Paneli (Dashboard):** Tüm operasyonel modüllere hızlı erişim sağlayan merkezi gösterge paneli ve özel gezinme çekmecesi (`DashboardDrawer`).
- **🚁 Drone Envanteri:** Marka, model, seri numarası, ağırlık, maksimum uçuş süresi, rüzgar dayanımı, kamera/gimbal özellikleri ve detay alt sayfaları (`DroneDetailBottomSheet`).
- **🔋 Batarya Yönetimi:** Drone ile eşleştirilmiş bataryaların şarj yüzdesi, sağlık durumu, toplam döngü sayısı ve son kullanım tarihleri takibi.
- **📍 Lokasyon ve Kalkış/İniş Noktaları:** `flutter_map` & `latlong2` destekli harita entegrasyonu, il/ilçe/koordinat kayıtları, güvenli irtifa bilgileri ve favori lokasyonlar.
- **⚠️ Tehlike ve Risk Değerlendirmesi:** Sahadaki fiziksel engellerin (enerji hattı, kule vb.) kaydı, risk seviyesi sınıflandırması ve uçuş öncesi risk değerlendirme formları.
- **🛫 Hava Sahası (NOTAM) ve Hava Durumu:** Hava sahası uyarıları, rüzgar hızı/yönü, hamleli rüzgar, görüş mesafesi, nem ve sıcaklık kayıtları.
- **🗺️ Uçuş Planları ve Uçuş Defteri (Logbook):** Detaylı uçuş planı oluşturma ve planlardan doğrudan uçuş kaydına (`FlightLogFormScreen`) geçiş.
- **🎬 Çekim Listeleri (Shot List):** Prodüksiyon bazlı çekim planları ve sahne/çekim detay yönetimi.
- **🖼️ Medya Galerisi ve Portföy Yönetimi:** Çekilen görsellerin yüklenmesi, galeride listelenmesi ve müşterilere/izleyicilere yönelik küratörlü portföyler oluşturulması.
- **🌙 Modern Karanlık Tema & Animasyonlar:** `Google Fonts (Inter)` tipografisi ve `flutter_animate` mikro animasyonlarıyla tasarlanmış yüksek kontrastlı arayüz.

---

## 📱 Ekran Görüntüleri (Screenshots)

<table>
  <tr>
    <td align="center">
      <img src="docs/screenshots/01_splash_showcase.jpg" width="250" alt="Açılış ve Vitrin Ekranı" /><br />
      <b>1. Açılış & Vitrin Ekranı</b>
    </td>
    <td align="center">
      <img src="docs/screenshots/02_pilot_dashboard.jpg" width="250" alt="Pilot Kontrol Paneli" /><br />
      <b>2. Pilot Kontrol Paneli</b>
    </td>
    <td align="center">
      <img src="docs/screenshots/03_drone_inventory.jpg" width="250" alt="Drone ve Batarya Envanteri" /><br />
      <b>3. Drone & Batarya Envanteri</b>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="docs/screenshots/04_location_map.jpg" width="250" alt="Lokasyon ve Harita" /><br />
      <b>4. Lokasyon & Harita</b>
    </td>
    <td align="center">
      <img src="docs/screenshots/05_flight_plan.jpg" width="250" alt="Uçuş Planı ve Logbook" /><br />
      <b>5. Uçuş Planı & Logbook</b>
    </td>
    <td align="center">
      <img src="docs/screenshots/06_media_portfolio.jpg" width="250" alt="Medya ve Portföy" /><br />
      <b>6. Medya & Portföy</b>
    </td>
  </tr>
</table>

---

## 🛠️ Teknoloji Yığını (Tech Stack)

| Kategori | Teknoloji / Paket | Versiyon |
| :--- | :--- | :--- |
| **Framework & Dil** | Flutter & Dart SDK | Dart `^3.11.4` |
| **State Management** | `flutter_riverpod` | `^2.6.1` |
| **Navigasyon (Routing)** | `go_router` | `^17.5.0` |
| **Backend & Veritabanı** | `supabase_flutter` (PostgreSQL + Auth + Storage) | `^2.17.2` |
| **Harita & Konum** | `flutter_map`, `latlong2` | `^8.3.2`, `^0.10.1` |
| **UI & Animasyon** | `google_fonts`, `flutter_animate`, `cupertino_icons` | `^8.2.1`, `^4.5.2`, `^1.0.8` |
| **Medya & Dosya** | `image_picker`, `url_launcher` | `^1.2.3`, `^6.3.2` |
| **Yerel Depolama & Ortam** | `shared_preferences`, `flutter_dotenv` | `^2.5.5`, `^6.0.1` |
| **Ağ & Tarih Formatlama** | `http`, `intl` | `^1.6.0`, `^0.20.3` |

---

## 🏗️ Proje Mimarisi ve Klasör Yapısı

Uygulama, **Feature-First (Özellik Odaklı)** mimari ve **Riverpod Provider** katmanı üzerine kurulmuştur.

```text
.
├── android/                        # Android platform yapılandırması (Gradle, Manifest)
├── ios/                            # iOS platform yapılandırması (Xcode, Info.plist)
├── images/                         # Uygulama içi statik görsel varlıkları (splash, vitrin)
├── docs/
│   └── screenshots/                # README mobil uygulama ekran görüntüleri
├── veritabani/
│   └── schema.sql                  # 20 tablolu tam PostgreSQL / Supabase veritabanı şeması
├── lib/
│   ├── main.dart                   # Uygulama giriş noktası (.env, Supabase, Riverpod kurulumu)
│   ├── core/
│   │   ├── routes/
│   │   │   └── app_router.dart     # GoRouter tabanlı tüm sayfa rotaları
│   │   ├── services/               # Supabase istemcisi, Auth ve modül bazlı Riverpod provider'ları
│   │   └── theme/
│   │       └── app_theme.dart      # Karanlık tema renk paleti ve tipografi ayarları
│   └── features/
│       ├── auth/                   # Giriş (Login) ve Kayıt (Register) ekranları
│       ├── common/                 # Ortak yardımcı ekranlar
│       ├── dashboard/              # Pilot ana kontrol paneli ve yan menü (Drawer)
│       ├── home/                   # Ana layout, vitrin ve hakkında ekranları
│       ├── inventory/              # Tüm operasyonel modüller (Liste, Form ve Detay ekranları)
│       │   └── widgets/            # Detay alt sayfaları (BottomSheet bileşenleri)
│       ├── profile/                # Pilot profil ve uygulama ayarları
│       ├── showcase/               # Uygulama tanıtım / vitrin ekranı
│       └── splash/                 # Açılış (Splash) ekranı
├── test/                           # Birim ve widget testleri
├── .env.example                    # Örnek ortam değişkenleri şablonu
└── pubspec.yaml                    # Bağımlılık ve varlık tanımları
```

---

## 🚀 Kurulum ve Çalıştırma (Getting Started)

### Ön Gereksinimler
- **Flutter SDK** (`>= 3.x`) ve **Dart SDK** (`^3.11.4`)
- **Android Studio** (Android SDK) ve/veya **Xcode** (iOS için, macOS)
- Aktif bir **[Supabase](https://supabase.com/)** projesi

### 1. Depoyu Klonlayın
```bash
git clone https://github.com/Furk4n3nes/drone-link.git
cd drone-link
```

### 2. Bağımlılıkları Yükleyin
```bash
flutter pub get
```

### 3. Ortam Değişkenlerini (`.env`) Yapılandırın
Proje kök dizinindeki `.env.example` dosyasını `.env` olarak kopyalayın ve kendi Supabase proje bilgilerinizi girin:
```bash
cp .env.example .env
```

`.env` dosya içeriği:
```env
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=your-supabase-anon-key
```

### 4. Supabase Veritabanı Şemasını Oluşturun
Supabase Dashboard üzerinden **SQL Editor** ekranını açın ve [`veritabani/schema.sql`](veritabani/schema.sql) dosyasının içeriğini çalıştırarak tüm tabloları ve ilişkileri oluşturun.

### 5. Uygulamayı Çalıştırın ve Build Alın
```bash
# Geliştirme modunda çalıştırma
flutter run

# Android Release APK oluşturma
flutter build apk --release

# Android App Bundle (Google Play) oluşturma
flutter build appbundle --release

# iOS Release build alma (macOS)
flutter build ios --release
```

---

## 🗄️ Veritabanı Şeması (Supabase / PostgreSQL)

[`veritabani/schema.sql`](veritabani/schema.sql) dosyası, `auth.users` ile ilişkili **20 ilişkisel tablo** içerir:

- **Kullanıcı & Ekipman:** `profiller`, `dronelar`, `bataryalar`
- **Coğrafi & Saha:** `lokasyonlar`, `kalkis_inis_noktalari`, `tehlikeler`
- **Güvenlik & Meteoroloji:** `hava_durumu_kayitlari`, `hava_sahasi_uyarilari`, `risk_degerlendirmeleri`
- **Uçuş Operasyonu:** `ucus_planlari`, `yol_noktalari`, `kontrol_listesi_sablonlari`, `kontrol_listesi_maddeleri`, `ucus_kontrol_sonuclari`, `ucuslar`
- **Prodüksiyon & Portföy:** `cekim_listeleri`, `cekimler`, `medya_dosyalari`, `portfoyler`, `portfoy_medyalari`

---

## 🗺️ Yol Haritası (Roadmap)

- [ ] Canlı meteoroloji API entegrasyonu (anlık rüzgar ve Kp-index verisi)
- [ ] Çevrimdışı (offline-first) uçuş kaydı ve otomatik senkronizasyon
- [ ] PDF formatında uçuş raporu ve risk analizi dışa aktarımı
- [ ] Çoklu dil desteği (Türkçe / İngilizce)

---

## 🤝 Katkıda Bulunma (Contributing)

1. Bu repoyu fork'layın
2. Yeni bir özellik dalı oluşturun (`git checkout -b feat/yeni-ozellik`)
3. Değişikliklerinizi commit'leyin (`git commit -m 'feat: yeni özellik eklendi'`)
4. Dalınızı push'layın (`git push origin feat/yeni-ozellik`)
5. Bir **Pull Request** açın

---

## 📄 Lisans (License)

Bu proje **MIT Lisansı** altında lisanslanmıştır.
