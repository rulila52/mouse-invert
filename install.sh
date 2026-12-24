#!/bin/bash
# Установка MouseInvert в /Applications
# Порядок важен: сначала установка, потом выдача Accessibility-доступа.
set -e
cd "$(dirname "$0")"

SRC=build/MouseInvert.app
DEST=/Applications/MouseInvert.app

if [ ! -d "$SRC" ]; then
  echo "❌ $SRC не найден. Сначала выполни ./build.sh"
  exit 1
fi

# Останавливаем запущенный инстанс (любой, из build/ или из /Applications)
killall MouseInvert 2>/dev/null || true
sleep 0.5

echo "→ Копирую в $DEST ..."
rm -rf "$DEST"
cp -R "$SRC" "$DEST"

# Обновляем запись в LaunchServices, чтобы finder/open видели новую копию
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$DEST"

echo "→ Запускаю..."
open "$DEST"

cat <<'NOTE'

✅ Установлено: /Applications/MouseInvert.app

Дальнейшие обновления:
  ./build.sh && ./install.sh

Если просили Accessibility-доступ (Системные настройки →
Конфиденциальность и безопасность → Универсальный доступ),
выдай его именно для /Applications/MouseInvert.app.
Если Earlier-копия была в списке — удали её кнопкой «–».
NOTE
