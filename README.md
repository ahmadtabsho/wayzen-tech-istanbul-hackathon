# 🚗 Wayzen – AI-Powered Accessible Parking Assistant
### Tech Istanbul Hackathon Project

Wayzen, büyük şehirlerde özellikle **engelli bireyler**, **yaşlılar**, **bebek arabası kullananlar** ve **zamana duyarlı sürücüler** için park yeri bulma sürecini daha **erişilebilir, öngörülebilir ve akıllı** hale getiren yapay zekâ destekli bir mobil asistandır.

Bu proje, **Tech Istanbul Hackathon** kapsamında geliştirilmiştir.

---

## 🎯 Problem Tanımı

Büyük şehirlerde park yeri bulmak:
- Zaman kaybına,
- Trafik yoğunluğuna,
- Engelli bireyler için ciddi erişilebilirlik sorunlarına
neden olmaktadır.

Mevcut navigasyon uygulamaları:
- Gerçek zamanlı park doluluk bilgisini yeterince sunmaz
- Erişilebilir park alanlarını önceliklendirmez
- Kullanıcı profiline göre akıllı yönlendirme yapmaz

---

## 💡 Çözüm: Wayzen

Wayzen;
- **Canlı şehir verilerini**
- **Yapay zekâ tahmin modellerini**
- **Kullanıcı profiline duyarlı yönlendirmeyi**

birleştirerek **akıllı park önerileri** sunar.

### Wayzen ne yapar?
- Kullanıcının konumunu analiz eder
- Yakındaki park alanlarını listeler
- Doluluk tahmini yapar
- Erişilebilir park alanlarını önceliklendirir
- Alternatif ulaşım (toplu taşıma, yürüme) önerileri sunar

---

## 🧠 Yapay Zekâ & Akıllı Sistemler

Wayzen’de AI aşağıdaki alanlarda kullanılır:

### 🔹 Park Doluluk Tahmini
- Geçmiş doluluk verileri
- Zaman (saat, gün)
- Lokasyon yoğunluğu  
kullanılarak park alanlarının doluluk ihtimali tahmin edilir.

### 🔹 Akıllı Yönlendirme
- Kullanıcının ihtiyacına göre (engelli, zaman kısıtı vb.)
- En uygun park alanı veya alternatif rota önerilir.

### 🔹 Kural + Veri Hibrit Yaklaşımı
- Klasik navigasyon + AI destekli karar mekanizması
- Daha güvenilir ve açıklanabilir sonuçlar

---

## 📱 Uygulama Özellikleri

- 🚘 Harita tabanlı park keşfi
- ♿ Erişilebilir park alanları önceliği
- ⏱️ Zaman bazlı doluluk tahmini
- 🔔 Bildirim & yönlendirme sistemi
- 🧭 Alternatif ulaşım önerileri
- 🌙 Modern ve sade kullanıcı arayüzü

---

## 🛠️ Teknoloji Yığını

### Frontend
- **Flutter**
- Material & Custom UI Components

### Backend / Data
- Şehir açık veri servisleri (örn. belediye API’leri)
- REST tabanlı veri akışı

### AI / Logic
- Kural tabanlı önceliklendirme
- Tahmin & skorlamaya dayalı karar mekanizması

---

## 🧪 Demo Akışı (Hackathon)

1. Uygulama açılır (Splash & Onboarding)
2. Kullanıcı profili belirlenir
3. Harita üzerinde park alanları gösterilir
4. AI destekli öneri sunulur
5. Kullanıcı yönlendirilir veya alternatif öneri alır

---

## 🔐 Güvenlik & Gizlilik

- API anahtarları repoya **eklenmez**
- Hassas bilgiler `.env` veya platform-specific config ile yönetilir
- Örnek kurulum ve anahtar ayarları `/docs` altında yer alır

---

## 🚀 Kurulum

> Flutter SDK yüklü olmalıdır.

Önce `android/app/src/main/AndroidManifest.xml` ve `ios/Runner/AppDelegate.swift` içindeki `YOUR_GOOGLE_MAPS_API_KEY` değerini kendi Google Maps anahtarınızla değiştirin.

```bash
flutter pub get
flutter run --dart-define=GOOGLE_PLACES_API_KEY=YOUR_KEY
```
---

## 📄 License

This project is licensed under the **MIT License**.  
See the [LICENSE](LICENSE) file for details.
