class_name Cigarette
extends Node2D

signal complete

@export var visuals: CigaretteVisual

@export_category("Debug")
@export var worth: int = 10
@export var smoke_timer: Timer
@export var bezier_scene: PackedScene

func _ready() -> void:
	smoke_timer.timeout.connect(_end_smoke)
	
	var new_bezier: Bezier = bezier_scene.instantiate()
	new_bezier.global_position = visuals.start_point.global_position
	add_child(new_bezier)
	visuals.bezier_curve = new_bezier
	
func _process(_delta: float) -> void:
	queue_redraw()
	
func _draw() -> void:
	draw_circle(Vector2.ZERO, smoke_timer.time_left * 5.0, Color.WHITE, false)
	
func set_arc_end_marker(end_marker: Marker2D) -> void:
	visuals.bezier_curve.end_point = end_marker
	visuals.arc_end_angle = end_marker.rotation_degrees
	visuals.arc_end_scale = end_marker.scale

func _start_smoke() -> void:
	smoke_timer.start()
	Timing.start_cigarette_timer()
	
func _end_smoke() -> void:
	Currency.add_currency(Currency.CurrencyType.SPARKS, worth)
	Currency.get_currency_amount(Currency.CurrencyType.SPARKS)
	
	complete.emit()
	queue_free()
	
	
