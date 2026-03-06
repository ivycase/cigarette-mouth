extends RichTextLabel

@export var stock_type: Stock.Type
@export var label_text: String

@export_category("Anim")
@export var bounce_scale: Vector2 = Vector2(1.1, 1.1)
@export var tween_duration: float = 1.0

var tween: Tween
var _last_quantity: int

func _ready() -> void:
	Stock.update_stock.connect(_update_label)

func _update_label(type: Stock.Type, quantity: int) -> void:
	if type != stock_type:
		return
	
	text = label_text % quantity
	
	if quantity <= _last_quantity:
		_last_quantity = quantity
		return
	
	if tween:
		tween.kill()
		
	tween = get_tree().create_tween().set_parallel()
	tween.tween_property(self, "scale", bounce_scale + Vector2.ONE * (_last_quantity / quantity), tween_duration * 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2.ONE, tween_duration * 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_delay(tween_duration * 0.3)

	_last_quantity = quantity
