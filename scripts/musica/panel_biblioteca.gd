extends VBoxContainer
## Pestaña «Radio» de Configuración, para quien prepara la experiencia. Una
## lista con lo más usado y una ficha por canción con su nombre, texto y voz.

const Iconos := preload("res://interfaz/pictogramas.gd")
const VACIA := "Todavía no hay canciones tuyas. La radio toca la música del juego."

var menu: CanvasLayer
var dialogo := FileDialog.new()
var previa := AudioStreamPlayer.new()
var principal := VBoxContainer.new()
var detalle := VBoxContainer.new()
var explicacion := Label.new()
var filas := VBoxContainer.new()
var desplazable := ScrollContainer.new()
var agregar: Button
var deshacer: Button
var originales: Button
var nombre := LineEdit.new()
var guardar_nombre: Button
var volver: Button
var quitar: Button
var editor := VBoxContainer.new()
var escuchar_ficha: Button
## Canción cuya ficha está abierta y canción que suena de muestra.
var abierta := ""
var _sonando := ""
var _agregando := false

func construir(configuracion: CanvasLayer) -> void:
	menu = configuracion
	add_theme_constant_override("separation", 10)
	size_flags_vertical = SIZE_EXPAND_FILL
	_construir_lista()
	_construir_detalle()
	previa.bus = Configuracion.BUS_RADIO
	previa.finished.connect(detener)
	add_child(previa)
	dialogo.access = FileDialog.ACCESS_FILESYSTEM
	dialogo.file_mode = FileDialog.FILE_MODE_OPEN_FILES
	dialogo.use_native_dialog = true
	dialogo.process_mode = PROCESS_MODE_ALWAYS
	dialogo.title = "Elegir canciones para la radio"
	dialogo.filters = PackedStringArray(["*.mp3, *.ogg, *.wav ; Música"])
	dialogo.files_selected.connect(agregar_archivos)
	dialogo.canceled.connect(func(): menu._eligiendo = false)
	add_child(dialogo)
	Configuracion.canciones.cambiada.connect(_actualizar)
	# Cambiar de pestaña, grabar una voz o cerrar detiene la muestra.
	visibility_changed.connect(func():
		if not is_visible_in_tree():
			detener())
	_actualizar()

func _construir_lista() -> void:
	principal.size_flags_vertical = SIZE_EXPAND_FILL
	principal.add_theme_constant_override("separation", 10)
	add_child(principal)
	explicacion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explicacion.add_theme_color_override("font_color", Color(0.45, 0.36, 0.3))
	principal.add_child(explicacion)
	desplazable.size_flags_vertical = SIZE_EXPAND_FILL
	desplazable.follow_focus = true
	desplazable.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	principal.add_child(desplazable)
	filas.size_flags_horizontal = SIZE_EXPAND_FILL
	filas.add_theme_constant_override("separation", 8)
	desplazable.add_child(filas)
	var botones := HFlowContainer.new()
	botones.add_theme_constant_override("h_separation", 10)
	botones.add_theme_constant_override("v_separation", 8)
	principal.add_child(botones)
	agregar = menu._boton("Agregar canciones…", menu.VERDE)
	agregar.pressed.connect(_elegir)
	deshacer = menu._boton("Deshacer", menu.TINTA)
	deshacer.pressed.connect(_deshacer)
	originales = menu._boton("Usar las del juego", menu.NARANJA)
	for boton in [agregar, deshacer, originales]:
		botones.add_child(boton)

