#!/bin/bash
# пример: ./logs.sh app.log
file="$1"
email="$2" # для отправки уведомления

if [ ! -f "$file" ] || [ ! -r "$file" ]; then
  echo "Файла нету/Нет прав на чтение" >&2
  exit 1
fi

# grep -icw считает кол-во строк. без совпадений он выводит 0 и возвращает код 1
errors=$(grep -icw ERROR "$file")
if [ $? -gt 1 ]; then exit 1; fi
warnings=$(grep -icwE 'WARN|WARNING' "$file")
if [ $? -gt 1 ]; then exit 1; fi

report="Ошибок: $errors. Предупреждений: $warnings."
echo "$report"

# Письмо нужно только при ошибках и наличии адреса.
if [ "$errors" -gt 0 ] && [ -n "$email" ]; then
  echo "$report" | mail -s "Log errors" "$email"
fi
