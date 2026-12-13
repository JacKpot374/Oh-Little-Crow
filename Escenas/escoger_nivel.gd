extends Node2D

@onready var label_informacion: Label = get_node_or_null("informacion")

var niveles: Array[Dictionary] = [
	{
		"numero": 1,
		"escena": "res://Escenas/N1.tscn",
		"plumas": "0",
		"tiempo": "--:--",
		"desbloqueado": true
	},
	{
		"numero": 2,
		"escena": "res://Escenas/N2.tscn",
		"plumas": "0",
		"tiempo": "--:--",
		"desbloqueado": true
	}
]

var nivel_actual: int = 0

func _ready() -> void:
	# Respaldo por si el nodo está en otro nivel del árbol
	if label_informacion == null:
		label_informacion = find_child("informacion", true, false) as Label

	# Conecta los botones automáticamente si existen en la escena
	var b_izq := find_child("B izq", true, false) as BaseButton
	var b_der := find_child("B der", true, false) as BaseButton
	var b_jugar := find_child("B jugar", true, false) as BaseButton
	if b_jugar == null:
		b_jugar = find_child("Button", true, false) as BaseButton

	if b_izq and not b_izq.pressed.is_connected(_on_b_izq_pressed):
		b_izq.pressed.connect(_on_b_izq_pressed)
	if b_der and not b_der.pressed.is_connected(_on_b_der_pressed):
		b_der.pressed.connect(_on_b_der_pressed)
	if b_jugar and not b_jugar.pressed.is_connected(_on_b_jugar_pressed):
		b_jugar.pressed.connect(_on_b_jugar_pressed)

	_actualizar_ui()

func _on_retroceso_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenas/Menu.tscn")

func _on_b_izq_pressed() -> void:
	nivel_actual = (nivel_actual - 1 + niveles.size()) % niveles.size()
	_actualizar_ui()

func _on_b_der_pressed() -> void:
	nivel_actual = (nivel_actual + 1) % niveles.size()
	_actualizar_ui()

func _on_b_jugar_pressed() -> void:
	_cargar_nivel_seleccionado()

# Por si en la pestaña Node sigue conectada a _on_button_pressed
func _cargar_nivel_seleccionado() -> void:
	var datos: Dictionary = niveles[nivel_actual]
	var num: int = datos.get("numero", nivel_actual + 1)

	if not datos.get("desbloqueado", true):
		print("Nivel %d bloqueado" % num)
		return

	var ruta: String = str(datos.get("escena", ""))
	if ResourceLoader.exists(ruta):
		print("Cargando Nivel %d -> %s" % [num, ruta])
		get_tree().change_scene_to_file(ruta)
	else:
		push_error("No se encontró la escena del Nivel %d en: %s" % [num, ruta])

func _actualizar_ui() -> void:
	var datos: Dictionary = niveles[nivel_actual]
	var texto := "Nivel : %d\nPlumas : %s\nTiempo : %s" % [
		datos["numero"],
		str(datos["plumas"]),
		str(datos["tiempo"])
	]

	if label_informacion:
		label_informacion.text = texto
		label_informacion.visible = true
	else:
		push_warning("No se encontró el Label 'informacion' en EscogerNivel.")

	print("Nivel seleccionado actualmente: ", datos["numero"])
