extends Node2D

@export var progress: int = 0
@export var goal: int = 100
@export var radius: float = 50
@export var fill_color: Color = Color.BLUE
@export var fill_tween_duration: float = 1.0
@export var fill_bounce_scale: Vector2 = Vector2(1.1, 1.1)

@export var ui_control: Control
@export var button: Button
@export var collider: CircleShape2D

var task: Tasks.Task

var _tween: Tween
var _fill_radius: float = 0.0

func _ready() -> void:
	task = Tasks.create_subtask(progress, goal)
	task.deselected.connect(button.set_pressed.bind(false))
	task.update.connect(_update_fill_radius)
	task.complete.connect(_pop)
	
	ui_control.global_position = global_position
	button.custom_minimum_size = Vector2.ONE * 2 * radius
	collider.radius = radius

func _process(delta: float) -> void:
	ui_control.global_position = lerp(ui_control.global_position, global_position, delta)
	
	queue_redraw()

func _draw() -> void:
	draw_circle(ui_control.global_position - global_position, _fill_radius, fill_color)
	
func _update_fill_radius(amount: int) -> void:
	if _tween:
		_tween.stop()
	
	_tween = get_tree().create_tween().set_parallel()
	
	var target_radius: float = radius * amount / goal
	_tween.tween_property(self, "_fill_radius", clampf(target_radius, 0.0, radius), fill_tween_duration * radius / target_radius).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(ui_control, "scale", fill_bounce_scale, fill_tween_duration * radius / target_radius * 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_tween.tween_property(ui_control, "scale", Vector2.ONE, fill_tween_duration * radius / target_radius * 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_delay(fill_tween_duration * 0.3)
	
func _pop():
	Tasks.set_active_task(null)
	button.disabled = true
	
	if _tween:
		_tween.stop()
	
	_tween = get_tree().create_tween().set_parallel()
	_tween.tween_property(self, "_fill_radius", 2 * radius, fill_tween_duration * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_property(button, "custom_minimum_size", Vector2.ONE * 3 * radius, fill_tween_duration * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_property(ui_control, "modulate", Color(modulate, 0.0), fill_tween_duration * 0.4).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "modulate", Color(modulate, 0.0), fill_tween_duration * 0.4).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
	
	_tween.finished.connect(queue_free)

func _on_button_toggled(toggled_on: bool) -> void:
	Tasks.set_active_task(task if toggled_on else null)
	
	if !toggled_on:
		return
	
	if _tween:
		_tween.stop()
	
	_tween = get_tree().create_tween().set_parallel()
	
	_tween.tween_property(ui_control, "scale", fill_bounce_scale, fill_tween_duration * 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(ui_control, "scale", Vector2.ONE, fill_tween_duration * 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_delay(fill_tween_duration * 0.3)