func _construir_detalle() -> void:
	detalle.size_flags_vertical = SIZE_EXPAND_FILL
	detalle.add_theme_constant_override("separation", 10)
	detalle.hide()
	add_child(detalle)
	var cabecera := HFlowContainer.new()
	cabecera.add_theme_constant_override("h_separation", 10)
	cabecera.add_theme_constant_override("v_separation", 8)
	detalle.add_child(cabecera)
	volver = menu._boton("◀ Todas las canciones", menu.TINTA)
	volver.pressed.connect(cerrar_ficha)
	escuchar_ficha = menu._boton("Escuchar", menu.VERDE)
	escuchar_ficha.pressed.connect(func(): _alternar_muestra(abierta))
	quitar = menu._boton("Quitar canción", menu.NARANJA)
	menu._con_pregunta(quitar, "Sí, quitarla", func(): _quitar(abierta))
	for boton in [volver, escuchar_ficha, quitar]:
		cabecera.add_child(boton)
	var zona := ScrollContainer.new()
	zona.size_flags_vertical = SIZE_EXPAND_FILL
	zona.follow_focus = true
	zona.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	detalle.add_child(zona)
	var caja := VBoxContainer.new()
	caja.size_flags_horizontal = SIZE_EXPAND_FILL
	caja.size_flags_vertical = SIZE_EXPAND_FILL
	caja.add_theme_constant_override("separation", 10)
	zona.add_child(caja)
	var titulo := Label.new()
	titulo.text = "Nombre de la canción"
	titulo.add_theme_font_size_override("font_size", 16)
	caja.add_child(titulo)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	caja.add_child(fila)
	nombre.size_flags_horizontal = SIZE_EXPAND_FILL
	nombre.max_length = Configuracion.canciones.LARGO_NOMBRE
	nombre.accessibility_name = "Nombre de la canción"
	nombre.custom_minimum_size.y = 40
	nombre.add_theme_font_size_override("font_size", 17)
	for color in ["font_color", "caret_color"]:
		nombre.add_theme_color_override(color, menu.TINTA)
	var papel: StyleBoxFlat = menu._estilo(Color(1, 0.99, 0.95), 6)
	papel.set_content_margin_all(8)
	papel.set_border_width_all(1)
	papel.border_color = menu.BORDE
	nombre.add_theme_stylebox_override("normal", papel)
	nombre.add_theme_stylebox_override("focus", menu.FOCO)
	nombre.text_changed.connect(func(_texto): _revisar_nombre())
	nombre.text_submitted.connect(func(_texto): _guardar_nombre())
	fila.add_child(nombre)
	guardar_nombre = menu._boton("Guardar nombre", menu.VERDE, 16)
	guardar_nombre.pressed.connect(_guardar_nombre)
	fila.add_child(guardar_nombre)
	editor.size_flags_horizontal = SIZE_EXPAND_FILL
	editor.size_flags_vertical = SIZE_EXPAND_FILL
	editor.add_theme_constant_override("separation", 8)
	caja.add_child(editor)

# --- Lista -------------------------------------------------------------------

func _actualizar() -> void:
	var biblioteca = Configuracion.canciones
	var cuantas: int = biblioteca.canciones.size()
	var foco := _foco_en_filas()
	for fila in filas.get_children():
		filas.remove_child(fila)
		fila.queue_free()
	for i in cuantas:
		filas.add_child(_crear_fila(biblioteca.canciones[i], i, cuantas))
	explicacion.text = VACIA
	explicacion.visible = cuantas == 0
	if biblioteca.bloqueada:
		explicacion.text = "Tus canciones se guardaron con una versión más nueva del juego. Siguen en el equipo, sin cambios."
	agregar.disabled = biblioteca.bloqueada or _agregando
	deshacer.visible = biblioteca.se_puede_deshacer()
	originales.visible = cuantas > 0
	# La pregunta dice cuántas se quitan; el botón se rehace para cambiarla.
	var anterior := originales
	originales = menu._boton("Usar las del juego", menu.NARANJA)
	originales.visible = cuantas > 0
	originales.tooltip_text = "Quita tus canciones con sus textos y voces. Tus archivos originales no se tocan."
	menu._con_pregunta(originales, "Sí, quitar mi canción" if cuantas == 1 else "Sí, quitar mis %d canciones" % cuantas, _restablecer)
	anterior.add_sibling(originales)
	anterior.get_parent().remove_child(anterior)
	anterior.queue_free()
	if not abierta.is_empty() and biblioteca.indice(abierta) < 0:
		_soltar_fichas()
	_actualizar_muestra()
	_recuperar_foco(foco)

