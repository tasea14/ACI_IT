#!/bin/bash

SRC="$1"
DST="${2:-$HOME/backups}"

# Проверка источника 
if [ -z "$SRC" ] || [ ! -d "$SRC" ]; then
    echo "Ошибка: источник '$SRC' не существует или не является каталогом."
    exit 1
fi

# Создание каталога бэкапов 
mkdir -p "$DST" || { echo "Не удалось создать каталог '$DST'"; exit 1; }

# Имя архива 
BASENAME=$(basename "$SRC")
TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
ARCHIVE="backup_${BASENAME}_${TIMESTAMP}.tar.gz"

# Создание архива 
tar -czf "$DST/$ARCHIVE" -C "$(dirname "$SRC")" "$BASENAME"
STATUS=$?

# Размер архива 
SIZE=$(du -h "$DST/$ARCHIVE" | awk '{print $1}')

# Логирование 
LOGFILE="$DST/backup.log"
echo "$(date '+%Y-%m-%dT%H:%M:%S') SRC=$SRC DST=$DST FILE=$ARCHIVE SIZE=$SIZE STATUS=$STATUS" >> "$LOGFILE"

# Выход 
exit $STATUS
