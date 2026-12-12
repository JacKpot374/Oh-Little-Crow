extends Node2D



func _on_retroceso_pressed() -> void:
		get_tree().change_scene_to_file("res://Escenas/Menu.tscn")


func _on_button_pressed() -> void:
		get_tree().change_scene_to_file("res://Escenas/NIvel 1.tscn")
