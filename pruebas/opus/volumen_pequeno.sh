#!/bin/zsh
# macOS. Ejecuta la opción «disco» de una prueba con user:// en un volumen temporal de 24 MB,
# para agotar el espacio sin tocar el disco del equipo.
# Uso: volumen_pequeno.sh <Godot> <copia temporal ya importada> [proteccion|progreso]
set -e
godot=$1; copia=$2
nombre=$(sed -n 's/^config\/name="\(.*\)"/\1/p' $copia/project.godot)
[[ $nombre == *RecuerdosPruebasOpus* ]] || { echo "Perfil no válido: $nombre"; exit 2 }
perfil="$HOME/Library/Application Support/Godot/app_userdata/$nombre"
[[ -e $perfil || -L $perfil ]] && { echo "Ya existe $perfil. Usa un nombre nuevo."; exit 2 }
imagen=$(mktemp -d)/volumen.dmg; punto=$(mktemp -d)
hdiutil create -quiet -size 24m -fs HFS+ -volname RecuerdosPruebas $imagen
hdiutil attach -quiet -nobrowse -mountpoint $punto $imagen
ln -s $punto $perfil
trap 'rm -f $perfil; hdiutil detach -quiet $punto || hdiutil detach -quiet -force $punto; rm -f $imagen' EXIT
$godot --headless --verbose --path $copia --script res://pruebas/opus/ejecutar.gd -- ${3:-proteccion} disco
