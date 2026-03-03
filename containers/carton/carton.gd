class_name Carton
extends Node2D

@export var shelf: Shelf
@export var target_shelf: Shelf
@export var visuals: CartonVisual
@export var click_area: Area2D

@export_category("Debug")
@export var cigarette_scene: PackedScene
@export var fail_marker: Marker2D

@export_category("SFX")
@export var music: AudioStream
@export var click_sound: AudioStream
@export var release_sound: AudioStream
@export var restock_sound: AudioStream

var contents: Array[Cigarette]

var _disable_click: bool

func _ready() -> void:
	#play music here i guess lmao
	SoundManager.play_music(music)
	
	var max_quantity: int = Attributes.get_sum_value(Attributes.Sum.CARTON_MAX)
	
	Stock.reset_stock(Stock.Type.CARTON_CIGARETTES, max_quantity, max_quantity)
	shelf.create_n_slots(max_quantity, false) # TODO: use global stats
	await get_tree().process_frame
	
	replenish()
	
func activate_next_cigarette() -> void:
	var slot: Slot = shelf.remove_slot_at(0)
	slot.queue_free()
	
	var cigarette: Cigarette = contents.pop_front()
	cigarette.origin_marker = null
	cigarette.set_arc_end_marker(fail_marker)
	cigarette.activate(target_shelf)
	
	if len(contents) <= 0:
		var replenish_duration: float = Attributes.get_product_value(Attributes.Product.RESTOCK_DURATION)
		
		#_disable_click = true
		await get_tree().create_timer(replenish_duration).timeout
		#_disable_click = false
		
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
	SoundManager.play_sound_with_pitch(restock_sound, randf_range(0.9, 1.1))

func _on_click_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if _disable_click or !(event is InputEventMouseButton):
		return
		
	#if len(contents) <= 0:
	#	return
		
	var shots: int = clamp(Attributes.get_sum_value(Attributes.Sum.SHOT_AMOUNT), 1, len(contents))
	
	if event.is_action_pressed("click"):
		SoundManager.play_sound_with_pitch(click_sound, randf_range(0.9, 1.1))
		visuals.anim_squeeze()
		
		for i in shots:
			contents[i].visuals.anim_windup()
		
	if event.is_action_released("click"):
		SoundManager.play_sound_with_pitch(release_sound, randf_range(0.9, 1.1))
		visuals.anim_release()
		
		for i in shots:
			activate_next_cigarette()
		
		#_disable_click = true
		#await get_tree().create_timer(visuals.squeeze_duration * 0.5).timeout
		#_disable_click = false
		
func _on_click_area_mouse_entered() -> void:
	visuals.anim_tilt()

func _on_click_area_mouse_exited() -> void:
	visuals.anim_untilt()
