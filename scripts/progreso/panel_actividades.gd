extends VBoxContainer
## Lista de actividades dentro de la pausa. Se rehace al abrirla y tras cada cambio.

signal terminar_pedido

const Menu := preload("res://scripts/menu_configuracion.gd")
const Mensajes := preload("res://scripts/progreso/mensajes.gd")
const APAGADO := Color("#564738")

var rollo := ScrollContainer.new()
var lista := VBoxContainer.new()
var volver: Button
var _ayuda := 1  # Nivel que se está leyendo aquí.

func _ready() -> void:
	add_theme_constant_override("separation", 12)
	rollo.follow_focus = true
	rollo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(rollo)
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 10)
	rollo.add_child(lista)
	volver = MenuConfiguracion._boton("Volver", Menu.VERDE, 19)
	volver.custom_minimum_size.y = 46
	add_child(volver)
	get_viewport().size_changed.connect(_ajustar)

func abrir() -> void:
	show()
	_rehacer()

func _ajustar() -> void:
	var vista := get_viewport().get_visible_rect().size
	var fuente := Configuracion.fuente_lectura()
	rollo.custom_minimum_size = Vector2(minf(vista.x - 80, fuente * 34.0), minf(vista.y - 230, 520))
	volver.add_theme_font_size_override("font_size", fuente + 2)

## Tras un cambio, el foco va a la actividad actual para que se vea el resultado.
func _rehacer() -> void:
	_ajustar()
	for hijo in lista.get_children():
		lista.remove_child(hijo)
		hijo.queue_free()
	var libre: bool = Objetivos.modalidad == Objetivos.LIBRE
	var primero: Button
	var ficha := Objetivos.obtener_actividad_actual()
	if not ficha.is_empty() and not libre:
		_ayuda = ficha.nivel_ayuda
		var tarjeta := _tarjeta(true)
		_cabecera(tarjeta, ficha, "Ahora")
		_etiqueta(tarjeta, ficha.mensaje)
		var fila := _fila(tarjeta)
		primero = _accion(fila, "Necesito ayuda", Menu.VERDE, _pedir_ayuda, ficha.nombre)
		# Ya se está mostrando la ayuda más concreta.
		primero.visible = _ayuda < 3
		if ficha.se_puede_omitir:
			var omitir := _accion(fila, "Dejar para otro momento", Menu.TINTA, _cambiar.bind(Objetivos.omitir_actividad), ficha.nombre)
			if not primero.visible:
				primero = omitir
	for otra in Objetivos.obtener_actividades():
		if otra.id == ficha.get("id", &"") and not libre:
			continue
		var tarjeta := _tarjeta(false)
		if otra.estado == Objetivos.COMPLETADA:
			_cabecera(tarjeta, otra, "Hecha", true)
			continue
		if not otra.disponible:
			_cabecera(tarjeta, otra, "")
			_etiqueta(tarjeta, Mensajes.SIN_RECUERDOS)
			continue
		var omitida: bool = otra.estado == Objetivos.OMITIDA
		var fila := _cabecera(tarjeta, otra, "Para otro momento" if omitida else "")
		_etiqueta(tarjeta, otra.descripcion)
		_accion(fila, "Retomar" if omitida else "Elegir", Menu.VERDE, _cambiar.bind(Objetivos.elegir_actividad.bind(otra.id)), otra.nombre)
	lista.add_child(HSeparator.new())
	_etiqueta(lista, Mensajes.MODO_LIBRE if libre else Mensajes.MODO_ACOMPANADO)
	var final := _fila(lista)
	var modo := _accion(final, Mensajes.PASAR_A_ACOMPANADO if libre else Mensajes.EXPLORAR, Menu.TINTA,
			_cambiar.bind(Objetivos.cambiar_modalidad.bind(Objetivos.ACOMPANADO if libre else Objetivos.LIBRE)))
	_accion(final, "Terminar el recorrido", Menu.TINTA, terminar_pedido.emit)
	if Objetivos.progreso.pendiente or Objetivos.progreso.bloqueado:
		_etiqueta(lista, Mensajes.SIN_GUARDAR)
	var destino := modo if libre else (primero if primero else volver)
	destino.grab_focus()
	rollo.set_deferred("scroll_vertical", 0 if not libre else 100000)

func _pedir_ayuda() -> void:
	MenuConfiguracion.sonar(Menu.CONFIRMAR_AUDIO)
	Objetivos.solicitar_ayuda()
	_rehacer()

func _cambiar(accion: Callable) -> void:
	MenuConfiguracion.sonar(Menu.CONFIRMAR_AUDIO)
	accion.call()
	_rehacer()

func _tarjeta(destacada: bool) -> VBoxContainer:
	var marco := PanelContainer.new()
	var estilo: StyleBoxFlat = MenuConfiguracion._estilo(Color(1, 0.97, 0.9), 12)
	estilo.set_content_margin_all(12)
	estilo.set_border_width_all(3 if destacada else 1)
	estilo.border_color = Menu.VERDE if destacada else Color(0.82, 0.74, 0.62)
	marco.add_theme_stylebox_override("panel", estilo)
	lista.add_child(marco)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 8)
	marco.add_child(caja)
	return caja

func _cabecera(tarjeta: VBoxContainer, ficha: Dictionary, situacion: String, hecha := false) -> HBoxContainer:
	var fila := _fila(tarjeta)
	var fuente := Configuracion.fuente_lectura()
	var icono := TextureRect.new()
	icono.texture = Mensajes.icono(Mensajes.HECHO if hecha else ficha.pictograma)
	icono.modulate = Menu.VERDE if hecha else Menu.TINTA
	icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono.custom_minimum_size = Vector2.ONE * (fuente + 9)
	fila.add_child(icono)
	var nombre := _etiqueta(fila, ficha.nombre)
	nombre.add_theme_font_size_override("font_size", fuente + 2)
	nombre.add_theme_color_override("font_color", Menu.TINTA)
	if not situacion.is_empty():
		var estado := _etiqueta(fila, situacion)
		estado.autowrap_mode = TextServer.AUTOWRAP_OFF
		estado.size_flags_horizontal = Control.SIZE_SHRINK_END
		estado.add_theme_color_override("font_color", Menu.VERDE if hecha or situacion == "Ahora" else APAGADO)
	return fila

func _fila(padre: Container) -> HBoxContainer:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	padre.add_child(fila)
	return fila

func _etiqueta(padre: Container, frase: String) -> Label:
	var etiqueta := Label.new()
	etiqueta.text = frase
	etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	etiqueta.add_theme_font_size_override("font_size", Configuracion.fuente_lectura())
	etiqueta.add_theme_color_override("font_color", APAGADO)
	padre.add_child(etiqueta)
	return etiqueta

func _accion(fila: HBoxContainer, frase: String, color: Color, accion: Callable, sobre := "") -> Button:
	var boton := MenuConfiguracion._boton(frase, color, Configuracion.fuente_lectura())
	if not sobre.is_empty():
		boton.accessibility_name = "%s: %s" % [frase, sobre]
	boton.pressed.connect(accion)
	fila.add_child(boton)
	return boton
