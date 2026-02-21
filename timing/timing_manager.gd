class_name TimingManager
extends Node

@export_category("Debug")
@export var shot_duration: float = 1.0
@export var cigarette_duration: float = 1.0
@export var bonus_window_duration: float = 5.0

@export var shot_progress_bar: ProgressBar
@export var cigarette_progress_bar: ProgressBar
@export var bonus_progress_bar: ProgressBar

var shot_timer: Timer
var bonus_timer: Timer

var _most_recent_cig_timer: Timer

func _ready() -> void:
	shot_timer = Timer.new()
	shot_timer.one_shot = true
	shot_timer.wait_time = shot_duration
	shot_timer.timeout.connect(_on_shot_timer_timeout)
	add_child(shot_timer)
	
	bonus_timer = Timer.new()
	bonus_timer.one_shot = true
	bonus_timer.wait_time = bonus_window_duration
	bonus_timer.timeout.connect(_on_bonus_timer_timeout)
	add_child(bonus_timer)
	
func _process(_delta: float) -> void:
	if shot_timer:
		shot_progress_bar.value = 1.0 - shot_timer.time_left / shot_timer.wait_time 
		
	if _most_recent_cig_timer:
		cigarette_progress_bar.value = 1.0 - _most_recent_cig_timer.time_left / _most_recent_cig_timer.wait_time 
		
	if bonus_timer:
		bonus_progress_bar.value = 1.0 - bonus_timer.time_left / bonus_timer.wait_time 

#TODO: handle click elsewhere
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("click"):
		shot_timer.start()
		
func _on_shot_timer_timeout() -> void:
	# create new cigarette timer
	var cigarette_timer: Timer = Timer.new()
	cigarette_timer.one_shot = true
	cigarette_timer.wait_time = cigarette_duration
	cigarette_timer.timeout.connect(_on_cigarette_timer_timeout.bind(cigarette_timer))
	add_child(cigarette_timer)
	
	_most_recent_cig_timer = cigarette_timer
	
	cigarette_timer.start()
	
	# if bonus timer active, give bonus
	if !bonus_timer.is_stopped():
		print("bonus: %s" % (bonus_timer.wait_time / bonus_timer.time_left * 1000.0))
		bonus_timer.stop()
		
func _on_cigarette_timer_timeout(_timer: Timer) -> void:
	# start bonus timer
	bonus_timer.start()
	
	# delete timer
	_timer.queue_free()
	
func _on_bonus_timer_timeout() -> void:
	pass
