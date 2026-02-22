extends RichTextLabel

@export var stock_type: Stock.Type
@export var label_text: String

func _ready() -> void:
	Stock.update_stock.connect(_update_label)

func _update_label(type: Stock.Type, quantity: int) -> void:
	if type != stock_type:
		return
	
	text = label_text % quantity
