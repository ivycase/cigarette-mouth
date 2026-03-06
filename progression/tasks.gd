extends Node

var supertask: Task

var subtasks: Array[Task]
var active_subtask: Task

func _ready() -> void:
	supertask = Task.new(0, 10000)
	#supertask.complete.connect(win_game)
	
func add_supertask_progress(amount: int) -> void:
	supertask.add_progress(amount)
	
func add_active_subtask_progress(amount: int) -> void:
	if !active_subtask:
		return
		
	active_subtask.add_progress(amount)
	
func create_subtask(progress: int, goal: int) -> Task:
	var new_task: Task = Task.new(progress, goal)
	new_task.complete.connect(add_supertask_progress.bind(goal))
	
	return new_task
	
func set_active_task(task: Task) -> void:
	if active_subtask:
		active_subtask.deselected.emit()
	
	active_subtask = task
	
	if task:
		task.selected.emit()
	
#func win_game() -> void:
#	print("holy spit you won")

class Task:
	signal complete
	signal update(new_total: int, update_amount: int)
	signal selected
	signal deselected
	
	var progress: int 
	var goal: int
	
	func _init(_progress: int, _goal: int):
		progress = _progress
		goal = _goal
		
	func add_progress(amount: int) -> void:
		progress += amount
		
		update.emit(progress, amount)
		
		if progress >= goal:
			complete.emit() 
		
