extends Node3D


func toggle_pause_menu() -> void:
	var pause_menu_scene: PackedScene = load("res://Scenes/pause_menu.tscn")
	var pause_menu := pause_menu_scene.instantiate()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	get_tree().root.add_child(pause_menu)
	get_tree().paused = true
