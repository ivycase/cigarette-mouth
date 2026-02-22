extends Node2D

@export var shelf: Shelf

@export_group("Debug")
@export var max_cigarretes: int = 3

func _ready() -> void:
	Stock.reset_stock(Stock.Type.LIT_CIGARETTES, 0, max_cigarretes) #TODO: use global stats
