class_name Carton
extends Node2D

@export var shelf: Shelf
@export var target_shelf: Shelf
@export var visuals: CartonVisual
@export var click_area: Area2D

@export_category("Debug")
@export var cigarette_scene: PackedScene
@export var fail_marker: Marker2D

var contents: Array[Cigarette]

var _disable_click: bool

func _ready() -> void:
	var max_quantity: int = Attributes.get_sum_value(Attributes.Sum.CARTON_MAX)
	
	Stock.reset_stock(Stock.Type.CARTON_CIGARETTES, max_quantity, max_quantity)
	shelf.create_n_slots(max_quantity, false) # TODO: use global stats
	await get_tree().process_frame
	
	replenish()
	
func activate_next_cigarette() -> void:
	var slot: Slot = shelf.remove_last_slot()
	slot.queue_free()
	
	var cigarette: Cigarette = contents.pop_back()
	cigarette.origin_marker = null
	cigarette.set_arc_end_marker(fail_marker)
	cigarette.activate(target_shelf)
	
	if len(contents) <= 0:
		var replenish_duration: float = Attributes.get_product_value(Attributes.Product.RESTOCK_DURATION)
		
		_disable_click = true
		await get_tree().create_timer(replenish_duration).timeout
		_disable_click = false
		
		replenish()
	
func replenish() -> void:
	var max_quantity: int = Attributes.get_sum_value(Attributes.Sum.CARTON_MAX)
	
	if max_quantity > len(shelf.slots): # TODO: use global stats
		shelf.create_n_slots(max_quantity, false) # TODO: use global stats
		await get_tree().process_frame
	
	for i in max_quantity: # TODO: use global stats
		var cig: Cigarette = cigarette_scene.instantiate()
		contents.append(cig)
		
		cig.origin_marker = shelf.slots[i].marker
		
		get_parent().add_child.call_deferred(cig)
	
	Stock.reset_stock(Stock.Type.CARTON_CIGARETTES, max_quantity, max_quantity)

func _on_click_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if _disable_click or !(event is InputEventMouseButton):
		return
		
	if len(contents) <= 0:
		return
		
	var next_cig: Cigarette = contents[-1]
	
	if event.is_action_pressed("click"):
		visuals.anim_squeeze()
		
		next_cig.visuals.anim_windup()
		
	if event.is_action_released("click"):
		visuals.anim_release()
		
		var shots: int = clamp(Attributes.get_sum_value(Attributes.Sum.SHOT_AMOUNT), 1, len(contents))
		for i in shots:
			activate_next_cigarette()
		
		_disable_click = true
		await get_tree().create_timer(visuals.squeeze_duration * 0.5).timeout
		_disable_click = false
		
func _on_click_area_mouse_entered() -> void:
	visuals.anim_tilt()

func _on_click_area_mouse_exited() -> void:
	visuals.anim_untilt()
