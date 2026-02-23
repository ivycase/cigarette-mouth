extends Control

@export var sum_attribute_type: Attributes.Sum
@export var upgrade_addend: int = 0

@export var product_attribute_type: Attributes.Product
@export var upgrade_factor: float = 1

@export var initial_progress: int = 0
@export var initial_goal: int = 100
@export var upgrade_level: int = 0

@export var progress_bar: ProgressBar
@export var button: Button

@export var fill_tween_duration: float = 1.0
@export var fill_bounce_scale: Vector2 = Vector2(1.1, 1.1)

@export var display_speed: float = 5.0

var task: Tasks.Task
var _tween: Tween

var _display_progress: float
var _total_progress: float

func _ready() -> void:
	_start_new_task(initial_progress, initial_goal)
	button.pivot_offset_ratio = Vector2(0.5, 0.5)
	
func _start_new_task(progress: int, goal: int) -> void:
	task = Tasks.create_subtask(progress, goal)
	task.deselected.connect(button.set_pressed.bind(false))
	task.update.connect(_update_progress)
	
	progress_bar.value = progress
	progress_bar.max_value = goal
	
func _physics_process(delta: float) -> void:
	_display_progress = lerp(_display_progress, _total_progress, delta * display_speed)
	
func _process(_delta: float) -> void:
	progress_bar.value = roundi(_display_progress) % roundi(progress_bar.max_value)
	
	if _display_progress / progress_bar.max_value >= upgrade_level + 1:
		upgrade_level += 1
		_update_attribute()
	
func _update_progress(_new_total: int, update_amount: int) -> void:
	_total_progress += update_amount
	
func _update_attribute() -> void:
	if upgrade_addend > 0:
		Attributes.add_value(sum_attribute_type, upgrade_addend)
		
	if upgrade_factor != 1:
		Attributes.multiply_value(product_attribute_type, upgrade_factor)
		
	if _tween:
		_tween.stop()
		
	_tween = get_tree().create_tween().set_parallel()
	_tween.tween_property(button, "scale", fill_bounce_scale, fill_tween_duration * 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(button, "scale", Vector2.ONE, fill_tween_duration * 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_delay(fill_tween_duration * 0.3)
		
	_start_new_task(initial_progress, initial_goal)

func _on_button_toggled(toggled_on: bool) -> void:
	Tasks.set_active_task(task if toggled_on else null)
	
	if !toggled_on:
		return
		
	if _tween:
		_tween.stop()
		
	_tween = get_tree().create_tween().set_parallel()
	
	_tween.tween_property(button, "scale", fill_bounce_scale, fill_tween_duration * 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(button, "scale", Vector2.ONE, fill_tween_duration * 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_delay(fill_tween_duration * 0.3)
