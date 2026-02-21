class_name Carton
extends Node2D

@export var container: CigaretteContainer
@export var target_container: CigaretteContainer
@export var visuals: CartonVisual
@export var click_area: Area2D

@export_category("Debug")
@export var debug_arc_duration: float = 1.0
@export var cigarette_scene: PackedScene
@export var fail_marker: Marker2D
@export var replenish_duration: float = 1.0

var _next_cigarette: Cigarette
var _disable_click: bool

func _ready() -> void:
	replenish_cigarettes()
	
func activate_next_cigarette() -> void:
	var target_marker: Marker2D = target_container.next_available_hold_marker()
	var success: bool = target_container.try_add_cigarette(_next_cigarette)
	if success:
		_next_cigarette.set_arc_end_marker(target_marker)
		#TODO: remove
		get_tree().create_timer(debug_arc_duration).timeout.connect(_next_cigarette._start_smoke)
	else:
		_next_cigarette.set_arc_end_marker(fail_marker)
		#TODO: remove
		get_tree().create_timer(debug_arc_duration).timeout.connect(_next_cigarette.queue_free)
	
	_next_cigarette.visuals.anim_arc(debug_arc_duration)

	_next_cigarette = container.pop_first_cigarette()
	
	if !_next_cigarette:
		_disable_click = true
		await get_tree().create_timer(replenish_duration).timeout
		_disable_click = false
		
		replenish_cigarettes()
	
func replenish_cigarettes() -> void:
	for i in container.max_cigarettes:
		var cig: Cigarette = cigarette_scene.instantiate()
		get_parent().add_child.call_deferred(cig)
		
		cig.global_position = container.next_available_hold_marker().global_position
		
		container.add_cigarette(cig)
	
	_next_cigarette = container.pop_first_cigarette()

func _on_click_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if !(event is InputEventMouseButton):
		return
	
	if !_disable_click and event.is_action_pressed("click"):
		visuals.anim_squeeze()
		
		if _next_cigarette:
			_next_cigarette.visuals.anim_windup()
		
	if !_disable_click and event.is_action_released("click"):
		visuals.anim_release()
		
		if _next_cigarette:
			activate_next_cigarette()
			
		_disable_click = true
		await get_tree().create_timer(visuals.squeeze_duration * 0.5).timeout
		_disable_click = false
		
func _on_click_area_mouse_entered() -> void:
	visuals.anim_tilt()

func _on_click_area_mouse_exited() -> void:
	visuals.anim_untilt()
