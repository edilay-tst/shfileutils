#!/usr/bin/env bash
# recibe una ruta, recorre esta de manera recursiva
# y por cada archivo retorna su codificación
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
#             forma de uso 00.codificacionArchivo.sh ruta_irectorio
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
# 
find $1 -type f -print0 | while IFS= read -r -d '' f; do
  enc=$(file -bi "$f" | sed -n 's/.*charset=//p') 
  printf '%s\t%s\n' "$f" "$enc"
done

