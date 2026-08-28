# Maaki Diary Flutter app

Science-backed parenting companion (0–5 years, India).

## Production (default)

Defaults (no dart-defines required):

- API: `https://maa.yaaro.online`
- Auth: Firebase Google Sign-In (`FIREBASE_CONFIGURED=true`)

```bash
flutter pub get
flutter run
# or
flutter build apk --release
flutter build appbundle --release
```

Explicit production flags:

```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=https://maa.yaaro.online \
  --dart-define=FIREBASE_CONFIGURED=true
```

## Local API + fake auth

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:4001 \
  --dart-define=FIREBASE_CONFIGURED=false
```

## Firebase

Project: **`nurturenest-maaki`**

Client Firebase files are **gitignored** (they embed API keys):

- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- `lib/firebase_options.dart`

Generate locally (keeps keys off GitHub):

```bash
dart pub global activate flutterfire_cli
export PATH="$PATH:$HOME/.pub-cache/bin"
cd frontend
flutterfire configure --project=nurturenest-maaki --platforms=android,ios --yes
```

See `lib/firebase_options.dart.example`. Add release keystore SHA in Firebase before Play Store.

## Tests

```bash
flutter test
flutter analyze
```
