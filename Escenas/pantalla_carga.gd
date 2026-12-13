extends Node2D

@export var tiempo_espera: float = 7.0
@export var escena_respaldo: String = "res://Escenas/N1.tscn"

var _cargando: bool = false

func _ready() -> void:
	_iniciar_espera()

func _iniciar_espera() -> void:
	if _cargando:
		return
	_cargando = true

	await get_tree().create_timer(tiempo_espera).timeout

	if not is_inside_tree():
		return

	var destino: String = CargaGlobal.siguiente_escena
	if destino.is_empty() or not ResourceLoader.exists(destino):
		destino = escena_respaldo

	var tree := get_tree()
	if tree and ResourceLoader.exists(destino):
		tree.change_scene_to_file.call_deferred(destino)
