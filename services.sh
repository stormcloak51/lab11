#!/bin/bash
# Пример: ./services.sh http://127.0.0.1:8000/
url="$1"
email="$2"

if [[ "$url" != http://* && "$url" != https://* ]]; then
  echo "Укажите URL с http:// или https://" >&2
  exit 1
fi

# curl ждёт до 5 секунд, Содержимое страницы нам не нужноЖц
if curl -fsS --max-time 5 -o /dev/null "$url"; then
  status="UP"
else
  status="DOWN"
fi

message="$(date) $url $status"
echo "$message" >>services.log || exit 1
echo "$message"

if [ "$status" = "DOWN" ]; then
  if [ -n "$email" ]; then
    echo "$message" | mail -s "Service down" "$email"
  fi
  exit 1
fi
