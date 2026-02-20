class_name Cigarette
extends Node2D

@export var start_point: Marker2D
@export var bezier_curve: Bezier

@export_category("Anim Parameters")
@export var wind_up_distance: float = 10
@export var wind_up_duration: float = 0.1
@export var arc_end_angle: float = 360
@export var arc_end_scale: Vector2 = Vector2(2.0, 2.0)
@export var settle_min_angle: float = 5
@export var settle_max_angle: float = 10
@export var settle_duration: float = 0.1
@export var settle_bounce_amount: float = 1.1

var _initial_position: Vector2
var _initial_scale: Vector2
var _debug_tween: Tween

func _ready() -> void:
	_initial_position = position
	_initial_scale = scale

func anim_windup() -> void:
	_reset_position()
	
	_debug_tween = get_tree().create_tween().set_parallel()
	_debug_tween.tween_property(self, "position", _initial_position + wind_up_distance * transform.y, wind_up_duration).set_trans(Tween.TRANS_CIRC).set_ease(Tween.EASE_OUT)
	

func anim_arc(duration: float) -> void:
	var settle_angle: float = arc_end_angle + [-1, 1].pick_random() * randf_range(settle_min_angle, settle_max_angle)
	
	_debug_tween = get_tree().create_tween().set_parallel()
	_debug_tween.tween_method(_set_arc_position, 0.0, 1.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_debug_tween.tween_property(self, "scale", arc_end_scale, duration).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN)
	_debug_tween.tween_property(self, "rotation_degrees", settle_angle, duration * 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	await _debug_tween.finished
	anim_settle()
	
func anim_settle() -> void:
	_debug_tween = get_tree().create_tween().set_parallel()
	_debug_tween.tween_property(self, "rotation_degrees", arc_end_angle, settle_duration).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
	_debug_tween.tween_property(self, "scale", arc_end_scale * settle_bounce_amount, settle_duration * 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_debug_tween.tween_property(self, "scale", arc_end_scale, settle_duration * 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_delay(settle_duration * 0.5)
	
func _set_arc_position(t: float) -> void:
	global_position = bezier_curve.cubic_bezier(t, start_point.global_position)
	
func _reset_position() -> void:
	if _debug_tween:
		_debug_tween.kill()
		
	scale = _initial_scale
	position = _initial_position
	rotation = 0
