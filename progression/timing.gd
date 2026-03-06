extends Node

signal shot_timer_timeout
signal cigarette_timer_timeout
signal bonus_timer_timeout

var shot_timers: Array[Timer]
var cigarette_timers: Array[Timer]
var bonus_timer: Timer

var _task_update_seconds: float = 0.05
var _task_interval: float

func _ready() -> void:
	await get_tree().process_frame
	
	bonus_timer = Timer.new()
	bonus_timer.wait_time = Attributes.get_product_value(Attributes.Product.BONUS_DURATION)
	bonus_timer.timeout.connect(_on_bonus_timer_timeout)
	add_child(bonus_timer)
	
func _process(delta: float) -> void:
	if len(cigarette_timers) <= 0: # if not smoking
		return
		
	if !Tasks.active_subtask:
		return
		
	_task_interval += delta
	
	if _task_interval >= _task_update_seconds:
		##print("progress: %s" % Tasks.active_subtask.progress)
		_task_interval = 0
		Tasks.add_active_subtask_progress(Attributes.get_sum_value(Attributes.Sum.TASK_UPDATE_INCREMENT))
	
func create_shot_timer() -> Timer:
	var shot_timer: Timer = Timer.new()
	shot_timer.one_shot = true
	shot_timer.wait_time = Attributes.get_product_value(Attributes.Product.SHOT_DURATION)
	shot_timer.timeout.connect(_on_shot_timer_timeout)
	shot_timer.timeout.connect(shot_timer.queue_free)
	add_child(shot_timer)
	
	shot_timers.append(shot_timer)
	
	shot_timer.start()
	
	return shot_timer
	
func create_cigarette_timer() -> Timer:
	var cig_timer: Timer = Timer.new()
	cig_timer.one_shot = true
	cig_timer.wait_time = Attributes.get_product_value(Attributes.Product.SMOKE_DURATION) + randf_range(0.0, 0.25)
	cig_timer.timeout.connect(_on_cigarette_timer_timeout)
	cig_timer.timeout.connect(cig_timer.queue_free)
	add_child(cig_timer)
	
	cigarette_timers.append(cig_timer)
	
	cig_timer.start()
	
	return cig_timer
	
func soonest_cigarette_timeout() -> float:
	if len(cigarette_timers) <= 0:
		return 0
	
	#print(cigarette_timers[0].time_left)
	return cigarette_timers[0].time_left
	
func cigarette_timers_below_threshold(threshold: float) -> int:
	var count: int = 0
	for timer in cigarette_timers:
		if is_instance_valid(timer) and timer.time_left > threshold:
			continue
		
		count += 1
	
	return count
	
func _on_shot_timer_timeout() -> void:
	shot_timers.pop_front()
	
	if bonus_timer.is_stopped():
		bonus_timer.start()
	
	if bonus_timer.paused:
		bonus_timer.paused = false
		
	shot_timer_timeout.emit()
	#print("[Timing] shot timer timeout")
		
func _on_bonus_timer_timeout() -> void:
	#Tasks.add_active_subtask_progress(60) #TODO: just for testing!
	bonus_timer_timeout.emit()
	#print("[Timing] bonus timer timeout")
		
func _on_cigarette_timer_timeout() -> void:
	# if no lit cigarettes, pause bonus timer
	if Stock.get_quantity(Stock.Type.LIT_CIGARETTES) <= 1:
		bonus_timer.paused = true
		
	cigarette_timers.pop_front()
	
	cigarette_timer_timeout.emit()
	#print("[Timing] cigarette timer timeout")
