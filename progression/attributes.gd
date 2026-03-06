extends Node

signal unlock_carton(carton_index: int)
signal unlock_skill(skill_index: int)
signal unlock_ending()
signal upgrade_mouth_slots(new_max: int)
signal update_game_speed()

enum Sum
{
	EMPTY,
	MOUTH_MAX,
	CARTON_MAX,
	CIGARETTE_WORTH,
	TASK_UPDATE_INCREMENT,
	SHOT_AMOUNT,
	CARTONS_UNLOCKED,
	SKILLS_UNLOCKED,
	ENDING_UNLOCKED,
	WASTED_WORTH
}

enum Product
{
	EMPTY,
	SHOT_DURATION,
	SMOKE_DURATION,
	BONUS_DURATION,
	RESTOCK_DURATION,
	GAME_ENGINE_SPEED
}

var sum_values: Dictionary[Sum, int]
var product_values: Dictionary[Product, float]

func _ready() -> void:
	for sum in len(Sum.keys()):
		sum_values[sum] = 0
		
	for product in len(Product.keys()):
		product_values[product] = 1.0
		
	_set_defaults()
	
func _set_defaults() -> void:
	#Stock.set_quantity(Stock.Type.SPARKS, 100000)
	
	sum_values[Sum.MOUTH_MAX] = 1
	sum_values[Sum.CARTON_MAX] = 6
	sum_values[Sum.CIGARETTE_WORTH] = 1
	sum_values[Sum.TASK_UPDATE_INCREMENT] = 1
	sum_values[Sum.SHOT_AMOUNT] = 1
	sum_values[Sum.CARTONS_UNLOCKED] = 0
	sum_values[Sum.SKILLS_UNLOCKED] = 0
	sum_values[Sum.WASTED_WORTH] = 0
	
	product_values[Product.SHOT_DURATION] = 0.8
	product_values[Product.SMOKE_DURATION] = 2.0
	#product_values[Product.BONUS_DURATION] = 10.0
	product_values[Product.RESTOCK_DURATION] = 2.0
	product_values[Product.GAME_ENGINE_SPEED] = 1.0
	
func _check_special_cases(sum_type: Sum, product_type: Product) -> void:
	match sum_type:
		Sum.MOUTH_MAX:
			upgrade_mouth_slots.emit(sum_values[sum_type])
		Sum.CARTONS_UNLOCKED:
			unlock_carton.emit(sum_values[sum_type] - 1)
		Sum.SKILLS_UNLOCKED:
			unlock_skill.emit(sum_values[sum_type] - 1)
		Sum.ENDING_UNLOCKED:
			unlock_ending.emit()
			
	match product_type:
		Product.GAME_ENGINE_SPEED:
			update_game_speed.emit()
			# TODO: handle this elsewhere?
			Engine.time_scale = product_values[Product.GAME_ENGINE_SPEED]

func add_value(attribute: Sum, addend: int) -> void:
	sum_values[attribute] += addend
	_check_special_cases(attribute, Product.EMPTY)
	
func multiply_value(attribute: Product, factor: float) -> void:
	product_values[attribute] *= factor
	_check_special_cases(Sum.EMPTY, attribute)
	
func get_sum_value(attribute: Sum) -> int:
	##print("{0}: {1}".format([Sum.keys()[attribute], sum_values[attribute]])) #TODO: remove debug
	return sum_values[attribute]
	
func get_product_value(attribute: Product) -> float:
	##print("{0}: {1}".format([Product.keys()[attribute], product_values[attribute]])) #TODO: remove debug
	return product_values[attribute]
	
func set_sum_value(attribute: Sum, value: int) -> void:
	sum_values[attribute] = value
	_check_special_cases(attribute, Product.EMPTY)
	
func set_product_value(attribute: Product, value: float) -> void:
	product_values[attribute] = value
	_check_special_cases(Sum.EMPTY, attribute)
	
