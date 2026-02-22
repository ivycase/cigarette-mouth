class_name Cigarette
extends Node2D

signal complete

@export var visuals: CigaretteVisual
@export var origin_marker: Marker2D

@export_category("Debug")
@export var worth: int = 10
@export var bezier_scene: PackedScene

var _smoke_timer: Timer

func _ready() -> void:
	global_position = origin_marker.global_position
	
	var new_bezier: Bezier = bezier_scene.instantiate()
	new_bezier.global_position = visuals.start_point.global_position
	add_child(new_bezier)
	visuals.bezier_curve = new_bezier
	
func _process(_delta: float) -> void:
	queue_redraw()
	
func _draw() -> void:
	if _smoke_timer:
		draw_circle(Vector2.ZERO, _smoke_timer.time_left * 5.0, Color.WHITE, false)
	
func activate() -> void:
	var shot_timer: Timer = Timing.create_shot_timer()
	shot_timer.timeout.connect(_start_smoke)
	visuals.anim_arc(Timing.shot_duration) #TODO: use global stats
	
func update_position() -> void:
	global_position = origin_marker.global_position
	
func set_arc_end_marker(end_marker: Marker2D) -> void:
	visuals.bezier_curve.end_point = end_marker
	visuals.arc_end_angle = end_marker.rotation_degrees
	visuals.arc_end_scale = end_marker.scale

func _start_smoke() -> void:
	var success: bool = Stock.try_add(Stock.Type.LIT_CIGARETTES)
	
	if !success:
		await Timing.cigarette_timer_timeout
		_start_smoke()
		return
	
	_smoke_timer = Timing.create_cigarette_timer()
	_smoke_timer.timeout.connect(_end_smoke)
	
func _end_smoke() -> void:
	Stock.try_add(Stock.Type.SPARKS, worth)
	Stock.get_quantity(Stock.Type.SPARKS)
	
	Stock.try_remove(Stock.Type.LIT_CIGARETTES)
	
	complete.emit()
	queue_free()
	
	
