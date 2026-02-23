extends ProgressBar

func _process(_delta: float) -> void:
	value = 1.0 - Timing.bonus_timer.time_left / Timing.bonus_timer.wait_time
