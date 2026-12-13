# API Key Düzeltme Adımları (Kesin Çözüm)

## Sorun
"REQUEST_DENIED: This IP, site or mobile application is not authorized to use this API key. Request received from IP address 203.0.113.10, with empty referer"

**"empty referer"** ifadesi, Application restrictions'ın yanlış ayarlandığını gösteriyor.

## Kesin Çözüm Adımları

### 1. Google Cloud Console'a Giriş
1. https://console.cloud.google.com adresine gidin
2. **Doğru projeyi seçin** (üstteki proje seçici)

### 2. API Key'i Bulun
1. Sol menüden **APIs & Services** → **Credentials**'a gidin
2. API key'inizi listeden bulun
3. Key'in üzerine tıklayarak açın

### 3. Application Restrictions'ı Düzeltin

**⚠️ KRİTİK ADIM:**

1. **"Application restrictions"** bölümüne gidin
2. Şu anda ne seçili olduğunu kontrol edin:
   - ❌ **"HTTP referrers (web sitesi)"** → Bu yanlış! Flutter için çalışmaz
   - ❌ **"IP addresses"** → Bu yanlış! Mobil uygulamalar için çalışmaz
   - ✅ **"None"** → Bu doğru! (Test için)
   - ✅ **"Android apps"** + **"iOS apps"** → Bu da doğru! (Production için)

3. **"None"** seçeneğini seçin (test için)
4. **SAVE** butonuna tıklayın

### 4. API Restrictions'ı Kontrol Edin

1. **"API restrictions"** bölümüne gidin
2. **"Restrict key"** seçili olmalı
3. Şu API'ler seçili olmalı:
   - ✅ **Places API**
   - ✅ **Places API (New)** (varsa)
4. Diğer API'ler seçili olmamalı
5. **SAVE** butonuna tıklayın

### 5. Places API'nin Etkin Olduğunu Kontrol Edin

1. Sol menüden **APIs & Services** → **Library**'e gidin
2. Arama kutusuna **"Places API"** yazın
3. **Places API**'yi seçin
4. Sayfanın üstünde **"ENABLE"** veya **"ENABLED"** yazıyor mu kontrol edin
5. Eğer **"DISABLE"** yazıyorsa, **"ENABLE"** butonuna tıklayın

### 6. Bekleyin ve Test Edin

1. Değişikliklerin yayılması için **10-15 dakika bekleyin**
2. Uygulamayı **tamamen kapatın** (arka planda çalışmamalı)
3. Uygulamayı **yeniden başlatın**
4. Arama ekranında test edin

## Alternatif: Yeni API Key Oluşturma

Eğer yukarıdaki adımlar işe yaramazsa, yeni bir API key oluşturun:

### Adımlar:

1. **APIs & Services** → **Credentials**
2. **+ CREATE CREDENTIALS** → **API key**
3. Yeni key oluşturulacak, hemen **"Restrict key"** butonuna tıklayın
4. **Application restrictions**: **None** seçin
5. **API restrictions**: **Restrict key** → Sadece **Places API** ve **Places API (New)** seçin
6. **SAVE**
7. Yeni key'i kopyalayın
8. `lib/features/map/data/places_repository.dart` dosyasında:
   ```dart
   const String _googlePlacesApiKey = 'YENİ_KEY_BURAYA';
   ```
9. Uygulamayı yeniden başlatın

## Kontrol Listesi

Değişikliklerden sonra şunları kontrol edin:

- [ ] Application restrictions: **None** seçili
- [ ] API restrictions: **Restrict key** → Sadece **Places API** seçili
- [ ] Places API: **ENABLED** durumunda
- [ ] 10-15 dakika beklendi
- [ ] Uygulama tamamen kapatıldı ve yeniden başlatıldı

## Hata Devam Ederse

Eğer tüm adımları yaptıktan sonra hala aynı hata alıyorsanız:

1. **Farklı bir Google hesabı** ile API key oluşturmayı deneyin
2. **Farklı bir Google Cloud projesi** oluşturun
3. **Yeni bir API key** oluşturun ve yukarıdaki adımları tekrar uygulayın

## Debug

Değişikliklerden sonra debug loglarında şunu görmelisiniz:

```
PlacesRepository: Response status - OK
PlacesRepository: isOkay - true
PlacesRepository: 5 sonuç bulundu
```

Eğer hala "REQUEST_DENIED" görüyorsanız, Application restrictions hala yanlış ayarlanmış demektir.

