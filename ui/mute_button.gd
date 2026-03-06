extends Button

func _on_mouse_entered() -> void:
	modulate = Color("000000aa")

func _on_mouse_exited() -> void:
	modulate = Color.BLACK

func _on_pressed() -> void:
	AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
	if AudioServer.is_bus_mute(0):
		text = "🔈"
	else:
		text = "🔊"
