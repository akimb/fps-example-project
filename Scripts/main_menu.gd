extends Control



func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		unpause_menu()

func unpause_menu() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	get_tree().paused = false
	queue_free()

func _on_quit_pressed() -> void:
	get_tree().quit()
