#cambia la codificaciÛn del archivo de UTF-8 a Windows 1252
# recibe solo el nomnbre de archivo, no una carpeta.
#no cambia el caracter ù  conserva los caracteres con tilde y la Ò
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
#             forma de uso 07.cambiaencode.sh nombrearchivo
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ] || [ "$#" -gt 3 ]; then
  echo "Uso: $0 <rutaarchivo> [enc_origen] [enc_destino]"
  echo "Ejemplo: $0 /mnt/c/proyecto/script.sql"
  echo "Ejemplo: $0 /mnt/c/proyecto/script.sql UTF-8 WINDOWS-1252"
  exit 1
fi

archivo="$1"
enc_origen="${2:-UTF-8}"
enc_destino="${3:-WINDOWS-1252}"
reemplazo="${REEMPLAZO_UFFFF:-?}"

if [ ! -f "$archivo" ]; then
  echo "Error: el archivo '$archivo' no existe." >&2
  exit 1
fi

dir_archivo="$(dirname "$archivo")"
tmp_pre="$(mktemp "${dir_archivo}/.encode_pre.XXXXXX")"
tmp_archivo="$(mktemp "${dir_archivo}/.encode_tmp.XXXXXX")"

cleanup() {
  rm -f "$tmp_pre" "$tmp_archivo"
}
trap cleanup EXIT

# Si el origen es UTF-8, reemplaza la secuencia EF BF BD () antes de convertir
norm_origen="$(echo "$enc_origen" | tr '[:lower:]' '[:upper:]' | tr -d '-')"
if [ "$norm_origen" = "UTF8" ]; then
  LC_ALL=C sed "s/\xef\xbf\xbd/${reemplazo}/g" "$archivo" > "$tmp_pre"
else
  cp "$archivo" "$tmp_pre"
fi

# Agrega //TRANSLIT si el destino no especifica //TRANSLIT ni //IGNORE
destino_iconv="$enc_destino"
case "$destino_iconv" in
  *//TRANSLIT|*//IGNORE)
    ;;
  *)
    destino_iconv="${enc_destino}//TRANSLIT"
    ;;
esac

if ! iconv -f "$enc_origen" -t "$destino_iconv" "$tmp_pre" > "$tmp_archivo"; then
  echo "Error: fallo al convertir '$archivo' de $enc_origen a $destino_iconv." >&2
  exit 1
fi

mv "$tmp_archivo" "$archivo"
trap - EXIT
echo "OK: '$archivo' convertido de $enc_origen a $enc_destino (caracteres  reemplazados por '$reemplazo')."