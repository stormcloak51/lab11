#!/bin/bash
# Пример: ./cleanup.sh 7 --dry-run
# Работаем только с папкой tmp рядом со скриптом
cd "$(dirname "$0")" || exit 1
days="$1"
mode="$2"

if [[ ! "$days" =~ ^[1-9][0-9]{0,4}$ ]]; then
  echo "Введите число дней от 1 до 99999" >&2
  exit 1
fi
if [ ! -d tmp ] || [ -L tmp ]; then
  echo "Нужна обычная папка tmp" >&2
  exit 1
fi

minutes=$((days * 1440))
# Сначала файлы, затем пустые папки, tmp сохраняем
if [ "$mode" = --dry-run ]; then
  find tmp -depth -mindepth 1 -mmin "+$minutes" \( -type f -o -type d \) -print
elif [ "$mode" = --delete ]; then
  find tmp -depth -mindepth 1 -mmin "+$minutes" \( -type f -o -type d -empty \) -delete -print >>cleanup.log
else
  echo "Выберите --dry-run или --delete" >&2
  exit 1
fi
