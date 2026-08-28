#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../frontend"
flutter pub get
flutter build apk --release \
  --dart-define=API_BASE_URL=https://maa.yaaro.online \
  --dart-define=FIREBASE_CONFIGURED=true
echo "APK: build/app/outputs/flutter-apk/app-release.apk"
