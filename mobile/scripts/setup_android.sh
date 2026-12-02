#!/usr/bin/env bash
# Genera la carpeta android/ con application id com.agroacopio.productor,
# habilita el permiso INTERNET (también en release) y el tráfico http al servidor local.
set -e
cd "$(dirname "$0")/.."
cp -r lib /tmp/agro_lib_bak && cp pubspec.yaml /tmp/agro_pubspec_bak
flutter create --platforms=android --org com.agroacopio --project-name productor .
rm -rf lib && cp -r /tmp/agro_lib_bak lib && cp /tmp/agro_pubspec_bak pubspec.yaml
rm -rf test /tmp/agro_lib_bak /tmp/agro_pubspec_bak
M=android/app/src/main/AndroidManifest.xml
grep -q 'android.permission.INTERNET' "$M" || sed -i 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <application#' "$M"
grep -q usesCleartextTraffic "$M" || sed -i 's#<application#<application android:usesCleartextTraffic="true"#' "$M"
flutter pub get
dart run build_runner build --delete-conflicting-outputs
echo "Listo. Ejecute: flutter run --dart-define=PB_URL=http://10.0.2.2:8090"
