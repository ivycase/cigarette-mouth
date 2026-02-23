extends Node

enum Sum
{
	EMPTY,
	MOUTH_MAX,
	CARTON_MAX,
	CIGARETTE_WORTH,
	TASK_UPDATE_INCREMENT,
	SHOT_AMOUNT,
	CARTONS_UNLOCKED,
	SKILLS_UNLOCKED
}

enum Product
{
	EMPTY,
	SHOT_DURATION,
	SMOKE_DURATION,
	BONUS_DURATION,
	RESTOCK_DURATION
}

var sum_values: Dictionary[Sum, int]
var product_values: Dictionary[Product, float]

func _ready() -> void:
	for sum in len(Sum.keys()):
		sum_values[sum] = 0
		
	for product in len(Product.keys()):
		product_values[product] = 1.0
		
	set_defaults()
	
func set_defaults() -> void:
	sum_values[Sum.MOUTH_MAX] = 7
	sum_values[Sum.CARTON_MAX] = 6
	sum_values[Sum.CIGARETTE_WORTH] = 10
	sum_values[Sum.TASK_UPDATE_INCREMENT] = 1
	sum_values[Sum.SHOT_AMOUNT] = 2
	sum_values[Sum.CARTONS_UNLOCKED] = 0
	sum_values[Sum.SKILLS_UNLOCKED] = 0
	
	product_values[Product.SHOT_DURATION] = 1.0
	product_values[Product.SMOKE_DURATION] = 5.0
	product_values[Product.BONUS_DURATION] = 10.0
	product_values[Product.RESTOCK_DURATION] = 1.0

func add_value(attribute: Sum, addend: int) -> void:
	sum_values[attribute] += addend
	
func multiply_value(attribute: Product, factor: float) -> void:
	product_values[attribute] *= factor
	
func get_sum_value(attribute: Sum) -> int:
	#print("{0}: {1}".format([Sum.keys()[attribute], sum_values[attribute]])) #TODO: remove debug
	return sum_values[attribute]
	
func get_product_value(attribute: Product) -> float:
	#print("{0}: {1}".format([Product.keys()[attribute], product_values[attribute]])) #TODO: remove debug
	return product_values[attribute]
	
func set_sum_value(attribute: Sum, value: int) -> void:
	sum_values[attribute] = value
	
func set_product_value(attribute: Product, value: float) -> void:
	product_values[attribute] = value
	
