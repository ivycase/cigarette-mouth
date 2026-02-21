class_name Carton
extends Node2D

@export var visuals: CartonVisual
@export var click_area: Area2D

@export_category("Debug")
@export var debug_arc_duration: float = 1.0

var _next_cigarette: Cigarette

func _on_click_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if !(event is InputEventMouseButton):
		return
	
	if event.is_action_pressed("click"):
		visuals.anim_squeeze()
		_next_cigarette.visuals.anim_windup()
		
	if event.is_action_released("click"):
		visuals.anim_release()
		_next_cigarette.visuals.anim_arc(debug_arc_duration)
		
		#TODO: remove
		get_tree().create_timer(debug_arc_duration).timeout.connect(_next_cigarette.visuals._start_smoke)
		_next_cigarette = null
		
func _on_click_area_mouse_entered() -> void:
	visuals.anim_tilt()

func _on_click_area_mouse_exited() -> void:
	visuals.anim_untilt()
