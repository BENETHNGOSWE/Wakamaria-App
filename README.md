# Wakamaria Point — Android app (v1)

Flutter, one codebase, Android first. No login, no registration: the app reads
the same two public endpoints the website reads.

```
lib/
  config.dart                 the server address (change this before building)
  api.dart                    the two calls
  models.dart                 Match, Slip, SlipDay
  dates.dart                  yesterday / today / tomorrow
  theme.dart                  the website's palette
  widgets/common.dart         pill buttons, badges, cards, states
  screens/predictions_screen.dart   Ben Rule / Grace Rule, results, search
  screens/slips_screen.dart         1.5 / 2 / 3 / 4 odds + High risk 5+
  main.dart                   the shell with the two tabs
```

Endpoints used, both `allow_guest`, so no account is needed anywhere:

```
GET /api/method/wakamaria.api.list_matches
GET /api/method/wakamaria.api.slips?day=YYYY-MM-DD
```

---

## 1. Build it on your Windows machine

```bat
:: Flutter SDK once: https://docs.flutter.dev/get-started/install/windows
flutter doctor

:: create the shell project, then drop these files in
flutter create --org com.wakamaria --project-name wakamaria wakamaria_app
cd wakamaria_app
:: copy lib/ and pubspec.yaml from this folder over the generated ones
flutter pub get
flutter run            :: with a phone plugged in, to see it work
```

Before the first run, open `lib/config.dart` and set your real domain:

```dart
static const String apiBase = 'https://YOUR-DOMAIN.com';
```

It must be **https**. Android blocks plain http in release builds, and the Play
Store rejects it.

## 2. The manifest (needed for release)

`android/app/src/main/AndroidManifest.xml` needs the internet permission above
`<application>` — the generated manifest only has it in the debug variant:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

## 3. Signing key — do this once and keep it safe

```bat
keytool -genkey -v -keystore %USERPROFILE%\wakamaria-upload.jks ^
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Put the values in `android/key.properties` (never commit this file):

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=C:/Users/YOU/wakamaria-upload.jks
```

If that keystore is lost, you can never update the app on Play again. Back it up
outside the project.

## 4. The build

```bat
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab` — that is the file the
Play Console wants.

Optional, if you also want an APK to share directly:

```bat
flutter build apk --release --split-per-abi
```

**Size:** a Flutter release AAB for this app is about **7–9 MB** installed per
device. One dependency only (`http`), no image assets, no fonts bundled. The
Play Store shows the download size, which is smaller than the AAB itself.

## 5. Publishing — what Play asks for

| Item | What to supply |
|---|---|
| App bundle | `app-release.aab` |
| App name | Wakamaria Point |
| Short description | Football predictions and ready-made slips |
| Icon | 512×512 PNG, no transparency |
| Feature graphic | 1024×500 PNG |
| Screenshots | 2+ phone screenshots |
| Privacy policy URL | required — say the app collects nothing, shows odds and predictions, no accounts |
| Data safety form | "No data collected, no data shared" — true of this build |
| Content rating | complete the questionnaire; it is a sports information app, not gambling |
| Target audience | 18+ is safest for a betting-adjacent app |

Two Play policy points that matter for this category: no real-money gambling is
offered inside the app, and the app must not link out to a bookmaker in a way
that makes Google treat it as a gambling app. Keep it as information.

## 6. What v1 deliberately does not have

- No accounts, no login — as asked
- No push notifications (that needs a Firebase project and a server key)
- No offline storage; the app always shows the truth from the site
- No live scores; the list refreshes when you pull down or reopen
