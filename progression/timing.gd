extends Node

signal shot_timer_timeout
signal cigarette_timer_timeout
signal bonus_timer_timeout

@export_category("Debug")
@export var shot_duration: float = 1.0
@export var bonus_duration: float = 10.0
@export var cigarette_duration: float = 5.0

var bonus_timer: Timer

func _ready() -> void:
	bonus_timer = Timer.new()
	bonus_timer.wait_time = bonus_duration # TODO: use global stat
	bonus_timer.timeout.connect(_on_bonus_timer_timeout)
	add_child(bonus_timer)
	
func create_shot_timer() -> Timer:
	var shot_timer: Timer = Timer.new()
	shot_timer.one_shot = true
	shot_timer.wait_time = shot_duration # TODO: use global stat
	shot_timer.timeout.connect(_on_shot_timer_timeout)
	add_child(shot_timer)
	
	shot_timer.start()
	
	return shot_timer
	
func create_cigarette_timer() -> Timer:
	var cig_timer: Timer = Timer.new()
	cig_timer.one_shot = true
	cig_timer.wait_time = cigarette_duration # TODO: use global stat
	cig_timer.timeout.connect(_on_cigarette_timer_timeout)
	add_child(cig_timer)
	
	cig_timer.start()
	
	return cig_timer
	
func _on_shot_timer_timeout() -> void:
	# create new cigarette timer
	# create_cigarette_timer()
	
	if bonus_timer.is_stopped():
		bonus_timer.start()
	
	if bonus_timer.paused:
		bonus_timer.paused = false
		
	shot_timer_timeout.emit()
	print("[Timing] shot timer timeout")
		
func _on_bonus_timer_timeout() -> void:
	bonus_timer_timeout.emit()
	print("[Timing] bonus timer timeout")
		
func _on_cigarette_timer_timeout() -> void:
	# if no lit cigarettes, pause bonus timer
	if Stock.get_quantity(Stock.Type.LIT_CIGARETTES) <= 1:
		bonus_timer.paused = true
	
	cigarette_timer_timeout.emit()
	print("[Timing] cigarette timer timeout")
