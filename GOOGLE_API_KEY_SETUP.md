# Google Places API Key Kurulum Rehberi

## Sorun
API key istekleri "REQUEST_DENIED" hatası veriyor: "This IP, site or mobile application is not authorized to use this API key"

## Çözüm Adımları

### 1. Google Cloud Console'a Giriş
1. https://console.cloud.google.com adresine gidin
2. Projenizi seçin

### 2. Places API'yi Etkinleştirin
1. Sol menüden **APIs & Services** → **Library**'e gidin
2. Arama kutusuna "Places API" yazın
3. **Places API**'yi seçin ve **Enable** butonuna tıklayın
4. Aynı şekilde **Places API (New)** varsa onu da etkinleştirin

### 3. API Key Kısıtlamalarını Ayarlayın

#### Seçenek 1: Test İçin (Hızlı Çözüm)
1. **APIs & Services** → **Credentials**'a gidin
2. API key'inizi seçin
3. **Application restrictions** bölümünde:
   - **None** seçin (Test için)
4. **API restrictions** bölümünde:
   - **Restrict key** seçin
   - **Places API** ve **Places API (New)** seçin
5. **Save** butonuna tıklayın
6. 5-10 dakika bekleyin (değişikliklerin yayılması için)

#### Seçenek 2: Production İçin (Güvenli)
1. **APIs & Services** → **Credentials**'a gidin
2. API key'inizi seçin
3. **Application restrictions** bölümünde:
   - **Android apps** seçin
   - **+ Add an item** butonuna tıklayın
   - **Package name**: `com.cominx.wayzen`
   - **SHA-1 certificate fingerprint**: Debug için aşağıdaki komutu çalıştırın:
     ```bash
     keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
     ```
     SHA-1 değerini kopyalayıp yapıştırın
   - **+ Add an item** ile iOS apps ekleyin
   - **Bundle ID**: `com.example.parkingApp`
4. **API restrictions** bölümünde:
   - **Restrict key** seçin
   - **Places API** ve **Places API (New)** seçin
5. **Save** butonuna tıklayın

### 4. IP Kısıtlamasını Kaldırın
⚠️ **ÖNEMLİ**: Mobil uygulamalar için IP kısıtlaması kullanmayın!

Eğer **HTTP referrers (web sitesi)** veya **IP addresses** kısıtlaması varsa:
1. **Application restrictions** bölümünde **None** seçin (test için)
2. Ya da **Android apps** / **iOS apps** kullanın

### 5. API Key'i Kontrol Edin

⚠️ **GÜVENLİK ÖNEMLİ**: API key'inizi asla code'a hardcoded olarak yazmayın.
Bunun yerine:
- **Android**: `local.properties` veya Build Configuration'dan yükleyin
- **iOS**: `xcconfig` dosyası veya environment variable kullanın
- **Dart**: `String.fromEnvironment('GOOGLE_PLACES_API_KEY')` kullanın

### 6. Test
1. Değişikliklerden sonra 5-10 dakika bekleyin
2. Uygulamayı yeniden başlatın
3. Arama ekranında test edin
4. Debug loglarını kontrol edin:
   ```
   PlacesRepository: Response status - OK
   PlacesRepository: isOkay - true
   ```

## Hata Ayıklama

Eğer hala "REQUEST_DENIED" hatası alıyorsanız:

1. **API Key'in doğru olduğundan emin olun**
   - `lib/features/map/data/places_repository.dart` dosyasındaki key'i kontrol edin

2. **Places API'nin etkin olduğundan emin olun**
   - Google Cloud Console → APIs & Services → Enabled APIs
   - "Places API" listede olmalı

3. **Billing hesabının aktif olduğundan emin olun**
   - Google Cloud Console → Billing
   - Aktif bir billing hesabı olmalı (ücretsiz tier yeterli)

4. **API Key kısıtlamalarını kontrol edin**
   - Application restrictions: None veya Android/iOS apps
   - API restrictions: Places API seçili olmalı

## Notlar

- Değişikliklerin yayılması 5-10 dakika sürebilir
- Production için mutlaka Application restrictions kullanın
- IP kısıtlaması mobil uygulamalar için uygun değildir
- Her platform için ayrı API key kullanmak daha güvenlidir

