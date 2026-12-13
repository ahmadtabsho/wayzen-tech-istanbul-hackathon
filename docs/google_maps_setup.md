# Google Maps Kurulum Rehberi (parking_app)

Bu doküman, `parking_app` projesine Google Maps entegrasyonunu adım adım nasıl yapacağınızı anlatır. Hem Android hem iOS için gereken değişiklikleri, sık karşılaşılan hataları ve çözüm yollarını içerir.

Dosyalar
- [pubspec.yaml](pubspec.yaml)
- [android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml)
- [android/app/build.gradle](android/app/build.gradle)
- [ios/Runner/AppDelegate.swift](ios/Runner/AppDelegate.swift)
- [ios/Runner/Info.plist](ios/Runner/Info.plist)

Özet
- `google_maps_flutter` paketini ekleyin.
- Google Cloud Console'dan Android ve iOS için API anahtarları alın (Maps SDK for Android, Maps SDK for iOS).
- AndroidManifest ve iOS AppDelegate / Info.plist içine gerekli anahtar ve izinleri ekleyin.
- Yerel olarak `flutter clean` → `flutter pub get` → (iOS için) `cd ios && pod install` → `flutter run` komutlarını çalıştırın.

## Google Cloud Console'dan API Anahtarı Alma (Adım Adım)

Aşağıdaki adımlar Google Cloud Console üzerinde yeni bir proje oluşturup, Maps SDK'larını etkinleştirip, Android/iOS için API anahtarı oluşturmayı gösterir.

1. Google Cloud Console'a giriş yapın
  - Tarayıcıda https://console.cloud.google.com adresine gidin ve Google hesabınızla oturum açın.

2. Yeni proje oluşturun (veya mevcut bir projeyi seçin)
  - Üstteki proje seçiciye tıklayın (sağ üst köşede proje adı görünür).
  - "New Project" / "Yeni Proje" butonuna tıklayın.
  - Proje adına örn. `parking-app-<your-name>` verin ve `Create` tıklayın.

3. Faturalamayı etkinleştirin
  - Sol menüden `Billing` (Faturalama) bölümüne gidin.
  - Henüz bir fatura hesabınız yoksa bir fatura hesabı oluşturmanız istenir; Maps API'leri için faturalama gereklidir (küçük ücretsiz kota bulunur).

4. Gerekli API'leri etkinleştirin
  - Sol menüden `APIs & Services` → `Library`'e gidin.
  - Arama alanına `Maps SDK for Android` yazın ve çıkan sonuca girip `Enable`/`Etkinleştir` butonuna basın.
  - Aynı şekilde `Maps SDK for iOS` için de aratıp etkinleştirin.
  - Projenizde konum tabanlı ek özellikler kullanacaksanız (Places, Geocoding vb.) ilgili API'leri de etkinleştirin (ör. `Places API`).

5. API Credentials (API Anahtarı) oluşturun
  - `APIs & Services` → `Credentials` sayfasına gidin.
  - `Create Credentials` → `API key` seçin.
  - Oluşan anahtar kısa süre içinde ekranda gösterilir. Bu anahtarı kopyalayın.

6. Anahtar için kısıtlama (Önerilen)
  - `Credentials` sayfasında oluşturduğunuz anahtarı seçin.
  - `Application restrictions` (Uygulama kısıtlamaları) bölümünde platforma göre kısıtlama ekleyin:
    - Android: `Android apps` seçin ve `Package name` + `SHA-1 certificate fingerprint` girin.
     - SHA-1 almak için (macOS/Linux):
      ```bash
      keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
      ```
     - veya Android Studio -> Gradle -> Tasks -> androidSign -> signingReport ile alın.
    - iOS: `iOS apps` seçin ve `Bundle ID` (Xcode'daki `Bundle Identifier`) girin.
    - Eğer test için hızlıca denemek istiyorsanız `None` bırakabilirsiniz fakat üretimde mutlaka kısıtlama uygulayın.
  - `API restrictions` bölümünde `Restrict key` seçin ve yalnızca `Maps SDK for Android` ve/veya `Maps SDK for iOS` seçeneklerini seçin.

7. Anahtarı projenize ekleyin
  - Android: `android/app/src/main/AndroidManifest.xml` içindeki `<application>` etiketine:
    ```xml
    <meta-data android:name="com.google.android.geo.API_KEY" android:value="YOUR_ANDROID_API_KEY" />
    ```
  - iOS: `ios/Runner/AppDelegate.swift` içinde `GMSServices.provideAPIKey("YOUR_IOS_API_KEY")` olarak kullanın ya da `Info.plist` üzerinden yapılandırma tercihlerini uygulayın.

8. Test ve doğrulama
  - Uygulamayı çalıştırın (`flutter run`). Eğer `GoogleMap` boş veya hata gösteriyorsa `flutter run -v` ile detaylı log alın.
  - Eğer `PlatformException(unregistered_view_type, ... google_maps)` benzeri hata alıyorsanız dokümanın önceki bölümündeki noktalara (GeneratedPluginRegistrant, pod install, embedding v2) bakın.

Ek Notlar
 - Her platform için ayrı anahtar oluşturmak güvenlik ve kısıtlama yönetimi açısından daha iyidir.
 - API anahtarlarını kaynak kod depozitolarına (Git) doğrudan koymayın; yerine CI/CD ortam değişkenleri veya platform-specific local config dosyaları kullanın.
 - Anahtarı kısıtlamazsanız kötüye kullanım riski vardır; üretim anahtarlarınızı mutlaka kısıtlayın.


1) Paket ekleme