func _crear_fila(cancion: Dictionary, i: int, cuantas: int) -> Control:
	var tarjeta := PanelContainer.new()
	tarjeta.set_meta("id", cancion.id)
	var estilo: StyleBoxFlat = menu._estilo(Color(1, 0.97, 0.9), 12)
	estilo.set_content_margin_all(8)
	estilo.set_border_width_all(1)
	estilo.border_color = Color(0.82, 0.74, 0.62)
	tarjeta.add_theme_stylebox_override("panel", estilo)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	tarjeta.add_child(fila)
	var textos := VBoxContainer.new()
	textos.size_flags_horizontal = SIZE_EXPAND_FILL
	textos.add_theme_constant_override("separation", 0)
	fila.add_child(textos)
	var etiqueta := Label.new()
	etiqueta.text = "%d. %s" % [i + 1, cancion.nombre]
	etiqueta.tooltip_text = cancion.nombre
	etiqueta.mouse_filter = MOUSE_FILTER_PASS
	etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta.max_lines_visible = 2
	etiqueta.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	textos.add_child(etiqueta)
	var estado := PackedStringArray()
	if Configuracion.canciones.falta_archivo(cancion.id):
		estado.append("No se encuentra. Quítala y agrégala otra vez.")
	if not Configuracion.descripcion(cancion.id).is_empty():
		estado.append("Con texto")
	if menu.Voz.existe(cancion.id):
		estado.append("Con voz")
	if not estado.is_empty():
		var nota := Label.new()
		nota.text = " · ".join(estado)
		nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nota.add_theme_font_size_override("font_size", 15)
		nota.add_theme_color_override("font_color", menu.ROJO if estado[0].begins_with("No") else menu.VERDE)
		textos.add_child(nota)
	for dato in [
		["Escuchar", "Escuchar", menu.VERDE, _alternar_muestra.bind(cancion.id), false],
		["Subir", "▲", menu.TINTA, _mover.bind(cancion.id, -1), i == 0],
		["Bajar", "▼", menu.TINTA, _mover.bind(cancion.id, 1), i == cuantas - 1],
		["Cambiar", "Cambiar", menu.TINTA, abrir_ficha.bind(cancion.id), false]]:
		var boton: Button = menu._boton(dato[1], dato[2], 16)
		boton.name = dato[0]
		boton.tooltip_text = {"Subir": "Suena antes", "Bajar": "Suena después", "Cambiar": "Nombre, texto, voz o quitar"}.get(dato[0], "")
		boton.accessibility_name = "%s %s" % [dato[0], cancion.nombre]
		boton.custom_minimum_size = Vector2(44, 40)
		boton.size_flags_vertical = SIZE_SHRINK_CENTER
		boton.disabled = dato[4]
		boton.pressed.connect(dato[3])
		fila.add_child(boton)
	return tarjeta

func _boton_de(id: String, cual: String) -> Button:
	for tarjeta in filas.get_children():
		if tarjeta.get_meta("id") == id:
			return tarjeta.find_child(cual, true, false)
	return null

func _foco_en_filas() -> Array:
	var foco := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if foco and filas.is_ancestor_of(foco):
		return [_tarjeta_de(foco).get_meta("id"), foco.name]
	return []

func _tarjeta_de(control: Control) -> Control:
	while control.get_parent() != filas:
		control = control.get_parent()
	return control

## Al rehacer la lista, el foco sigue en el mismo botón de la misma canción.
func _recuperar_foco(foco: Array) -> void:
	if foco.is_empty():
		return
	var boton := _boton_de(foco[0], foco[1])
	if boton and boton.disabled:
		boton = _boton_de(foco[0], "Bajar" if foco[1] == "Subir" else "Subir")
	if boton == null or boton.disabled:
		boton = agregar
	boton.grab_focus()

