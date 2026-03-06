class_name CigaretteContainer
extends Node2D

@export var hold_markers: Array[Marker2D]
@export var max_cigarettes: int

var _held_cigarettes: Array[Cigarette]

func _ready() -> void:
	for i in hold_markers:
		_held_cigarettes.append(null)

func add_cigarette(new_cig: Cigarette) -> void:
	_held_cigarettes[next_available_index()] = new_cig
	new_cig.complete.connect(find_and_remove_cigarette.bind(new_cig))
	
func try_add_cigarette(new_cig: Cigarette) -> bool:
	if len(_held_cigarettes) - _held_cigarettes.count(null) >= max_cigarettes:
		return false
	
	add_cigarette(new_cig)
	return true
	
func pop_cigarette(index: int) -> Cigarette:
	if index >= len(_held_cigarettes):
		return null
	
	var cig: Cigarette = _held_cigarettes[index]
	_held_cigarettes[index] = null
	return cig
	
func pop_first_cigarette() -> Cigarette:
	return pop_cigarette(last_available_index() + 1)
	
func find_and_remove_cigarette(cig: Cigarette) -> bool:
	var index: int = _held_cigarettes.find(cig)
	if index == -1:
		return false
		
	return pop_cigarette(index) != null
	
func get_cigarette(index: int) -> Cigarette:
	if index >= len(_held_cigarettes):
		return null
		
	return _held_cigarettes[index]

func next_available_index() -> int:
	return _held_cigarettes.find(null)
	
func last_available_index() -> int:
	return _held_cigarettes.rfind(null)

func next_available_hold_marker() -> Marker2D:
	#print(len(_held_cigarettes) - _held_cigarettes.count(null))
	return hold_markers[next_available_index()]
