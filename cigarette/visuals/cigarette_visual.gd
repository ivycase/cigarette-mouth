class_name CigaretteVisual
extends Node2D

@export var progress_bar: ProgressBar

@export var start_point: Marker2D
@export var bezier_curve: Bezier
@export var smoke_visuals: Node2D

@export_category("Anim Parameters")
@export var wind_up_distance: float = 10
@export var wind_up_duration: float = 0.1
@export var arc_end_angle: float = 360
@export var arc_end_scale: Vector2 = Vector2(2.0, 2.0)
@export var settle_min_angle: float = 5
@export var settle_max_angle: float = 10
@export var settle_duration: float = 0.1
@export var settle_bounce_amount: float = 1.1

var is_rotating: bool

var _initial_scale: Vector2
var _debug_tween: Tween

func _ready() -> void:
	_initial_scale = scale
	
func anim_windup() -> void:
	_reset_position()
	
	_debug_tween = get_tree().create_tween().set_parallel()
	_debug_tween.tween_property(self, "position", position + wind_up_distance * transform.y, wind_up_duration).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_IN_OUT)

func anim_arc(duration: float) -> void:
	is_rotating = true
	
	var settle_angle: float = arc_end_angle + randf_range(settle_min_angle, settle_max_angle)
	
	_debug_tween = get_tree().create_tween().set_parallel()
	_debug_tween.tween_method(_set_arc_position, 0.0, 1.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_debug_tween.tween_property(self, "scale", arc_end_scale, duration).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	_debug_tween.tween_property(self, "rotation_degrees", settle_angle, duration*0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(duration * 0.15)
	
	await _debug_tween.finished
	anim_settle()
	
func anim_settle() -> void:
	_debug_tween = get_tree().create_tween().set_parallel()
	_debug_tween.tween_property(self, "rotation_degrees", arc_end_angle, settle_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	_debug_tween.tween_property(self, "scale", arc_end_scale * settle_bounce_amount, settle_duration * 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_debug_tween.tween_property(self, "scale", arc_end_scale, settle_duration * 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_delay(settle_duration * 0.5)
	_debug_tween.tween_property(smoke_visuals, "modulate", Color(smoke_visuals.modulate, 1.0), settle_duration * 0.2).set_delay(settle_duration * 0.5)
	
	await _debug_tween.finished
		
	is_rotating = false
	
func anim_shrink(end_scale: Vector2, duration: float) -> void:
	#if _debug_tween:
		#await _debug_tween.finished
	
	_debug_tween = get_tree().create_tween().set_parallel()
	_debug_tween.tween_property(self, "scale", end_scale, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
func anim_fade(duration: float):
	if _debug_tween:
		_debug_tween.stop()
	
	_debug_tween = get_tree().create_tween().set_parallel()
	_debug_tween.tween_property(self, "modulate", Color(modulate, 0.0), duration * 0.5).set_trans(Tween.TRANS_CIRC).set_ease(Tween.EASE_OUT)
	
	anim_shrink(Vector2(0,0), duration * 1.1)
	
func _set_arc_position(t: float) -> void:
	global_position = bezier_curve.cubic_bezier(t, start_point.global_position)
	
func _reset_position() -> void:
	if _debug_tween:
		_debug_tween.kill()
		
	scale = _initial_scale
	rotation = 0
