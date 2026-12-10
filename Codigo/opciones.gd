extends Control

@onready var volume_slider: HSlider = $HSlider

func _ready() -> void:
	var master_bus_idx = AudioServer.get_bus_index("Master")
	var current_volume_db = AudioServer.get_bus_volume_db(master_bus_idx)
	
	# Verificamos que la referencia al slider exista antes de asignarle un valor
	if volume_slider:
		volume_slider.value = db_to_linear(current_volume_db)

func _on_h_slider_value_changed(value: float) -> void:
	var master_bus_idx = AudioServer.get_bus_index("Master")
	
	if value == 0:
		AudioServer.set_bus_mute(master_bus_idx, true)
	else:
		AudioServer.set_bus_mute(master_bus_idx, false)
		var volume_db = linear_to_db(value)
		AudioServer.set_bus_volume_db(master_bus_idx, volume_db)
