class_name CartonVisual
extends Node2D

@export var debug_visual: Node2D
@export var debug_cigarette: Cigarette
@export var debug_cigarette_visual: CigaretteVisual

@export_category("Anim Parameters")

@export_group("Squeeze")
@export var squeeze_scale: Vector2 = Vector2(0.8, 1.2)
@export var squeeze_duration: float = 0.2

@export_group("Tilt")
@export var tilt_angle: float = 15.0
@export var tilt_duration: float = 0.5
@export var mouse_over_bounce_amount: float = 1.1 

var _squeeze_tween: Tween
var _tilt_tween: Tween
var _visual_initial_scale: Vector2
var _visual_initial_rotation: float

func _ready() -> void:
	_visual_initial_scale = debug_visual.scale
	_visual_initial_rotation = debug_visual.rotation_degrees

func anim_squeeze() -> void:
	if _squeeze_tween:
		_squeeze_tween.kill()
		debug_visual.scale = _visual_initial_scale
	
	_squeeze_tween = get_tree().create_tween()
	_squeeze_tween.tween_property(debug_visual, "scale", squeeze_scale, squeeze_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	
func anim_release() -> void:
	if _squeeze_tween:
		_squeeze_tween.kill()
		debug_visual.scale = squeeze_scale
	
	_squeeze_tween = get_tree().create_tween()
	_squeeze_tween.tween_property(debug_visual, "scale", Vector2(squeeze_scale.y, squeeze_scale.x), squeeze_duration * 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	_squeeze_tween.tween_property(debug_visual, "scale", _visual_initial_scale, squeeze_duration * 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
func anim_tilt() -> void:
	if _tilt_tween:
		_tilt_tween.kill()
		
	_tilt_tween = get_tree().create_tween().set_parallel()
	_tilt_tween.tween_property(debug_visual, "rotation_degrees", tilt_angle, tilt_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	_tilt_tween.tween_property(self, "scale", _visual_initial_scale * mouse_over_bounce_amount, tilt_duration * 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	
func anim_untilt() -> void:
	if _tilt_tween:
		_tilt_tween.kill()
		
	_tilt_tween = get_tree().create_tween().set_parallel()
	_tilt_tween.tween_property(debug_visual, "rotation_degrees", _visual_initial_rotation, tilt_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	_tilt_tween.tween_property(self, "scale", _visual_initial_scale, tilt_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
