class_name TimingManager
extends Node

@export_category("Debug")
@export var bonus_duration: float = 2.0
@export var shot_duration: float = 1.0
@export var cigarette_duration: float = 1.0
@export var max_cigarettes: int = 3
@export var shot_buffer: float = 0.2

@export var bonus_progress_bar: ProgressBar
@export var shot_progress_bar: ProgressBar
@export var cigarette_progress_bars: Array[ProgressBar]

var bonus_timer: Timer
var cigarette_timers: Array[Timer]

var _dummy_score: int = 0
var _most_recent_shot_timer: Timer

func _ready() -> void:
	bonus_timer = Timer.new()
	bonus_timer.wait_time = bonus_duration
	bonus_timer.timeout.connect(_on_bonus_timer_timeout)
	add_child(bonus_timer)
	
func _process(_delta: float) -> void:
	if bonus_timer:
		bonus_progress_bar.value = 1.0 - bonus_timer.time_left / bonus_timer.wait_time 
	
	if _most_recent_shot_timer:
		shot_progress_bar.value = 1.0 - _most_recent_shot_timer.time_left / _most_recent_shot_timer.wait_time 
		
	for i in len(cigarette_timers):
		if i >= len(cigarette_progress_bars): break
		cigarette_progress_bars[i].value = cigarette_timers[i].time_left / cigarette_timers[i].wait_time
	
	for i in len(cigarette_progress_bars) - len(cigarette_timers):
		cigarette_progress_bars[i + len(cigarette_timers)].value = 0.0

#TODO: handle click elsewhere
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("click"):
		_most_recent_shot_timer = Timer.new()
		_most_recent_shot_timer.one_shot = true
		_most_recent_shot_timer.wait_time = shot_duration
		_most_recent_shot_timer.timeout.connect(_on_shot_timer_timeout)
		add_child(_most_recent_shot_timer)
		
		_most_recent_shot_timer.start()
		
func _on_bonus_timer_timeout() -> void:
	_dummy_score += 100
	print("bonus!!! score: %s" % _dummy_score)
		
func _on_shot_timer_timeout() -> void:
	if len(cigarette_timers) >= max_cigarettes:
		var oldest_timer: Timer = cigarette_timers[0]
		if oldest_timer and oldest_timer.time_left / oldest_timer.wait_time > shot_buffer:
			print("no valid slots!")
			return
	
	# create new cigarette timer
	var cig_timer: Timer = Timer.new()
	cig_timer.one_shot = true
	cig_timer.wait_time = cigarette_duration
	cig_timer.timeout.connect(_on_cigarette_timer_timeout)
	add_child(cig_timer)
	
	# removed: replace oldest timer
	# if len(cigarette_timers) >= max_cigarettes:
	# 	var oldest_timer: Timer = cigarette_timers.pop_front()
	# 	oldest_timer.stop()
	
	cigarette_timers.append(cig_timer)
	
	cig_timer.start()
	
	if bonus_timer.is_stopped():
		bonus_timer.start()
	
	if bonus_timer.paused:
		bonus_timer.paused = false
		
func _on_cigarette_timer_timeout() -> void:
	# delete oldest timer
	var oldest_timer: Timer = cigarette_timers.pop_front()
	oldest_timer.queue_free()
	
	# if no timers left, pause bonus timer
	if len(cigarette_timers) <= 0:
		bonus_timer.paused = true
