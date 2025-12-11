#!/bin/bash

PATH_TO_CHECK="$1"
THRESHOLD="${2:-80}"

# Проверка аргументов 
if [ -z "$PATH_TO_CHECK" ] || [ ! -d "$PATH_TO_CHECK" ]; then
    echo "Ошибка: путь '$PATH_TO_CHECK' не существует."
    exit 2
fi

USAGE=$(df -h "$PATH_TO_CHECK" | awk 'NR==2 {print $5}' | sed 's/%//')

echo "$(date '+%Y-%m-%d %H:%M:%S')"
echo "Путь: $PATH_TO_CHECK"
echo "Использовано: ${USAGE}%"

if [ "$USAGE" -lt "$THRESHOLD" ]; then
    echo "Статус: OK"
    exit 0
else
    echo "Статус: WARNING: диск почти заполнен!"
    exit 1
fi
