#!/bin/bash
# Создание релизного zip: MouseInvert-<версия>.zip с MouseInvert.app внутри
set -e
cd "$(dirname "$0")"

if [ ! -d build/MouseInvert.app ]; then
  echo "❌ build/MouseInvert.app не найден. Сначала выполни ./build.sh"
  exit 1
fi

VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" build/MouseInvert.app/Contents/Info.plist)
ZIP=MouseInvert-$VERSION.zip
TMP=.release-tmp

if [ -f "$ZIP" ]; then
  echo "⚠️  $ZIP уже существует, удаляю..."
  rm "$ZIP"
fi

# zip с флагом -y не разворачивает симлинки; --sequesterRsrc убирает .DS_Store-мусор
ditto -c -k --sequesterRsrc --keepParent build/MouseInvert.app "$ZIP"

# Кладём пользовательский install.sh рядом с приложением в zip:
# установщик сам скопирует .app в /Applications и сбросит TCC
rm -rf "$TMP"
mkdir -p "$TMP"
ditto build/MouseInvert.app "$TMP/MouseInvert.app"
cp install-user.sh "$TMP/install.sh"
ditto -c -k --sequesterRsrc "$TMP" "$ZIP"
rm -rf "$TMP"

echo "✅ Готово: $ZIP"
unzip -l "$ZIP"
