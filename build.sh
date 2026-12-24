#!/bin/bash
set -e
cd "$(dirname "$0")"

APP=build/MouseInvert.app

# Закрываем запущенное приложение, иначе бинарник не перезапишется
killall MouseInvert 2>/dev/null || true

mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Info.plist "$APP/Contents/Info.plist"
cp AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

# Кэш модулей держим локально, чтобы не зависеть от ~/.cache
export CLANG_MODULE_CACHE_PATH="$PWD/build/.modulecache"

# Активный SDK может не совпадать по версии с компилятором CLT —
# перебираем установленные SDK, пока компиляция не пройдёт
SDKS=(/Library/Developer/CommandLineTools/SDKs/MacOSX*.sdk)
for sdk in "${SDKS[@]}" $(xcrun --show-sdk-path 2>/dev/null); do
  [ -d "$sdk" ] || continue
  if swiftc -sdk "$sdk" -parse-as-library MouseInvert.swift \
      -o "$APP/Contents/MacOS/MouseInvert" 2>/dev/null; then
    echo "✅ Сборка завершена ($sdk)"
    open "$APP"
    exit 0
  fi
done

# Последний заход — без явного SDK, чтобы показать настоящую ошибку
swiftc -parse-as-library MouseInvert.swift -o "$APP/Contents/MacOS/MouseInvert"
echo "✅ Сборка завершена"
open "$APP"
