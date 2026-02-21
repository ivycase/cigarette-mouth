class_name Carton
extends Node2D

@export var container: CigaretteContainer
@export var visuals: CartonVisual
@export var click_area: Area2D

@export_category("Debug")
@export var debug_arc_duration: float = 1.0
@export var cigarette_scene: PackedScene

var _next_cigarette: Cigarette

func _ready() -> void:
	for i in container.max_cigarettes:
		var cig: Cigarette = cigarette_scene.instantiate()
		get_parent().add_child.call_deferred(cig)
		
		cig.global_position = container.next_available_hold_position()
		
		container.add_cigarette(cig)
		
	_next_cigarette = container.pop_cigarette(0)

func _on_click_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if !(event is InputEventMouseButton):
		return
	
	if event.is_action_pressed("click"):
		visuals.anim_squeeze()
		
		if _next_cigarette:
			_next_cigarette.visuals.anim_windup()
		
	if event.is_action_released("click"):
		visuals.anim_release()
		
		if _next_cigarette:
			_next_cigarette.visuals.anim_arc(debug_arc_duration)
			
			#TODO: remove
			get_tree().create_timer(debug_arc_duration).timeout.connect(_next_cigarette._start_smoke)
		
			_next_cigarette = container.pop_cigarette(0)
		
func _on_click_area_mouse_entered() -> void:
	visuals.anim_tilt()

func _on_click_area_mouse_exited() -> void:
	visuals.anim_untilt()
