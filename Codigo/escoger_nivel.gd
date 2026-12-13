extends Node2D

@export var ruta_pantalla_carga: String = "res://Escenas/pantalla carga.tscn"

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
var _cambiando_escena: bool = false

func _ready() -> void:
	if label_informacion == null:
		label_informacion = find_child("informacion", true, false) as Label
	_actualizar_ui()

func _on_retroceso_pressed() -> void:
	_cambiar_a_escena("res://Escenas/Menu.tscn")

func _on_b_izq_pressed() -> void:
	nivel_actual = (nivel_actual - 1 + niveles.size()) % niveles.size()
	_actualizar_ui()

func _on_b_der_pressed() -> void:
	nivel_actual = (nivel_actual + 1) % niveles.size()
	_actualizar_ui()

func _on_b_jugar_pressed() -> void:
	_cargar_nivel_seleccionado()

func _on_button_pressed() -> void:
	_cargar_nivel_seleccionado()

func _cargar_nivel_seleccionado() -> void:
	if _cambiando_escena:
		return

	var datos: Dictionary = niveles[nivel_actual]
	var num: int = datos.get("numero", nivel_actual + 1)

	if not datos.get("desbloqueado", true):
		print("Nivel %d bloqueado" % num)
		return

	var ruta_nivel: String = str(datos.get("escena", ""))
	if not ResourceLoader.exists(ruta_nivel):
		push_error("No se encontró la escena del Nivel %d en: %s" % [num, ruta_nivel])
		return

	if not ResourceLoader.exists(ruta_pantalla_carga):
		push_error("No se encontró la pantalla de carga en: %s" % ruta_pantalla_carga)
		return

	CargaGlobal.siguiente_escena = ruta_nivel
	print("Pasando por pantalla de carga hacia Nivel %d (%s)" % [num, ruta_nivel])
	_cambiar_a_escena(ruta_pantalla_carga)

func _cambiar_a_escena(ruta: String) -> void:
	if _cambiando_escena or not is_inside_tree():
		return
	var tree := get_tree()
	if tree == null:
		return
	_cambiando_escena = true
	tree.change_scene_to_file.call_deferred(ruta)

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