Projeye `google_maps_flutter` paketini ekleyin. Terminalde proje kökünde çalıştırın:

```bash
flutter pub add google_maps_flutter
```

Ardından bağımlılıkları indirin:

```bash
flutter pub get
```

2) Android kurulumu

- `android/app/src/main/AndroidManifest.xml` içinde `<application>` etiketine API anahtarını ekleyin:

```xml
<application
    android:name="..."
    ...>
    <meta-data
        android:name="com.google.android.geo.API_KEY"
        android:value="YOUR_ANDROID_API_KEY" />
    ...
</application>
```

- Gerekli izinleri ekleyin (genelde `INTERNET` zaten vardır):

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

- `android/app/build.gradle` içinde `minSdkVersion` gereksinimini kontrol edin. Bazı `google_maps_flutter` sürümleri için en az `minSdkVersion 20` gerekebilir. Eğer derleme hatası alırsanız `android/app/build.gradle` içinde `defaultConfig` bölümünü güncelleyin:

```gradle
defaultConfig {
    applicationId "com.example.parking_app"
    minSdkVersion 20 // gerekiyorsa 20-21 yapın
    targetSdkVersion 33
    versionCode 1
    versionName "1.0"
}
```

- Android emulator kullanıyorsanız Google Play görüntüsüne sahip bir AVD seçin (Google Play services yüklü olsun).

3) iOS kurulumu

- Xcode'da `ios/Runner/AppDelegate.swift` (veya Objective-C kullanıyorsanız `AppDelegate.m`) içine Google Maps SDK anahtarını ekleyin.

Swift örneği (`AppDelegate.swift`):

```swift
import UIKit
import Flutter
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("YOUR_IOS_API_KEY")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

- `ios/Runner/Info.plist` içine konum kullanım açıklamalarını ekleyin:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Uygulama bulunduğunuz konuma göre yakındaki parkları göstermek için konumunuzu kullanır.</string>
```

- Pod'ları kurun:

```bash
cd ios
pod install
cd ..
```

4) Derleme & Çalıştırma

Aşağıdaki adımları izleyin:

```bash
flutter clean
flutter pub get
# iOS için
cd ios && pod install && cd ..
flutter run
```

Eğer hata alırsanız `flutter run -v` ile ayrıntılı log alın.

5) Sık karşılaşılan hata: unregistered_view_type (PlatformException)

Hata örneği:

```
PlatformException(unregistered_view_type, A UIKitView widget is trying to create a PlatformView with an unregistered type: <plugins.flutter.io/google_maps>, ...)
```

Bu hatanın nedenleri ve düzeltmeleri:
- iOS tarafında `GeneratedPluginRegistrant.register(with: self)` çağrılmamış olabilir. `AppDelegate` içinde çağrıldığından emin olun.
- Android tarafında eski embedding (v1) kullanıyor olabilirsiniz. `android/app/src/main/kotlin/.../MainActivity.kt` dosyasının `extends FlutterActivity` kullandığından emin olun. `FlutterActivity` otomatik plugin register yapar.
- Plugin’in native tarafı (pods/Gradle) düzgün kurulmamış olabilir: `cd ios && pod install`, `flutter pub get`, `flutter clean` ve yeniden build deneyin.
- Android emulator için Google Play Services yüklü bir AVD kullanın.

6) Güvenlik
- API anahtarlarını kaynak kontrolüne (Git) doğrudan koymayın. Geliştirme için `.gitignore` ile muhtemelen zaten hariç bıraktığınız `ios/Runner/GoogleService-Info.plist` veya özel dosya yok ise manifest içine placeholder olarak bırakıp gerçek anahtarı local olarak ekleyin.

7) Benimle paylaşmanız gerekenler (yardım için gönderin)
- Hangi platformda test ediyorsunuz? (iOS simulator / iOS cihaz / Android emulator / Android cihaz)
- `flutter --version` çıktısı
- Eğer hata alıyorsanız `flutter run -v` terminal çıktısı
- `ios/Runner/AppDelegate.swift` (veya `AppDelegate.m`) ve `android/app/src/main/AndroidManifest.xml` dosyalarının ilgili bölümlerinin anlık içeriği

8) Hızlı çözümler
- Eğer uygulama otomatik olarak çöküyorsa, geçici çözüm olarak haritayı otomatik yüklemeyin (bizim proje için zaten `MapExplorerScreen` placeholder davranışı ekledim). Böylece önce native kurulum tamamlanana kadar uygulama stabil çalışır.

9) Etkinleştirme isteği
Eğer isterseniz ben örnek olarak `AppDelegate.swift` ve `AndroidManifest.xml` içinde placeholder anahtarlarla otomatik bir patch hazırlayıp ekleyebilirim. Bu değişiklikleri yapmamı ister misiniz? (Gerçek anahtarınızı buraya yapıştırmayın; ben placeholder ekleyip talimat vereceğim.)

---
Doküman hazır. Uygulamak istediğiniz platformu söyleyin, örnek native patch'i hazırlayayım.