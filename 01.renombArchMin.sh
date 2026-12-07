#!/usr/bin/env bash
#
#Toma la ruta recibida y la lee recursivamente
#cambia a mínúscula el nombre del archivo recibido
#si el archivo tiene extensión pkg la cambia a sql
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
#             forma de uso 01.renombArchMin.sh RUTA_DIRECTORIO
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
#
#

set -euo pipefail

usage() {
  cat <<'EOF'
Uso:
  ./01.renombArchMin.sh <ruta>

Descripción:
  Recorre recursivamente la ruta dada:
  - si el nombre de archivo está en mayúsculas lo pasa a minúscula
  - si el tiene extensión .pkg cambia la extensión a .sql
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

if [[ $# -ne 1 ]]; then
  usage
  exit 1
fi

root="$1"

if [[ ! -d "$root" ]]; then
  echo "Error: la ruta no existe o no es un directorio: $root" >&2
  exit 1
fi

root_abs="$(realpath "$root")"
while IFS= read -r -d '' item; do

  name="$(basename -- "$item")"
  lower_name="$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]')"
  parent_path="$(dirname -- "$item")"

  if [[ -d "$item" ]]; then
    type_label="DIRECTORIO"
    extension="N/A"
  else
    type_label="ARCHIVO"
    if [[ "$name" == *.* && "$name" != .* ]]; then
      extension="${name##*.}"  
      name_without_ext="${lower_name%.*}"
    else
      extension="(sin extensión)"
      name_without_ext="$lower_name"
    fi    
  fi
  if  [ "$extension" = "pkg" ]; then   
    nuevonombre=$name_without_ext".sql"
    
  else 
    nuevonombre="$lower_name" 
  fi

 #printf '%s\n' "Tipo: $type_label"
 #printf '%s\n' "Ruta completa: $item"
 #printf '%s\n' "Ruta contenedora: $parent_path"
 #printf '%s\n\n' "Nombre en minúscula: $lower_name"


if  [ "$name" != "$lower_name" ] || [ "$extension" = "pkg" ];   then
    nombretmp="$nuevonombre.tmp"

    echo "mv $item $parent_path/$nombretmp | mv $parent_path/$nombretmp $parent_path/$nuevonombre"    
    mv  $item $parent_path/$nombretmp;  mv $parent_path/$nombretmp $parent_path/$nuevonombre;

fi

done < <(find "$root_abs" -mindepth 1 -print0)
