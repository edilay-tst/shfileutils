#!/usr/bin/env bash
#  Recorre recursivamente la ruta dada:
#   - Crea en la ruta de ejecución el directorio test_aplica
#   - si el archivo tiene extensión sql se entiende que es el archivo de un 
#     objeto a aplicar en la bd y copia el archivo en una carpeta sin la estructura de 
#     carpetas para poder probar el aplica.
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
#             forma de uso 06.testaplica.sh RUTA_DIRECTORIO
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::


diraplica="test_aplica"
usage() {
  cat <<'EOF'
Uso:
  ./06.testaplica.sh <ruta>

Descripción:
  Recorre recursivamente la ruta dada:
   - si el archivo tiene extensión sql se entiende que es el archivo de un 
   - objeto a aplicar en la bd y copia el archivo en una carpeta sin la estructura de 
   - carpetas para poder probar el aplica.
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

mkdir $diraplica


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

  #echo -e "PROMPT aplica script $name \n@./$name\n\n" >> permisos_flex.sql
  #echo -e "PROMPT aplica script $name\n@./$name\n" >> aplica_obj.sql
  echo "cp $item $diraplica/$name"
  cp $item $diraplica/$name

fi


done < <(find "$root_abs" -mindepth 1 -print0)
#echo "total archivos recorridos $nutotal - Total archivos cambiados $nucambios"