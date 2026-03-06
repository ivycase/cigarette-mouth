class_name UpgradeBar
extends Control

signal selected
signal upgraded

@export var upgrade: Upgrade

@export var desc_text: String = "placeholder %s"
@export var do_percent_format: bool = false

@export var progress_bar: ProgressBar
@export var button: Button
@export var desc_label: RichTextLabel

@export var fill_tween_duration: float = 1.0
@export var fill_bounce_scale: Vector2 = Vector2(1.1, 1.1)

@export var display_speed: float = 5.0

@export_category("Audio")
@export var click_sound: AudioStream
@export var upgrade_sound: AudioStream

var task: Tasks.Task
var _tween: Tween

var _display_progress: float
var _total_progress: float
var _overflow_progress: float

func _ready() -> void:
	hide()
	set_desc()
	
	upgrade._init()
	_start_new_task(0, upgrade.cost)
	progress_bar.pivot_offset_ratio = Vector2(0.5, 0.5)
	button.pivot_offset_ratio = Vector2(0.5, 1.0)
	
func _start_new_task(progress: int, goal: int) -> void:
	task = Tasks.create_subtask(progress, goal)
	task.deselected.connect(button.set_pressed_no_signal.bind(false))
	task.update.connect(_update_progress)
	
	progress_bar.max_value = goal
	progress_bar.value = progress
	
func _physics_process(delta: float) -> void:
	_display_progress = lerp(_display_progress, _total_progress, delta * display_speed)
	
func _process(_delta: float) -> void:
	if upgrade.upgrade_level >= upgrade.max_upgrade_level:
		return
	
	progress_bar.value = _display_progress - _overflow_progress
	
	if progress_bar.value > progress_bar.max_value:
		_overflow_progress += progress_bar.max_value
		increment_upgrade()
	
func _update_progress(_new_total: int, update_amount: int) -> void:
	_total_progress += update_amount
	
func increment_upgrade() -> void:
	upgrade.increment_upgrade_level()
	
	SoundManager.play_sound_with_pitch(upgrade_sound, randf_range(0.9, 1.1))
		
	if _tween:
		_tween.stop()
		
	_tween = get_tree().create_tween().set_parallel()
	_tween.tween_property(progress_bar, "scale", fill_bounce_scale, fill_tween_duration * 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(progress_bar, "scale", Vector2.ONE, fill_tween_duration * 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_delay(fill_tween_duration * 0.3)
		
	if upgrade.upgrade_level >= upgrade.max_upgrade_level:
		button.set_pressed_no_signal(false)
		button.disabled = true
		return
		
	_start_new_task(0, upgrade.cost)
	
	upgraded.emit()

func set_desc() -> void:
	# special case
	if upgrade.sum_attribute_type == Attributes.Sum.WASTED_WORTH:
		desc_label.text = desc_text % Attributes.get_sum_value(Attributes.Sum.WASTED_WORTH)
	
	elif do_percent_format:
		desc_label.text = desc_text % roundi((2.0 - Attributes.get_product_value(upgrade.product_attribute_type)) * 100.0)
		
	else:
		desc_label.text = desc_text % ceili(Attributes.get_sum_value(upgrade.sum_attribute_type))

func _on_button_toggled(toggled_on: bool) -> void:
	if !toggled_on:
		button.set_pressed_no_signal(true)
		return
		
	SoundManager.play_sound_with_pitch(click_sound, randf_range(0.9, 1.1))
		
	Tasks.set_active_task(task)
	
	selected.emit()
		
	if _tween:
		_tween.stop()
		
	_tween = get_tree().create_tween().set_parallel()
	
	_tween.tween_property(button, "scale", fill_bounce_scale, fill_tween_duration * 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(button, "scale", Vector2.ONE, fill_tween_duration * 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_delay(fill_tween_duration * 0.3)
