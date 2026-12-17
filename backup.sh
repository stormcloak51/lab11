#!/bin/bash
# пример: ./backup.sh data copies full
set -e
source_path="$1"
dest="$2"
mode="$3"

if [ ! -r "$source_path" ] || [ -z "$dest" ]; then
  echo "Проверьте источник и путь для копий" >&2
  exit 1
fi
if [ "$mode" != full ] && [ "$mode" != incremental ]; then
  echo "Выберите full или incremental" >&2
  exit 1
fi

# Для каталога копируем его содержимое.
mkdir -p "$dest"
dest=$(cd "$dest" && pwd -P)
if [ -d "$source_path" ]; then
  source_path=$(cd "$source_path" && pwd -P)
  if [[ "$dest/" == "$source_path/"* || "$source_path" == / ]]; then
    echo "Храните копии вне исходной папки" >&2
    exit 1
  fi
  source_path="$source_path/"
fi

copy="$dest/$(date +%Y%m%d-%H%M%S)-$$"
mkdir "$copy"
if [ "$mode" = incremental ] && [ -d "$dest/latest" ]; then
  # Используем прежние версии неизменённых файлов.
  rsync -ac --link-dest="$dest/latest" -- "$source_path" "$copy/"
else
  rsync -a -- "$source_path" "$copy/"
fi

# latest всегда указывает на последнюю удачную копию.
ln -sfn "$copy" "$dest/latest"
echo "Копия готова: $copy"
