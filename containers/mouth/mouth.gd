extends Node2D

@export var shelf: Shelf

func _ready() -> void:
	await get_tree().process_frame
	var max_cigarretes: int = Attributes.get_sum_value(Attributes.Sum.MOUTH_MAX)
	Stock.reset_stock(Stock.Type.LIT_CIGARETTES, 0, max_cigarretes)
	
	Attributes.upgrade_mouth_slots.connect(_set_max)
	
func _set_max(new_max: int) -> void:
	Stock.set_max_quantity(Stock.Type.LIT_CIGARETTES, new_max)