func _mover(id: String, pasos: int) -> void:
	_responder(Configuracion.canciones.mover(id, pasos), "", menu.CONFIRMAR_AUDIO)

func _restablecer() -> void:
	detener()
	# Deshacer debe devolver también lo que se estaba escribiendo.
	if not guardar_pendientes():
		return
	if _responder(Configuracion.canciones.restablecer(), "La radio vuelve a tocar la música del juego. Puedes deshacerlo hasta cerrar Configuración."):
		deshacer.grab_focus()

func _quitar(id: String) -> void:
	detener()
	if not guardar_pendientes():
		return
	var titulo: String = Configuracion.canciones.nombre(id)
	if _responder(Configuracion.canciones.quitar(id), "«%s» ya no está en la radio. Puedes deshacerlo hasta cerrar Configuración." % titulo):
		deshacer.grab_focus()

func _deshacer() -> void:
	if _responder(Configuracion.canciones.deshacer(), "Canciones recuperadas ✓"):
		agregar.grab_focus()

func _responder(motivo: String, hecho := "", tono: AudioStream = null) -> bool:
	if motivo.is_empty():
		menu._avisar(hecho, false)
		menu.sonar(tono if tono else menu.GUARDAR_AUDIO)
	else:
		menu._avisar(_frase(motivo))
		menu.sonar(menu.ERROR_AUDIO)
	return motivo.is_empty()

static func _frase(motivo: String) -> String:
	return motivo.left(1).to_upper() + motivo.substr(1) + ("" if motivo.ends_with(".") else ".")

# --- Agregar -----------------------------------------------------------------

func _elegir() -> void:
	if menu._selector_abierto():
		return
	menu._eligiendo = true
	detener()
	menu.sonar(menu.CONFIRMAR_AUDIO)
	dialogo.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_MUSIC)
	dialogo.popup_file_dialog()

## Una por fotograma, para que se vea el avance. Las válidas se guardan aunque
## otras fallen, y el aviso dice cuáles no.
func agregar_archivos(rutas: PackedStringArray) -> void:
	menu._eligiendo = false
	if _agregando:
		return
	_agregando = true
	agregar.disabled = true
	var fallos := PackedStringArray()
	for i in rutas.size():
		if rutas.size() > 1:
			menu._avisar("Agregando %d de %d…" % [i + 1, rutas.size()], false)
		await get_tree().process_frame
		var motivo: String = Configuracion.canciones.agregar(rutas[i])
		if not motivo.is_empty():
			fallos.append("«%s» %s" % [Configuracion.canciones.limpiar_nombre(rutas[i].get_file()), motivo])
	_agregando = false
	agregar.disabled = Configuracion.canciones.bloqueada
	var listas := rutas.size() - fallos.size()
	var resultado := PackedStringArray()
	if listas > 0:
		resultado.append("Canción agregada ✓" if listas == 1 else "%d canciones agregadas ✓" % listas)
	if not fallos.is_empty():
		# Con muchos fallos, el aviso taparía la lista.
		resultado.append("No se agregó: " + "; ".join(fallos.slice(0, 3)) + ("; y %d más." % (fallos.size() - 3) if fallos.size() > 3 else "."))
	menu._avisar("\n".join(resultado), fallos.is_empty())
	menu.sonar(menu.GUARDAR_AUDIO if fallos.is_empty() else menu.ERROR_AUDIO)
	if is_visible_in_tree() and get_viewport().gui_get_focus_owner() == null:
		agregar.grab_focus()

# --- Muestra -----------------------------------------------------------------

