extends Control

func _ready() -> void:
	Attributes.unlock_ending.connect(show)
