#!/bin/bash
# Recorre la ruta recibida recursivamente 
# en cada archivo encontrado camnbia el fin de línea de 
# CTRLF por LF
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
#             forma de uso 04.cambiaCTRLF_LF.sh RUTA_DIRECTORIO
#::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
#
# 1. Validar que se pasó un argumento
if [ -z "$1" ]; then
    echo "Uso: $0 /ruta/a/la/carpeta"
    exit 1
fi
TARGET_DIR="$1"

# 2. Validar que la ruta existe y es un directorio
if [ ! -d "$TARGET_DIR" ]; then
    echo "Error: La ruta '$TARGET_DIR' no existe o no es un directorio."
    exit 1
fi

#3. validar si está instalado dos2unix
if ! command -v dos2unix >/dev/null 2>&1; then
  usados2unix=0
  echo "dos2unix no está instalado se utilizará sed"
else
  usados2unix=1
fi

echo "Iniciando conversión recursiva en: $TARGET_DIR"
echo "------------------------------------------------"
convertidos=0
# 4. Buscar y convertir archivos
# -type f: solo archivos
# -exec: ejecuta el comando por cada hallazgo
find "$TARGET_DIR" -type f -print0 | while IFS= read -r -d '' file; do
    # Opcional: verificar si el archivo es de texto antes de convertir
    if file "$file" | grep -q "text"; then
        echo "Procesando: $file"        
        #if usados2unix==0; then
        #    sed -i 's/\r//' "$file"
        #else
        #    dos2unix -q "$file"
        #fi   
        sed -i 's/\r//' "$file"
        ((convertidos+=1))
    fi
done

echo "------------------------------------------------"
echo "¡Proceso finalizado!"