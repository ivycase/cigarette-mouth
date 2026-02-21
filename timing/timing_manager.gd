class_name TimingManager
extends Node

@export_category("Debug")
@export var shot_duration: float = 1.0
@export var cigarette_duration: float = 1.0
@export var max_cigarettes: int = 3

@export var shot_progress_bar: ProgressBar
@export var cigarette_progress_bars: Array[ProgressBar]

var cigarette_timers: Array[Timer]

var _most_recent_shot_timer: Timer
	
func _process(_delta: float) -> void:
	if _most_recent_shot_timer:
		shot_progress_bar.value = 1.0 - _most_recent_shot_timer.time_left / _most_recent_shot_timer.wait_time 
		
	for i in len(cigarette_timers):
		cigarette_progress_bars[i].value = cigarette_timers[i].time_left / cigarette_timers[i].wait_time 

#TODO: handle click elsewhere
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("click"):
		_most_recent_shot_timer = Timer.new()
		_most_recent_shot_timer.one_shot = true
		_most_recent_shot_timer.wait_time = shot_duration
		_most_recent_shot_timer.timeout.connect(_on_shot_timer_timeout)
		add_child(_most_recent_shot_timer)
		
		_most_recent_shot_timer.start()
		
func _on_shot_timer_timeout() -> void:
	# create new cigarette timer
	var cig_timer: Timer = Timer.new()
	cig_timer.one_shot = true
	cig_timer.wait_time = cigarette_duration
	cig_timer.timeout.connect(_on_cigarette_timer_timeout)
	add_child(cig_timer)
	
	if len(cigarette_timers) >= max_cigarettes:
		var oldest_timer: Timer = cigarette_timers.pop_back()
		
		#TODO: handle bonus
		print("bonus: %s" % (oldest_timer.wait_time / oldest_timer.time_left * 100.0))
		
		oldest_timer.stop()
	
	cigarette_timers.push_front(cig_timer)
	
	cig_timer.start()
		
func _on_cigarette_timer_timeout() -> void:
	# delete oldest timer
	var oldest_timer: Timer = cigarette_timers.pop_back()
	oldest_timer.queue_free()
