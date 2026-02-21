extends Node

signal shot_timer_timeout
signal cigarette_timer_timeout
signal bonus_timer_timeout

@export_category("Debug")
@export var bonus_duration: float = 10.0
@export var cigarette_duration: float = 5.0
@export var shot_buffer: float = 0.2

var bonus_timer: Timer
var cigarette_timer: Timer

var _dummy_score: int = 0

func _ready() -> void:
	bonus_timer = Timer.new()
	bonus_timer.wait_time = bonus_duration
	bonus_timer.timeout.connect(_on_bonus_timer_timeout)
	add_child(bonus_timer)
	
	# create new cigarette timer
	cigarette_timer = Timer.new()
	cigarette_timer.one_shot = true
	cigarette_timer.wait_time = cigarette_duration
	cigarette_timer.timeout.connect(_on_cigarette_timer_timeout)
	add_child(cigarette_timer)
	
func start_cigarette_timer() -> void:
	cigarette_timer.start(cigarette_duration)
	
	if bonus_timer.is_stopped():
		bonus_timer.start(bonus_duration)
	
	if bonus_timer.paused:
		bonus_timer.paused = false
		
	shot_timer_timeout.emit()
	print("[Timing] shot timer timeout")
		
func _on_bonus_timer_timeout() -> void:
	_dummy_score += 100
	print("bonus!!! score: %s" % _dummy_score)
	
	bonus_timer_timeout.emit()
	print("[Timing] bonus timer timeout")
		
func _on_cigarette_timer_timeout() -> void:
	# if no timers left, pause bonus timer
	bonus_timer.paused = true
	
	cigarette_timer_timeout.emit()
	print("[Timing] cigarette timer timeout")
