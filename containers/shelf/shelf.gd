class_name Shelf
extends Control

@export var slot_scene: PackedScene
@export var container: HBoxContainer

var slots: Array[Slot]

func create_n_slots(n: int, do_middle_sorting: bool = true) -> void:
	if n <= 0:
		return
	
	for i in n:
		create_slot(do_middle_sorting)

func create_slot(do_middle_sorting: bool = true) -> Slot:
	var new_slot: Slot = slot_scene.instantiate()
	container.add_child.call_deferred(new_slot)
	if do_middle_sorting:
		container.move_child.call_deferred(new_slot, floori((len(slots)) / 2.0))
	
	slots.append(new_slot)
	
	return new_slot
	
func remove_slot(slot: Slot) -> void:
	if !(slot in slots):
		return
		
	var index: int = slots.find(slot)
	slots.remove_at(index)
	
func remove_slot_at(index: int) -> Slot:
	if index >= len(slots):
		return
		
	return slots.pop_at(index)

func remove_last_slot() -> Slot:
	return slots.pop_back()
