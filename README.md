# G-Ebe

Hamilelik takip ve danışmanlık uygulaması. Flutter ile geliştirilmiştir, backend olarak Firebase kullanır.

## Gereksinimler

Kuruluma başlamadan önce aşağıdakilerin makinenizde yüklü olduğundan emin olun:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Firebase CLI](https://firebase.google.com/docs/cli#install_the_firebase_cli)
- FlutterFire CLI

FlutterFire CLI'yi kurmak için:

```bash
dart pub global activate flutterfire_cli
```

## Kurulum

### 1. Projeyi klonlayın

```bash
git clone <repo-url>
cd gebet
```

### 2. Bağımlılıkları kurun

Aşağıdaki paketler `flutter pub add` ile kurulmalıdır:

```bash
flutter pub add youtube_player_flutter:^9.1.1
flutter pub add flutter_launcher_icons:^0.14.3
flutter pub add iconsax:^0.0.8
flutter pub add table_calendar:^3.2.0
flutter pub add google_sign_in:^6.2.1
flutter pub add firebase_auth:^5.5.2
flutter pub add cloud_firestore:^5.6.6
flutter pub add intl:^0.20.2
flutter pub add shared_preferences:^2.5.3
flutter pub add video_player:^2.9.5
flutter pub add rename_app:^1.6.5
flutter pub add firebase_storage:^12.4.10
flutter pub add image_picker:^1.1.2
flutter pub add timezone:^0.10.1
flutter pub add url_launcher:^6.3.2
flutter pub add mask_text_input_formatter:^2.9.0
flutter pub add firebase_core:^3.15.2
```

Ardından tüm bağımlılıkların indiğinden emin olun:

```bash
flutter pub get
```

### 3. Firebase projesine bağlanma

Proje, FlutterFire CLI üzerinden bir Firebase projesine bağlanır. Terminalde şunu çalıştırın:

```bash
flutterfire configure
```

- Açılan proje listesinden **mevcut Firebase projesini** seçin (yanlışlıkla "create a new project" seçeneğiyle yeni bir proje oluşturmayın).
- Desteklenecek platformları seçin (`android`, `ios`).
- `firebase_options.dart` dosyasının üzerine yazılıp yazılmayacağı sorulursa `yes` deyin.

Bu işlem `lib/firebase_options.dart` dosyasını otomatik oluşturur/günceller ve platforma özel yapılandırma dosyalarını (`google-services.json`, `GoogleService-Info.plist`) projeye ekler.

#### Firebase Console'da etkinleştirilmesi gerekenler

Firebase projesinde aşağıdaki servislerin açık olduğundan emin olun:

- **Authentication** → Sign-in method → **Email/Password** etkin olmalı.
- **Firestore Database** oluşturulmuş olmalı.
- **Storage** oluşturulmuş olmalı (profil fotoğrafı vb. için).

### 4. Firestore Index kurulumu

Uygulama, `appointments` koleksiyonunda `patientId` ve `date` alanlarına göre birleşik (composite) sorgu yaptığı için Firestore'un özel bir index oluşturmasına ihtiyaç vardır.

Aşağıdaki linke tıklayarak Firebase Console'da index'i otomatik doldurulmuş şekilde açın ve **Create Index** butonuna basın:

👉 [Firestore Composite Index Oluştur](https://console.firebase.google.com/v1/r/project/gebe-kaymazkaya/firestore/indexes?create_composite=ClRwcm9qZWN0cy9nZWJlLWtheW1hemtheWEvZGF0YWJhc2VzLyhkZWZhdWx0KS9jb2xsZWN0aW9uR3JvdXBzL2FwcG9pbnRtZW50cy9pbmRleGVzL18QARoNCglwYXRpZW50SWQQARoICgRkYXRlEAEaDAoIX19uYW1lX18QAQ)

> **Not:** Index oluşturulduktan sonra "Building" durumundan "Enabled" durumuna geçmesi birkaç dakika sürebilir. Enabled olmadan sorgular çalışmaz.

### 5. Uygulamayı çalıştırma

```bash
flutter run
```

## Sorun Giderme

**`[core/duplicate-app] A Firebase App named "[DEFAULT]" already exists` hatası alıyorsanız:**

`lib/main.dart` içindeki `main()` fonksiyonunda Firebase initialize kısmını şu şekilde try-catch ile sarmalayın:

```dart
try {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
} on FirebaseException catch (e) {
  if (e.code != 'duplicate-app') rethrow;
}
```

**`API_KEY_INVALID` / `internal-error` hatası alıyorsanız:**

Firebase Console'da Authentication'ın etkinleştirilmediğinden veya `GoogleService-Info.plist` / `google-services.json` dosyalarının yanlış/eski projeye ait olduğundan şüphelenin. `flutterfire configure` komutunu doğru proje seçilerek tekrar çalıştırın.

**Değişiklikler cihazda görünmüyorsa:**

Hot reload (`r`) yeterli olmayabilir, özellikle Firebase initialize veya native tarafı ilgilendiren değişikliklerde tam yeniden başlatma gerekir:

```bash
flutter clean
flutter pub get
flutter run
```