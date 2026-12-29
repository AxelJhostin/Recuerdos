extends "res://pruebas/opus/agarre_familiar/banco_comun.gd"
## Funciones que conecta Codex: perfil(), preparar() y rotaciones().

func probar() -> void:
	for personaje in ["Abuelita", "Abuelito"]:
		print(personaje)
		montar(personaje)
		await get_tree().process_frame
		_perfiles()
		_preparacion()
		_cierre()
		_sentido()
		_huesos_ausentes()
		await _lado_de_la_palma()
	desmontar()
	terminar()

func _perfiles() -> void:
	comprobar("hay 31 transportables", objetos.size() == 31, objetos.size())
	var mal := []
	for id in objetos:
		var objeto: Node3D = objetos[id]
		var antes := objeto.global_transform
		var datos := perfil_de(objeto)
		var marcador := objeto.get_node_or_null("ContactoMano") as Marker3D
		if not (datos.get("tipo") is StringName and datos.get("derecha") is Transform3D
				and datos.get("izquierda") is Transform3D and datos.get("dos_manos") is bool):
			mal.append(id + ": faltan claves")
			continue
		if marcador and not datos.derecha.is_equal_approx(marcador.transform.orthonormalized()):
			mal.append(id + ": no respeta ContactoMano")
		for lado in ["derecha", "izquierda"]:
			var base: Basis = datos[lado].basis
			if not base.is_equal_approx(base.orthonormalized()) or base.determinant() < 0.0:
				mal.append(id + ": base no ortonormal")
		if not datos.dos_manos and datos.izquierda != Transform3D.IDENTITY:
			mal.append(id + ": izquierda sin usar distinta de IDENTITY")
		if str(perfil_de(objeto)) != str(datos) or objeto.global_transform != antes:
			mal.append(id + ": no es repetible o altera el objeto")
	comprobar("perfiles completos", mal.is_empty(), mal)
	var ajeno := Node3D.new()
	comprobar("objeto desconocido y caja vacía", Perfiles.perfil(ajeno, AABB()).get("tipo") is StringName)
	ajeno.free()

func _preparacion() -> void:
	var antes := _poses()
	var datos := perfil_de(objetos.pelota)
	for izquierda in [false, true]:
		comprobar("prepara la mano %s" % LADOS[int(izquierda)], not Perfiles.preparar(esqueleto, datos, izquierda).is_empty())
	comprobar("preparar no altera el esqueleto", _poses() == antes)
	comprobar("sin esqueleto queda vacío", Perfiles.preparar(null, datos, false).is_empty())
	comprobar("preparación vacía devuelve {}", Perfiles.rotaciones({}, 0.5) == {})

func _poses() -> Array:
	return range(esqueleto.get_bone_count()).map(func(i): return esqueleto.get_bone_pose(i))

## Recorre abrir y cerrar varias veces para cada objeto y mano.
func _cierre() -> void:
	var ajenos := 0
	var invalidas := 0
	var distintas := 0
	var salto := 0.0
	for id in objetos:
		var datos := perfil_de(objetos[id])
		for izquierda in [false, true]:
			var propios := huesos_de_dedos(LADOS[int(izquierda)])
			var preparacion := Perfiles.preparar(esqueleto, datos, izquierda)
			var vistas := {}
			var anterior := {}
			for ciclo in 2:
				for paso in 201:
					var n := 100 - absi(100 - paso)
					var giros := Perfiles.rotaciones(preparacion, n / 100.0)
					if giros.size() != 15:
						invalidas += 1
					for hueso in giros:
						var q: Quaternion = giros[hueso]
						ajenos += int(hueso not in propios)
						invalidas += int(not q.is_finite() or not q.is_normalized())
						if anterior.has(hueso):
							salto = maxf(salto, rad_to_deg(anterior[hueso].angle_to(q)))
					if vistas.has(n) and vistas[n] != giros:
						distintas += 1
					vistas[n] = giros
					anterior = giros
	comprobar("solo dedos de la mano pedida", ajenos == 0, ajenos)
	comprobar("rotaciones finitas y normalizadas", invalidas == 0, invalidas)
	comprobar("abrir y cerrar repite los mismos valores", distintas == 0, distintas)
	comprobar("sin saltos entre centésimas de cierre", salto > 0.0 and salto < 4.0, "%.2f°" % salto)
	var p := Perfiles.preparar(esqueleto, perfil_de(objetos.pelota), false)
	comprobar("cierre fuera de rango", Perfiles.rotaciones(p, -3.0) == Perfiles.rotaciones(p, 0.0)
			and Perfiles.rotaciones(p, 9.0) == Perfiles.rotaciones(p, 1.0)
			and Perfiles.rotaciones(p, NAN) == Perfiles.rotaciones(p, 0.0))

