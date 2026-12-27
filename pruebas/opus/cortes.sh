#!/bin/zsh
# Mata el proceso de pruebas (solo el que abre este guion) en momentos distintos
# del guardado y comprueba el arranque siguiente.
# Uso: cortes.sh <Godot> <copia temporal ya importada> [veces]
godot=$1; copia=$2; registro=$(mktemp)
abrir=($godot --headless --path $copia --script res://pruebas/opus/ejecutar.gd -- proteccion)
for i in {1..${3:-12}}; do
	$abrir cortar > $registro 2>&1 & pid=$!
	for n in {1..200}; do grep -q GUARDANDO $registro && break; sleep 0.1; done
	sleep $(( 0.25 + (RANDOM % 1000) / 1000.0 ))
	kill -9 $pid; wait $pid 2>/dev/null
	echo "Corte $i"; $abrir tras_corte 2>&1 | grep -E 'FALLO|RESULTADO'
done
