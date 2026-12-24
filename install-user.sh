#!/bin/bash
# Установка MouseInvert для пользователя (из release zip):
# копирует приложение в /Applications, сбрасывает протухшие разрешения
# Accessibility и перезапускает его.
set -e

# Папка, где лежит сам скрипт (рядом с ним в zip должен быть MouseInvert.app)
DIR="$(cd "$(dirname "$0")" && pwd)"
SRC="${1:-$DIR/MouseInvert.app}"
DEST=/Applications/MouseInvert.app
BUNDLE_ID=com.local.MouseInvert

if [ ! -d "$SRC" ]; then
  echo "❌ MouseInvert.app не найден: $SRC"
  echo "   Собери приложение или распакуй ZIP полностью."
  exit 1
fi

# Validate both bundles before replacing the installed copy.
SRC_ID=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$SRC/Contents/Info.plist")
[ "$SRC_ID" = "$BUNDLE_ID" ] || { echo "Unexpected source bundle identifier." >&2; exit 1; }
if [ -L "$DEST" ]; then
  echo "Refusing to replace a symbolic link." >&2; exit 1
fi
if [ -e "$DEST" ]; then
  ID=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$DEST/Contents/Info.plist")
  [ "$ID" = "$BUNDLE_ID" ] || { echo "Destination belongs to another application." >&2; exit 1; }
fi

# Stop the old instance, and do not replace a bundle while it is running.
PATTERN='/MouseInvert\.app/Contents/MacOS/MouseInvert$'
pkill -TERM -f "$PATTERN" 2>/dev/null || true
for i in 1 2 3 4 5; do
  pgrep -f "$PATTERN" >/dev/null || break
  sleep 0.3
done
if pgrep -f "$PATTERN" >/dev/null; then
  echo "Quit MouseInvert first." >&2; exit 1
fi

# Stage a complete bundle so an update never nests .app inside .app.
# If Applications is not writable, Finder can perform the installation with authorization.
STAGE=$(mktemp -d /Applications/.mouse-invert.XXXXXX) || {
  echo "Cannot write to /Applications; install the app through Finder." >&2
  exit 1
}
trap 'if [ -d "$STAGE/previous.app" ] && [ ! -e "$DEST" ]; then mv "$STAGE/previous.app" "$DEST"; fi; rm -rf "$STAGE"' EXIT
ditto "$SRC" "$STAGE/MouseInvert.app"
if [ -d "$DEST" ]; then mv "$DEST" "$STAGE/previous.app"; fi
mv "$STAGE/MouseInvert.app" "$DEST"

# Обновляем запись в LaunchServices
if ! /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$DEST"; then
  echo "Warning: could not refresh Launch Services registration." >&2
fi

# Пересборка/обновление меняет подпись бинарника и «протухает» старый
# grant TCC (свитч горит, но прав нет). Сбрасываем записи Accessibility
# для bundle ID — их нужно будет выдать заново.
echo "→ Сбрасываю старые разрешения Accessibility..."
if ! tccutil reset Accessibility "$BUNDLE_ID"; then
  echo "Warning: Accessibility reset failed; remove only MouseInvert from Accessibility settings if necessary." >&2
fi

echo "→ Запускаю..."
open "$DEST"

cat <<'NOTE'

✅ MouseInvert установлен: /Applications/MouseInvert.app

Последний шаг — выдача доступа (нужен один раз):
  1. Системные настройки → Конфиденциальность и безопасность →
     Универсальный доступ
  2. Включи свитч MouseInvert
  3. Перезапусти приложение (Выйти в меню → открыть заново)

При каждом обновлении версии повторить этот же шаг:
  Запусти install.sh повторно; старое разрешение будет сброшено автоматически.
NOTE
