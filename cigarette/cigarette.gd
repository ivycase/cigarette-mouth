class_name Cigarette
extends Node2D

signal complete

@export var visuals: CigaretteVisual
@export var origin_marker: Marker2D

@export_category("Debug")
@export var bezier_scene: PackedScene
@export var position_update_speed: float = 0.75

@export_category("Audio")
@export var light_sound: AudioStream
@export var earn_sound: AudioStream
@export var catch_sound: AudioStream

var _do_update_position: bool
var _smoke_timer: Timer

func _ready() -> void:
	if origin_marker:
		visuals.start_point.global_position = origin_marker.global_position
		visuals.global_position = origin_marker.global_position
	
	var new_bezier: Bezier = bezier_scene.instantiate()
	new_bezier.global_position = visuals.start_point.global_position
	add_child(new_bezier)
	visuals.bezier_curve = new_bezier
	
func _process(delta: float) -> void:
	# TODO: do this in visual?
	
	if _smoke_timer:
		#modulate.b = _smoke_timer.time_left / _smoke_timer.wait_time
		visuals.progress_bar.value = 1.0 - _smoke_timer.time_left  / _smoke_timer.wait_time
		#visuals.scale = Vector2(visuals.arc_end_scale.x, visuals.arc_end_scale.y / visuals.progress_bar.value)
		#visuals.scale = clamp(visuals.scale, Vector2(0.2, 0.2), Vector2(2.0, 2.0))
	
	if !_do_update_position:
		return
		
	if !origin_marker:
		_do_update_position = false
		return
		
	visuals.global_position = lerp(visuals.global_position, origin_marker.global_position, delta * position_update_speed)
	
	if visuals.is_rotating:
		return
		
	var target_angle: float = 90 + rad_to_deg(origin_marker.global_position.angle_to_point(get_viewport().get_visible_rect().size * Vector2(0.5, 1.5)))
	visuals.rotation_degrees = lerp(visuals.rotation_degrees, target_angle, delta * position_update_speed)
	
func activate(target_shelf: Shelf) -> void:
	_do_update_position = false
	
	var shot_duration: float = Attributes.get_product_value(Attributes.Product.SHOT_DURATION)
	
	var total_cigs: int = Stock.get_quantity(Stock.Type.LIT_CIGARETTES) + Stock.get_quantity(Stock.Type.WAITING_CIGARETTES) + len(Timing.shot_timers) 
	var max_cigs: int = Stock.get_max_quantity(Stock.Type.LIT_CIGARETTES) + Timing.cigarette_timers_below_threshold(shot_duration)
	
	#print("total cigs: " + str(total_cigs) + " | max_cigs: " + str(max_cigs))
	
	if total_cigs >= max_cigs:
		#print("cig rejected: 3")
		visuals.anim_arc(shot_duration)
		get_tree().create_timer(shot_duration).timeout.connect(_waste_cigarette)
		return
		
	var shot_timer: Timer = Timing.create_shot_timer()
	shot_timer.timeout.connect(_start_smoke)
	
	var slot: Slot = target_shelf.create_slot()
	complete.connect(target_shelf.remove_slot.bind(slot))
	complete.connect(slot.queue_free)
	
	await get_tree().process_frame
	
	origin_marker = slot.marker
	set_arc_end_marker(slot.marker)
	
	visuals.anim_arc(shot_duration)
	
func update_position() -> void:
	visuals.start_point.global_position = origin_marker.global_position
	_do_update_position = true
	
func set_arc_end_marker(end_marker: Marker2D) -> void:
	visuals.bezier_curve.end_point = end_marker
	visuals.arc_end_angle = 90 + rad_to_deg(end_marker.global_position.angle_to_point(get_viewport().get_visible_rect().size * Vector2(0.5, 1.5)))

func _start_smoke() -> void:
	update_position()
	
	SoundManager.play_sound_with_pitch(catch_sound, randf_range(0.9, 1.1))

	if !Stock.try_add(Stock.Type.LIT_CIGARETTES):
		Stock.try_add(Stock.Type.WAITING_CIGARETTES)
		await Timing.cigarette_timer_timeout
		Stock.try_remove(Stock.Type.WAITING_CIGARETTES)
		_start_smoke()
		return
	
	_smoke_timer = Timing.create_cigarette_timer()
	_smoke_timer.timeout.connect(_end_smoke)
	
	visuals.anim_shrink(Vector2(visuals.arc_end_scale.x, visuals.arc_end_scale.y * 0.9), _smoke_timer.wait_time)
	
func _end_smoke() -> void:
	var worth: int = Attributes.get_sum_value(Attributes.Sum.CIGARETTE_WORTH)
	
	Stock.try_add(Stock.Type.SPARKS, worth)
	Stock.get_quantity(Stock.Type.SPARKS)
	
	Stock.try_remove(Stock.Type.LIT_CIGARETTES)
	
	SoundManager.play_sound_with_pitch(earn_sound, randf_range(0.9, 1.1))
	
	complete.emit()
	
	visuals.anim_fade(0.25)
	await get_tree().create_timer(0.25).timeout
	queue_free()
	
func _waste_cigarette() -> void:
	var worth: int = ceili(Attributes.get_sum_value(Attributes.Sum.CIGARETTE_WORTH) * Attributes.get_sum_value(Attributes.Sum.WASTED_WORTH) / 100.0)
	
	if worth > 0:
		SoundManager.play_sound_with_pitch(earn_sound, randf_range(0.9, 1.1))
		Stock.try_add(Stock.Type.SPARKS, worth)
		
	queue_free()
	
	
