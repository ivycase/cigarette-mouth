extends Node2D

@export var shelf: Shelf

func _ready() -> void:
	var max_cigarretes: int = Attributes.get_sum_value(Attributes.Sum.MOUTH_MAX)
	Stock.reset_stock(Stock.Type.LIT_CIGARETTES, 0, max_cigarretes)
