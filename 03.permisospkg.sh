#!/usr/bin/env bash
# Script creado para asignación de permisos en una bd Oracle
# cambiar los usuarios sys y sysdba  por los usuarios requeridos
# En la ruta de ejecución se crea el archivo: permisos_obj.sql 
# Recorre recursivamente la ruta dada:
#   - si el archivo tiene extensión sql se entiende que es el archivo de un 
#   - nuevo procedimiento / función o pkg y le asigna permisos de ejecución y crea
#     el sinónimo público para este objeto.
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
#             forma de uso 03.permisospkg.sh RUTA_DIRECTORIO
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::


set -euo pipefail

usage() {
  cat <<'EOF'
Uso:
  ./03.permisospkg.sh <ruta>

Descripción:
  Recorre recursivamente la ruta dada:
   - si el archivo tiene extensión sql se entiende que es el archivo de un 
   - nuevo procedimiento / función o pkg y le asigna permisos de ejecución y crea
     el sinónimo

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


 #printf '%s\n' "Tipo: $type_label"
 #printf '%s\n' "Ruta completa: $item"
 #printf '%s\n' "Ruta contenedora: $parent_path"
 #printf '%s\n' "Nombre: $name"
 #printf '%s\n\n' "Nombre en minúscula: $lower_name"
 #printf '%s\n\n' "Extensión: $extension"
 


if  [ "$extension" = "sql" ]; then   

  echo    -e "PROMPT ASIGNACION PERMISOS OBJETO $name_without_ext
GRANT EXECUTE ON $name_without_ext TO sys, sysdba;\n
PROMPT CREACION PUBLIC SYNONYM $name_without_ext
CREATE OR REPLACE PUBLIC SYNONYM $name_without_ext FOR $name_without_ext;\n\n"  >> permisos_obj.sql
fi


done < <(find "$root_abs" -mindepth 1 -print0)
#echo "total archivos recorridos $nutotal - Total archivos cambiados $nucambios"