#!/bin/bash

# Ввод имени 
attempts=0
while [ $attempts -lt 3 ]; do
    read -p "Введите ваше имя: " NAME
    if [ -n "$NAME" ]; then
        break
    else
        echo "Имя не может быть пустым. Попробуйте снова."
        ((attempts++))
    fi
done

if [ -z "$NAME" ]; then
    echo "Превышено число попыток. Выход."
    exit 1
fi

# Ввод отдела (необязательно) 
read -p "Введите отдел/группу (необязательно): " DEPT
DEPT=${DEPT:-не указан}

# Мини-отчёт о системе 
echo "Дата: $(date '+%Y-%m-%d %H:%M:%S')"
echo "Имя хоста: $(hostname)"
echo "Время аптайма: $(uptime -p)"
echo "Свободное место на /: $(df -h / | awk 'NR==2 {print $4}')"
echo "Количество пользователей: $(who | wc -l)"

# Итоговая строка 
echo "Здравствуйте, $NAME ($DEPT)!"
