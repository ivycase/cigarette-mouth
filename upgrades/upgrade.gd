class_name Upgrade
extends Resource

enum ScalingType 
{
	CONSTANT,
	LINEAR,
	QUADRATIC,
	CUBIC,
	SUBLINEAR,
	SUBQUADRATIC
}

@export var base_upgrade_level: int = 0
@export var max_upgrade_level: int = 1

@export var sum_attribute_type: Attributes.Sum
@export var base_upgrade_addend: int = 0
@export var upgrade_addend_scaling: ScalingType

@export var product_attribute_type: Attributes.Product
@export var base_upgrade_factor: float = 1
@export var upgrade_factor_scaling: ScalingType

@export var currency_type: Stock.Type
@export var base_cost: int = 0
@export var cost_scaling: ScalingType

var upgrade_level: int
var upgrade_addend: int
var upgrade_factor: float
var cost: int

func _init() -> void:
	upgrade_level = base_upgrade_level
	upgrade_addend = ceili(calc_scaling(upgrade_addend_scaling, base_upgrade_addend, upgrade_level))
	upgrade_factor = calc_scaling(upgrade_factor_scaling, base_upgrade_factor, upgrade_level)
	cost = floori(calc_scaling(cost_scaling, base_cost, upgrade_level))

func increment_upgrade_level() -> bool:
	if currency_type != Stock.Type.PROGRESS and !Stock.try_remove(currency_type, cost):
		return false
	
	if upgrade_level >= max_upgrade_level:
		return false

	if upgrade_addend != 0:
		Attributes.add_value(sum_attribute_type, upgrade_addend)
		
	if upgrade_factor != 1:
		Attributes.multiply_value(product_attribute_type, upgrade_factor)
		
	upgrade_level += 1
		
	upgrade_addend = ceili(calc_scaling(upgrade_addend_scaling, base_upgrade_addend, upgrade_level))
	upgrade_factor = calc_scaling(upgrade_factor_scaling, base_upgrade_factor, upgrade_level)
	cost = floori(calc_scaling(cost_scaling, base_cost, upgrade_level))
	
	return true
	
func calc_scaling(scaling_type: ScalingType, base_value: float, level: float) -> float:
	match scaling_type:
		ScalingType.CONSTANT:
			return base_value
		ScalingType.LINEAR:
			return ceil(_calc_linear(base_value, base_value, level))
		ScalingType.QUADRATIC:
			return ceil(_calc_quadratic(base_value, base_value, base_value, level))
		ScalingType.CUBIC:
			return ceil(_calc_cubic(base_value, base_value, base_value, base_value, level))
		ScalingType.SUBLINEAR:
			return ceil(_calc_sublinear(base_value, base_value, level))
		ScalingType.SUBQUADRATIC:
			return ceil(_calc_subquadratic(base_value, base_value, level))
	
	return base_value


# Helpers! Stolen from Arcannon :D

func _calc_linear(a: float, b: float, x: float) -> float:
	return a * x + b

func _calc_quadratic(a: float, b: float, c: float, x: float) -> float:
	return a * (x ** 2) + _calc_linear(b, c, x)
	
func _calc_cubic(a: float, b: float, c: float, d: float, x: float) -> float:
	return a * (x ** 3) + _calc_quadratic(b, c, d, x)
	
func _calc_sublinear(a: float, b: float, x: float) -> float:
	return a * sqrt(x) + b
	
func _calc_subquadratic(a: float, b: float, x: float) -> float:
	return a * x * (log(x + 1) / log(2)) + b
