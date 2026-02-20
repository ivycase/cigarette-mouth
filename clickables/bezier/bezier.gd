class_name Bezier
extends Node2D

@export_category("Controls")
@export var dummy_start_point: Marker2D
@export var control_point_1: Marker2D
@export var control_point_2: Marker2D
@export var end_point: Marker2D

func _draw() -> void:
	var step: float = 1.0 / 20.0
	for i in range(20):
		var p0 = cubic_bezier(i * step)
		var p1 = cubic_bezier((i + 1) * step)
		draw_line(p0, p1, Color.RED)
		

func cubic_bezier(t: float, p0: Vector2 = dummy_start_point.global_position, 
							p1: Vector2 = control_point_1.global_position, 
							p2: Vector2 = control_point_2.global_position, 
							p3: Vector2 = end_point.global_position) -> Vector2:
								
	var q0 = p0.lerp(p1, t)
	var q1 = p1.lerp(p2, t)
	var q2 = p2.lerp(p3, t)

	var r0 = q0.lerp(q1, t)
	var r1 = q1.lerp(q2, t)

	var s = r0.lerp(r1, t)
	return s
