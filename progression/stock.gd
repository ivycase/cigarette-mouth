extends Node

signal update_stock(type: Type, quantity: int)

enum Type 
{
	SPARKS,
	PROGRESS,
	LIT_CIGARETTES,
	CARTON_CIGARETTES,
	WAITING_CIGARETTES
}

var quantities: Dictionary[Type, int]
var max_quantities: Dictionary[Type, int]

func reset_stock(type: Type, reset_quantity: int, reset_max_quantity: int) -> void:
	quantities[type] = reset_quantity
	max_quantities[type] = reset_max_quantity
	
	update_stock.emit(type, reset_quantity)

func try_add(type: Type, amount: int = 1) -> bool:
	if amount < 0:
		push_error("[Stock] Add amount must be positive")

	var new_total: int = quantities.get_or_add(type, 0) + amount
	if new_total > max_quantities.get_or_add(type, -1) and max_quantities[type] != -1:
		return false
	
	quantities[type] = new_total
	update_stock.emit(type, new_total)
	return true
	
func try_remove(type: Type, amount: int = 1) -> bool:
	if amount < 0:
		push_error("[Stock] Remove amount must be positive")

	var new_total: int = quantities.get_or_add(type, 0) - amount
	if new_total < 0:
		return false
	
	quantities[type] = new_total
	update_stock.emit(type, new_total)
	return true
	
func check_full(type: Type) -> bool:
	return max_quantities.get_or_add(type, -1) != -1 and quantities.get_or_add(type, 0) >= max_quantities[type]
	
func set_quantity(type: Type, amount: int) -> void:
	quantities[type] = amount
	update_stock.emit(type, amount)

func get_quantity(type: Type) -> int:
	##print("{0}: {1}".format([Type.keys()[type], quantities.get_or_add(type, 0)])) #TODO: remove debug
	return quantities.get_or_add(type, 0)
	
func set_max_quantity(type: Type, amount: int) -> void:
	max_quantities[type] = amount
	
func get_max_quantity(type: Type) -> int:
	return max_quantities.get_or_add(type, -1)
