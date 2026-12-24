#!/bin/bash
# Установка MouseInvert в /Applications
# Порядок важен: сначала установка, потом выдача Accessibility-доступа.
set -e
cd "$(dirname "$0")"

SRC=build/MouseInvert.app
DEST=/Applications/MouseInvert.app
BUNDLE_ID=com.local.MouseInvert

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

# Пересборка swiftc меняет подпись бинарника, и старый grant TCC
# «протухает» (свитч в настройках горит, но прав нет). Сбрасываем
# записи Accessibility для bundle ID — свитч честно гаснет,
# и доступ выдаётся заново для свежей копии.
echo "→ Сбрасываю старые разрешения Accessibility..."
tccutil reset Accessibility "$BUNDLE_ID" 2>/dev/null || true

echo "→ Запускаю..."
open "$DEST"

cat <<'NOTE'

✅ Установлено: /Applications/MouseInvert.app

Дальнейшие обновления:
  ./build.sh && ./install.sh

⚠️ После каждой пересборки сбрасывается и выдача Accessibility:
при первом запуске новой версии включи свитч MouseInvert в
Системных настройках → Конфиденциальность и безопасность →
Универсальный доступ, затем перезапусти приложение.
NOTE
