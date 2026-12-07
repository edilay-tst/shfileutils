#!/usr/bin/env bash
#
#Toma la ruta recibida y la lee recursivamente
#por cada archivo separa el nombre de la extensión,
#crea un directorio con el nombre del archivo en minúscula
#si el archivo tiene extensión .pkg la cambia a .sql
#y mueve el archivo a la carpeta creada
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
#             forma de uso 05.movefiletofolder.sh RUTA_DIRECTORIO
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::

set -euo pipefail

usage() {
  cat <<'EOF'
Uso:
  ./05.movefiletofolder.sh <ruta>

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


if  [ "$type_label" = "ARCHIVO" ];  then
   nuevoitem=$parent_path/$name_without_ext/$nuevonombre
   #crea el directorio con el nombre del archivo sin extensión y en minúsucla
   echo mkdir $parent_path/$name_without_ext
   mkdir $parent_path/$name_without_ext
   #Mueve el archivo al directorio y pone el nombre del archivo en minúsucla
   mv $item $parent_path/$name_without_ext/$nuevonombre

   #cambia crtlf  x LF
   #sed -i 's/\r//' "$nuevoitem"

fi

done < <(find "$root_abs" -mindepth 1 -print0)
