#!/bin/zsh
# Crea perfiles con el código real de versiones anteriores, sacado de Git, y abre
# cada uno cuatro veces seguidas con el código actual. No borra nada: cada
# ejecución usa perfiles nuevos y deja sus archivos temporales.
# Uso: versiones.sh <Godot> <copia temporal ya importada> <repositorio>
godot=$1; copia=${2:A}; repo=$3; temporal=$(mktemp -d); marca=$(date +%H%M%S)
base=$(sed -n 's/^config\/name="\(.*\)"/\1/p' $copia/project.godot)
[[ $base == *RecuerdosPruebasOpus* ]] || { echo "La copia no usa un perfil de pruebas"; exit 2 }
mkdir $temporal/audio; cp $copia/audio/musica_fondo.mp3 $temporal/audio/
cp $copia/pruebas/opus/generar_version.gd $temporal/
for version in 22fae79 6a15882 0a898bc a343913 87963c1 470365e 90cb254 beda7e8 7c17995 08961b5; do
	nombre="$base-$marca-$version"
	sed -i.anterior "s/^config\/name=.*/config\/name=\"$nombre\"/" $copia/project.godot
	print -r -- "config_version=5
[application]
config/name=\"$nombre\"
[autoload]
Configuracion=\"*res://configuracion.gd\"" > $temporal/project.godot
	git -C $repo show "${version}:scripts/configuracion.gd" > $temporal/configuracion.gd
	# Las versiones posteriores guardan la voz igual, pero dependen de más archivos.
	voz=0; extra=()
	if [[ $version == 87963c1 ]]; then
		git -C $repo show "${version}:scripts/voz_cuadro.gd" > $temporal/voz_cuadro.gd; voz=1; extra=(--voz)
	fi
	$godot --headless --path $temporal --import > /dev/null 2>&1
	salida=$($godot --headless --path $temporal --script res://generar_version.gd -- $extra 2>&1)
	textos=0; [[ $salida == *"GENERADO true"* ]] && textos=1
	[[ $salida == *GENERADO* ]] || echo "$salida"
	echo "== $version $(grep -o 'VOZ.*' <<< $salida)"
	for i in {1..4}; do
		$godot --headless --path $copia --script res://pruebas/opus/ejecutar.gd -- compatibilidad version $textos $voz 2>&1 | grep -E 'FALLO|RESULTADO|INVENTARIO|SCRIPT ERROR'
	done
done
sed -i.anterior "s/^config\/name=.*/config\/name=\"$base\"/" $copia/project.godot
