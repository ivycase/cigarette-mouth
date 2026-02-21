class_name CigaretteContainer
extends Node2D

@export var hold_markers: Array[Marker2D]
@export var max_cigarettes: int

var _held_cigarettes: Array[Cigarette]

func add_cigarette(new_cig: Cigarette) -> void:
	_held_cigarettes.append(new_cig)
	
func try_add_cigarette(new_cig: Cigarette) -> bool:
	if len(_held_cigarettes) >= max_cigarettes:
		return false
	
	add_cigarette(new_cig)
	return true
	
func pop_cigarette(index: int) -> Cigarette:
	if index >= len(_held_cigarettes):
		return null
		
	return _held_cigarettes.pop_at(index)
	
func get_cigarette(index: int) -> Cigarette:
	if index >= len(_held_cigarettes):
		return null
		
	return _held_cigarettes[index]
	
func next_available_hold_marker() -> Marker2D:
	return hold_markers[len(_held_cigarettes)]
