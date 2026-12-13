# API Key Sorun Giderme Rehberi

## Mevcut Sorun
"REQUEST_DENIED: This IP, site or mobile application is not authorized to use this API key"

## Adım Adım Kontrol Listesi

### 1. Google Cloud Console'da API Key Kontrolü

#### A. API Key'in Doğru Projede Olduğundan Emin Olun
1. Google Cloud Console → Proje seçici (üstte)
2. Doğru projeyi seçtiğinizden emin olun
3. APIs & Services → Credentials
4. API key'inizi bulun (Credentials sayfasında listelenir)

#### B. Places API'nin Etkin Olduğunu Kontrol Edin
1. APIs & Services → Library
2. Arama kutusuna "Places API" yazın
3. **Places API** listede görünüyorsa ve "ENABLED" yazıyorsa ✅
4. Eğer görünmüyorsa veya "DISABLE" yazıyorsa:
   - API'yi seçin
   - **ENABLE** butonuna tıklayın
   - 2-3 dakika bekleyin

#### C. API Key Kısıtlamalarını Kontrol Edin

**ÖNEMLİ:** Flutter uygulamaları için Places API istekleri **sunucu tarafı istekler** gibi görünür!

1. Credentials sayfasında API key'inizi seçin
2. **Application restrictions** bölümüne bakın:

   **Eğer "HTTP referrers (web sitesi)" veya "IP addresses" seçiliyse:**
   - ❌ Bu yanlış! Flutter uygulamaları için çalışmaz
   - ✅ **"None"** seçin (test için)
   - Ya da **"Android apps"** + **"iOS apps"** seçin

3. **API restrictions** bölümüne bakın:
   - **"Restrict key"** seçili olmalı
   - **"Places API"** ve **"Places API (New)"** seçili olmalı
   - Diğer API'ler seçili olmamalı (sadece Places API)

#### D. Billing Hesabının Aktif Olduğunu Kontrol Edin
1. Google Cloud Console → Billing
2. Aktif bir billing hesabı olmalı
3. Ücretsiz tier yeterli (aylık $200 kredi)

### 2. Yeni API Key Oluşturma (Alternatif Çözüm)

Eğer mevcut key çalışmıyorsa, yeni bir key oluşturun:

1. APIs & Services → Credentials
2. **+ CREATE CREDENTIALS** → **API key**
3. Yeni key oluşturulacak
4. Key'i seçin ve düzenleyin:
   - **Application restrictions**: **None** (test için)
   - **API restrictions**: **Restrict key** → Sadece **Places API** ve **Places API (New)** seçin
5. **Save**
6. Yeni key'i `lib/features/map/data/places_repository.dart` dosyasındaki `_googlePlacesApiKey` değişkenine yapıştırın

### 3. Test İçin Kısıtlamaları Tamamen Kaldırma

**SADECE TEST İÇİN:**

1. API key'inizi seçin
2. **Application restrictions**: **None** seçin
3. **API restrictions**: **Don't restrict key** seçin (geçici olarak)
4. **Save**
5. 5-10 dakika bekleyin
6. Uygulamayı test edin

**⚠️ UYARI:** Test bittikten sonra mutlaka kısıtlamaları geri ekleyin!

### 4. Debug Loglarını Kontrol Etme

Uygulamayı çalıştırdığınızda şu loglar görünmeli:

```
PlacesRepository: Response status - OK
PlacesRepository: isOkay - true
PlacesRepository: 5 sonuç bulundu
```

Eğer hala "REQUEST_DENIED" görüyorsanız:
- API key'in yanlış olduğundan emin olun
- Places API'nin etkin olduğundan emin olun
- Application restrictions'ın "None" olduğundan emin olun

### 5. Farklı Bir Proje Kullanma

Bazen API key farklı bir projede olabilir:

1. Google Cloud Console'da tüm projelerinizi kontrol edin
2. Her projede API key'leri kontrol edin
3. Doğru projeyi bulun ve o projede Places API'yi etkinleştirin

## Hızlı Test Komutu

Terminal'de şu komutu çalıştırarak API key'inizi test edebilirsiniz:

```bash
curl "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=istanbul&key=YOUR_API_KEY&language=tr"
```

`YOUR_API_KEY` yerine kendi API key'inizi yazın. Eğer bu komut başarılı sonuç döndürüyorsa, API key çalışıyor demektir.

## Son Çare: Yeni API Key Oluştur

1. Yeni bir Google Cloud projesi oluşturun
2. Places API'yi etkinleştirin
3. Yeni bir API key oluşturun
4. Kısıtlamaları "None" yapın (test için)
5. Yeni key'i kodunuza ekleyin

## Destek

Eğer tüm adımları denemenize rağmen sorun devam ediyorsa:
1. Debug loglarının tamamını paylaşın
2. Google Cloud Console ekran görüntülerini paylaşın
3. Hangi adımları denediğinizi belirtin