func _alternar_muestra(id: String) -> void:
	if _sonando == id:
		detener()
		return
	detener()
	previa.stream = Configuracion.canciones.cargar_audio(id)
	if previa.stream == null:
		menu._avisar("No se pudo abrir «%s». Quítala y agrégala otra vez." % Configuracion.canciones.nombre(id))
		menu.sonar(menu.ERROR_AUDIO)
		return
	_sonando = id
	Configuracion.pausar_fondo(true, &"muestra")
	previa.play()
	menu._avisar("No se oye porque el sonido o la radio están apagados." if _sin_sonido() else "")
	_actualizar_muestra()

func detener() -> void:
	if _sonando.is_empty():
		return
	_sonando = ""
	previa.stop()
	previa.stream = null
	Configuracion.pausar_fondo(false, &"muestra")
	_actualizar_muestra()

func _sin_sonido() -> bool:
	return Configuracion.silencio or Configuracion.volumen_general <= 0.0 or Configuracion.volumen_radio <= 0.0

func _actualizar_muestra() -> void:
	for tarjeta in filas.get_children():
		(tarjeta.find_child("Escuchar", true, false) as Button).text = "Detener" if tarjeta.get_meta("id") == _sonando else "Escuchar"
	escuchar_ficha.text = "Detener" if not abierta.is_empty() and abierta == _sonando else "Escuchar"

func _exit_tree() -> void:
	previa.stop()
	previa.stream = null

# --- Ficha -------------------------------------------------------------------

func abrir_ficha(id: String) -> void:
	abierta = id
	nombre.text = Configuracion.canciones.nombre(id)
	_revisar_nombre()
	_preparar_editor(id)
	principal.hide()
	detalle.show()
	menu._avisar("")
	menu.sonar(menu.CONFIRMAR_AUDIO)
	_actualizar_muestra()
	nombre.grab_focus()

func cerrar_ficha() -> void:
	if abierta.is_empty():
		return
	if not guardar_pendientes():
		return
	var id := abierta
	abierta = ""
	detalle.hide()
	principal.show()
	_actualizar()
	if is_visible_in_tree():
		var boton := _boton_de(id, "Cambiar")
		(boton if boton else agregar).grab_focus()

## El editor de texto y voz es el mismo de los cuadros y los objetos.
func _preparar_editor(id: String) -> void:
	for hijo in editor.get_children():
		editor.remove_child(hijo)
		hijo.queue_free()
	menu._crear_editor_recuerdo(editor, {"clave": id, "nombre": Configuracion.canciones.nombre(id)})
	menu._actualizar_ficha(id)
	var consejo := Label.new()
	consejo.text = "En la radio caben unas 8 líneas. Un texto breve se lee mejor."
	consejo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	consejo.add_theme_font_size_override("font_size", 15)
	consejo.add_theme_color_override("font_color", Color(0.45, 0.36, 0.3))
	editor.add_child(consejo)

## Los borradores de una canción quitada no deben volver a guardarse.
func _soltar_fichas() -> void:
	for clave: String in menu.fichas.keys():
		if Configuracion.canciones.es_cancion(clave):
			menu.fichas.erase(clave)
	abierta = ""
	detalle.hide()
	principal.show()

func _revisar_nombre() -> void:
	var limpio: String = Configuracion.canciones.limpiar_nombre(nombre.text)
	guardar_nombre.disabled = limpio.is_empty() or limpio == Configuracion.canciones.nombre(abierta)

func _guardar_nombre() -> void:
	if guardar_nombre.disabled:
		return
	if _responder(Configuracion.canciones.renombrar(abierta, nombre.text), "Nombre guardado ✓"):
		nombre.text = Configuracion.canciones.nombre(abierta)
		_revisar_nombre()
		nombre.grab_focus()

## Nombre y texto escritos sin pulsar Guardar. Devuelve false si no se pudo.
func guardar_pendientes() -> bool:
	if not abierta.is_empty() and not guardar_nombre.disabled:
		_guardar_nombre()
		if not guardar_nombre.disabled:
			return false
	return menu._guardar_pendientes()
