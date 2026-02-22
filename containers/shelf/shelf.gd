class_name Shelf
extends Control

@export var slot_scene: PackedScene
@export var container: HBoxContainer

var slots: Array[Control]

func _ready() -> void:
	for i in 10:
		create_slot()
		await get_tree().create_timer(0.5).timeout
		
func create_slot() -> void:
	var new_slot: Control = slot_scene.instantiate()
	container.add_child.call_deferred(new_slot)
	
	slots.append(new_slot)
	
func remove_slot(slot: Control) -> void:
	if !(slot in slots):
		return
		
	var index: int = slots.find(slot)
	slots.remove_at(index)
	
	slot.queue_free()

func remove_last_slot() -> void:
	var slot: Control = slots.pop_back()
	
	slot.queue_free()
