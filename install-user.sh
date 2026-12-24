#!/bin/bash
# Установка MouseInvert для пользователя (из release zip):
# копирует приложение в /Applications, сбрасывает протухшие разрешения
# Accessibility и перезапускает его.
set -e

# Папка, где лежит сам скрипт (рядом с ним в zip должен быть MouseInvert.app)
DIR="$(cd "$(dirname "$0")" && pwd)"
SRC="$DIR/MouseInvert.app"
DEST=/Applications/MouseInvert.app
BUNDLE_ID=com.local.MouseInvert

if [ ! -d "$SRC" ]; then
  echo "❌ MouseInvert.app не найден рядом со скриптом."
  echo "   Распакуй zip полностью и запускай install.sh из папки с приложением."
  exit 1
fi

# Останавливаем запущенный инстанс
killall MouseInvert 2>/dev/null || true
sleep 0.5

echo "→ Копирую в $DEST ..."
if ! cp -R "$SRC" "$DEST" 2>/dev/null; then
  echo "→ Нужны права администратора:"
  sudo cp -R "$SRC" "$DEST"
fi

# Обновляем запись в LaunchServices
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$DEST"

# Пересборка/обновление меняет подпись бинарника и «протухает» старый
# grant TCC (свитч горит, но прав нет). Сбрасываем записи Accessibility
# для bundle ID — их нужно будет выдать заново.
echo "→ Сбрасываю старые разрешения Accessibility..."
tccutil reset Accessibility "$BUNDLE_ID" 2>/dev/null || true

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
  tccutil reset Accessibility com.local.MouseInvert
NOTE
