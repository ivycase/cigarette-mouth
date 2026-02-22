extends Node

enum Sum
{
	MOUTH_MAX,
	CARTON_MAX,
	CIGARETTE_WORTH
}

enum Product
{
	SMOKE_DURATION,
	RESTOCK_DURATION
}

var sum_values: Dictionary[Sum, float]
var product_values: Dictionary[Product, float]

func _ready() -> void:
	for sum in Sum.keys():
		sum_values[sum] = 0
		
	for product in Product.keys():
		sum_values[product] = 1

func add_value(attribute: Sum, addend: float) -> void:
	sum_values[attribute] += addend
	
func multiply_value(attribute: Product, factor: float) -> void:
	product_values[attribute] *= factor
	
func get_sum_value(attribute: Sum) -> float:
	return sum_values[attribute]
	
func get_product_value(attribute: Product) -> float:
	return product_values[attribute]
	
func set_sum_value(attribute: Sum, value: float) -> void:
	sum_values[attribute] = value
	
func set_product_value(attribute: Product, value: float) -> void:
	product_values[attribute] = value
	
