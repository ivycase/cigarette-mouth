extends Node2D

@export var color: Color = Color.RED
@export var radius: float = 1.0
@export var expand_amount: float = 0.2
@export var rand_range: float = 0.2
@export var anim_speed: float = 5.0

var interp: float

func _ready() -> void:
	radius += randf_range(-rand_range, rand_range)

func _process(delta: float) -> void:
	interp += delta * anim_speed
	global_scale = Vector2.ONE
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius + expand_amount * sin(interp), color)