## Las yemas se acercan a la palma al cerrar y el pulgar busca a los otros dedos.
func _sentido() -> void:
	for izquierda in [false, true]:
		var lado: String = LADOS[int(izquierda)]
		var p := Perfiles.preparar(esqueleto, perfil_de(objetos.regadera), izquierda)
		var abierta := yemas(Perfiles.rotaciones(p, 0.0), lado)
		var cerrada := yemas(Perfiles.rotaciones(p, 1.0), lado)
		var palma := esqueleto.get_bone_rest(esqueleto.find_bone("mixamorig_%sHandMiddle1" % lado)).origin * 0.6
		var cerca := true
		for dedo in ["Index", "Middle", "Ring", "Pinky"]:
			cerca = cerca and cerrada[dedo].distance_to(palma) < abierta[dedo].distance_to(palma)
		comprobar("los dedos cierran hacia la palma, " + lado, cerca)
		comprobar("el pulgar se opone, " + lado, cerrada.Thumb.distance_to(cerrada.Middle) < abierta.Thumb.distance_to(abierta.Middle) * 0.9)
		# La palma está del lado por donde el pulgar sale en reposo.
		var frente := _normal_palma(lado)
		comprobar("cierran por delante de la palma, " + lado, (cerrada.Middle - palma).dot(frente) > 0.0)

func _normal_palma(lado: String) -> Vector3:
	var o := func(parte: String) -> Vector3: return esqueleto.get_bone_rest(esqueleto.find_bone("mixamorig_%sHand%s" % [lado, parte])).origin
	var n: Vector3 = (o.call("Index1") - o.call("Pinky1")).cross(o.call("Middle1"))
	return n.normalized() * (1.0 if lado == "Right" else -1.0)

## Posición de cada yema respecto al hueso de la mano, sin tocar el esqueleto.
func yemas(giros: Dictionary, lado: String) -> Dictionary:
	var puntas := {}
	for dedo in ["Thumb", "Index", "Middle", "Ring", "Pinky"]:
		var t := Transform3D.IDENTITY
		for tramo in range(1, 5):
			var hueso := esqueleto.find_bone("mixamorig_%sHand%s%d" % [lado, dedo, tramo])
			var reposo := esqueleto.get_bone_rest(hueso)
			t *= Transform3D(Basis(giros.get(hueso, reposo.basis.get_rotation_quaternion())), reposo.origin)
		puntas[dedo] = t.origin
	return puntas

func _huesos_ausentes() -> void:
	var datos := perfil_de(objetos.pelota)
	var sin_anular := _copia_sin("mixamorig_RightHandRing")
	var giros := Perfiles.rotaciones(Perfiles.preparar(sin_anular, datos, false), 1.0)
	comprobar("sin anular siguen los otros cuatro dedos", giros.size() == 12, giros.size())
	comprobar("los índices son del esqueleto recibido", giros.keys().all(func(i): return i < sin_anular.get_bone_count()))
	var sin_mano := _copia_sin("mixamorig_RightHand")
	comprobar("sin mano derecha queda vacío", Perfiles.rotaciones(Perfiles.preparar(sin_mano, datos, false), 1.0) == {})
	comprobar("la izquierda no depende de la derecha", Perfiles.rotaciones(Perfiles.preparar(sin_mano, datos, true), 1.0).size() == 15)
	comprobar("datos vacíos dan una pose segura", Perfiles.rotaciones(Perfiles.preparar(esqueleto, {}, false), 1.0).size() == 15)
	for copia in [sin_anular, sin_mano]:
		copia.free()

func _copia_sin(prefijo: String) -> Skeleton3D:
	var copia := Skeleton3D.new()
	for i in esqueleto.get_bone_count():
		var nombre := esqueleto.get_bone_name(i)
		if nombre.begins_with(prefijo):
			continue
		var nuevo := copia.add_bone(nombre)
		copia.set_bone_rest(nuevo, esqueleto.get_bone_rest(i))
		var padre := esqueleto.get_bone_parent(i)
		if padre >= 0:
			copia.set_bone_parent(nuevo, copia.find_bone(esqueleto.get_bone_name(padre)))
	copia.reset_bone_poses()
	return copia

## El objeto debe quedar delante de la palma o de los dedos. Con la orientación de la base
## quedaba junto al dorso, aunque el marcador coincidiera con la mano.
func _lado_de_la_palma() -> void:
	var dorso := []
	var lejos := []
	for id in objetos:
		var datos := sujetar(id)
		await asentar()
		var objeto: Node3D = objetos[id]
		var apoyo := Perfiles.apoyo_palma(esqueleto, datos, false)
		var mano := hueso_global("RightHand")
		var contacto := mano * apoyo.origin
		if contacto.distance_to(objeto.global_transform * (datos.derecha as Transform3D).origin) > 0.01:
			lejos.append(id)
		if id == "boligrafo_conservado":
			continue # Se toma por el centro y no tiene un lado hacia la mano.
		var centro := limites(objeto, Transform3D.IDENTITY).get_center()
		var palma := (mano.basis.orthonormalized() * Perfiles._marco_palma(esqueleto, "mixamorig_RightHand", false).z)
		var nudillos := mano.basis.orthonormalized() * Perfiles._marco_palma(esqueleto, "mixamorig_RightHand", false).y
		var hacia := (centro - contacto).normalized()
		if palma.dot(hacia) < 0.0 and nudillos.dot(hacia) < 0.7:
			dorso.append(id)
	comprobar("contacto a menos de 1 cm", lejos.is_empty(), lejos)
	comprobar("ningún objeto junto al dorso", dorso.is_empty(), dorso)
