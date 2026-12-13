# Production API Key Güvenlik Ayarları

## ⚠️ Önemli: Şu Anda Test Modunda

Şu anda API key'iniz **"Application restrictions: None"** olarak ayarlı. Bu test için uygun ama **production için güvenli değil**.

## Production İçin Güvenli Ayarlar

### 1. Google Cloud Console'da API Key'i Düzenleyin

1. **APIs & Services** → **Credentials**
2. API key'inizi seçin
3. **"Application restrictions"** bölümünde:

#### Android İçin:
- **"Android apps"** seçin
- **+ Add an item** butonuna tıklayın
- **Package name**: `com.cominx.wayzen`
- **SHA-1 certificate fingerprint**: Debug ve Release için ayrı ayrı ekleyin

**Debug SHA-1 almak için:**
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

**Release SHA-1 almak için:**
```bash
keytool -list -v -keystore /path/to/your/release.keystore -alias your-key-alias
```

#### iOS İçin:
- **"iOS apps"** seçin
- **+ Add an item** butonuna tıklayın
- **Bundle ID**: `com.example.parkingApp` (veya gerçek bundle ID'niz)

### 2. API Restrictions

- **"Restrict key"** seçili olmalı
- Sadece **"Places API"** ve **"Places API (New)"** seçili olmalı

### 3. Save ve Test

1. **SAVE** butonuna tıklayın
2. 10-15 dakika bekleyin
3. Uygulamayı test edin

## Notlar

- Debug ve Release için farklı SHA-1'ler eklemeniz gerekebilir
- Her platform için ayrı API key kullanmak daha güvenlidir
- API key'i Git'e commit etmeyin (environment variable kullanın)

## Güvenlik İpuçları

1. **API Key'i kod içinde hardcode etmeyin**
   - Environment variable kullanın
   - Veya secure storage kullanın

2. **Her platform için ayrı key kullanın**
   - Android için bir key
   - iOS için bir key

3. **API restrictions'ı mutlaka kullanın**
   - Sadece ihtiyacınız olan API'leri seçin

4. **Quota limitlerini ayarlayın**
   - Google Cloud Console → APIs & Services → Quotas
   - Günlük/haftalık limitler belirleyin

