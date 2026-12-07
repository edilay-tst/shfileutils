#!/usr/bin/env bash
# Recibe una ruta, toma cada archivo de esta ruta crea un .zip con él 
# crea una carpeta con el nombre del archivo en minúscula y mueve el .zip
# a esta nueva carpeta.
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
#             forma de uso 08.empaquetar_archivos.sh RUTA_DIRECTORIO
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Uso: $0 /ruta/a/la/carpeta" >&2
  exit 1
fi

if ! command -v zip >/dev/null 2>&1; then
  echo "Error: 'zip' no está instalado. Instálalo con: sudo apt update && sudo apt install -y zip" >&2
  exit 1
fi

target_dir="$1"

if [ ! -d "$target_dir" ]; then
  echo "Error: '$target_dir' no es un directorio válido." >&2
  exit 1
fi

target_dir="${target_dir%/}"
[ -z "$target_dir" ] && target_dir="/"

shopt -s nullglob

for item in "$target_dir"/*; do
  [ -f "$item" ] || continue

  filename="$(basename -- "$item")"

  case "$filename" in
    *.zip|*.ZIP) continue ;;
  esac

  stem="${filename%.*}"
  if [ -z "$stem" ] || [ "$stem" = "$filename" ]; then
    stem="$filename"
  fi
  lower_name="$(printf '%s' "$stem" | tr '[:upper:]' '[:lower:]')"

  dest_folder="$target_dir/$lower_name"
  zip_name="${stem}.zip"
  zip_path="$target_dir/$zip_name"

  mkdir -p -- "$dest_folder"

  # Sin '--' antes de $zip_name; sí se mantiene antes de $filename por si empieza con '-'
  (cd -- "$target_dir" && zip -q -j "$zip_name" -- "$filename")

  mv -f -- "$zip_path" "$dest_folder/"
  echo "Listo: $zip_name -> $dest_folder/"
done