extends Control

signal buy_failed
signal buy_success

@export var sum_attribute_type: Attributes.Sum
@export var upgrade_addend: int = 0

@export var product_attribute_type: Attributes.Product
@export var upgrade_factor: float = 1

@export var currency_type: Stock.Type
@export var cost: int = 10

@export var buy_button: Button
@export var cost_label: RichTextLabel

func _ready() -> void:
	cost_label.text = "🔥 %s" % str(cost)

func _on_button_pressed() -> void:
	if !Stock.try_remove(currency_type, cost):
		buy_failed.emit()
		return
		
	if upgrade_addend > 0:
		Attributes.add_value(sum_attribute_type, upgrade_addend)
		
	if upgrade_factor != 1:
		Attributes.multiply_value(product_attribute_type, upgrade_factor)
		
	buy_button.disabled = true
		
	print("buy success")
	buy_success.emit()
		
	
